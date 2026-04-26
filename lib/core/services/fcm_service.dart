import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/feature_flags.dart';
import '../../data/repositories/user_repository.dart';

const _kChannelId = 'campusknock_high';
const _kChannelName = 'CampusKnock Notifications';

final _localNotifications = FlutterLocalNotificationsPlugin();

class FcmService {
  static bool _initialized = false;
  static StreamSubscription<String>? _tokenRefreshSub;
  static StreamSubscription<RemoteMessage>? _foregroundSub;
  static StreamSubscription<RemoteMessage>? _tapSub;
  static String? _currentToken;
  static String? _currentUid;
  static UserRepository? _userRepository;

  static bool get isInitialized => _initialized;

  static Future<void> initialize({
    required String uid,
    required UserRepository userRepository,
    required GoRouter router,
    FirebaseMessaging? messagingOverride,
  }) async {
    if (_initialized) return;
    _initialized = true;
    try {
      await _initializeInternal(
        uid: uid,
        userRepository: userRepository,
        router: router,
        messagingOverride: messagingOverride,
      );
    } on Exception catch (e) {
      debugPrint('FCM initialization failed: $e');
      _initialized = false;
    }
  }

  static Future<void> _initializeInternal({
    required String uid,
    required UserRepository userRepository,
    required GoRouter router,
    FirebaseMessaging? messagingOverride,
  }) async {
    _currentUid = uid;
    _userRepository = userRepository;

    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

    if (!kIsWeb && !isTest) {
      try {
        await _initLocalNotifications();
      } on Exception catch (e) {
        debugPrint('Local notifications init failed: $e');
      }
    }

    final messaging = messagingOverride ?? FirebaseMessaging.instance;

    // Request permission (iOS / web)
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Get FCM token and save it to the user document.
    // On iOS the APNS token arrives asynchronously after launch — we retry
    // up to 5 times with a short backoff before giving up.
    String? token;
    if (kIsWeb) {
      final vapidKey = dotenv.env['FCM_VAPID_KEY'];
      if (vapidKey != null && vapidKey.isNotEmpty) {
        try {
          token = await messaging.getToken(vapidKey: vapidKey);
        } on Exception catch (e) {
          debugPrint('Web FCM token failed: $e');
        }
      }
    } else if (Platform.isIOS) {
      for (var attempt = 0; attempt < 5 && token == null; attempt++) {
        if (attempt > 0) {
          await Future<void>.delayed(Duration(seconds: attempt * 2));
        }
        try {
          final apns = await messaging.getAPNSToken();
          if (apns != null) {
            token = await messaging.getToken();
          } else {
            debugPrint('APNS token null on attempt $attempt');
          }
        } on Exception catch (e) {
          debugPrint('APNS token attempt $attempt failed: $e');
        }
      }
      // Fallback: try getToken() directly even if APNS token never arrived.
      if (token == null) {
        debugPrint('APNS token unavailable after retries — trying getToken() directly');
        try {
          token = await messaging.getToken();
        } on Exception catch (e) {
          debugPrint('FCM fallback token failed: $e');
        }
      }
    } else {
      try {
        token = await messaging.getToken();
      } on Exception catch (e) {
        debugPrint('FCM token failed: $e');
      }
    }
    if (token != null) {
      _currentToken = token;
      // When Cloud Functions are enabled the `onFcmTokenAdded` function handles
      // cross-user token cleanup via the Admin SDK after addFcmToken writes.
      // On Spark (no Cloud Functions) we attempt it client-side but treat
      // failure as non-fatal — Firestore rules block cross-user queries.
      if (!FeatureFlags.cloudFunctionsEnabled) {
        try {
          await userRepository.removeFcmTokenFromOtherUsers(uid, token);
        } on Exception catch (e) {
          debugPrint('FCM: could not remove token from other users (non-fatal): $e');
        }
      }
      await userRepository.addFcmToken(uid, token);
    }

    // Refresh tokens
    _tokenRefreshSub = messaging.onTokenRefresh.listen((newToken) async {
      _currentToken = newToken;
      await userRepository.addFcmToken(uid, newToken);
    });

    if (!isTest) {
      // Foreground messages are handled by InAppNotificationListener via
      // Firestore stream — no need to also show a local notification here.
      _foregroundSub = FirebaseMessaging.onMessage.listen((_) {});

      // Notification tapped while app was in background
      _tapSub = FirebaseMessaging.onMessageOpenedApp.listen((message) {
        _navigate(message.data, router);
      });
    }

    // Notification tapped when app was completely terminated
    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      // Small delay to let the router finish mounting
      await Future<void>.delayed(const Duration(milliseconds: 600));
      _navigate(initialMessage.data, router);
    }
  }

  static Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    await _foregroundSub?.cancel();
    await _tapSub?.cancel();
    _tokenRefreshSub = null;
    _foregroundSub = null;
    _tapSub = null;

    // Remove this device's FCM token so logged-out user doesn't receive
    // notifications on this device.
    final uid = _currentUid;
    final token = _currentToken;
    final repo = _userRepository;
    if (uid != null && token != null && repo != null) {
      try {
        await repo.removeFcmToken(uid, token);
      } on Exception catch (e) {
        debugPrint('FCM token removal failed: $e');
      }
    }

    _currentToken = null;
    _currentUid = null;
    _userRepository = null;
    _initialized = false;
  }

  // ─── private ────────────────────────────────────────────────────────────────

  static Future<void> _initLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _localNotifications.initialize(settings: initSettings);

    // Create the high-importance channel on Android 8+
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _kChannelId,
            _kChannelName,
            importance: Importance.high,
          ),
        );
  }

  static void _navigate(Map<String, dynamic> data, GoRouter router) {
    final appointmentId = data['appointmentId'] as String?;
    final role = data['role'] as String?;
    if (appointmentId == null) return;

    if (role == 'instructor') {
      router.go('/instructor/appointments/$appointmentId');
    } else {
      router.go('/student/appointments/$appointmentId');
    }
  }
}
