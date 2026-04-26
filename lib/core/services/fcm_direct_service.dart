import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:googleapis_auth/auth_io.dart';

/// Sends FCM push notifications directly via the FCM HTTP v1 API using a
/// service account credential.
///
/// Used when Cloud Functions are disabled (Spark plan).  When Cloud Functions
/// are enabled (Blaze plan) the `onNotificationCreated` Cloud Function handles
/// push delivery instead — this service is never called in that case.
///
/// Setup: place your Firebase service account JSON at
/// `assets/service_account.json`.  The file is listed in pubspec.yaml so
/// Flutter bundles it, but it should be added to .gitignore because it
/// contains a private key.
class FcmDirectService {
  static const _assetPath = 'assets/service_account.json';
  static const _scope =
      'https://www.googleapis.com/auth/firebase.messaging';

  /// Returns true only when the service account file exists and contains a
  /// non-empty private_key.  A placeholder file (empty strings) returns false.
  static Future<bool> get isConfigured async {
    try {
      final jsonStr = await rootBundle.loadString(_assetPath);
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      final key = (data['private_key'] as String?) ?? '';
      return key.isNotEmpty;
    } on Object catch (_) {
      return false;
    }
  }

  /// Sends a push notification to each of the given [fcmTokens].
  ///
  /// Silently swallows errors so a failed push never breaks the main flow.
  static Future<void> sendToUser({
    required List<String> fcmTokens,
    required String title,
    required String body,
    required String role,
    String? appointmentId,
  }) async {
    if (fcmTokens.isEmpty) return;

    try {
      final jsonStr = await rootBundle.loadString(_assetPath);
      final accountJson = jsonDecode(jsonStr) as Map<String, dynamic>;
      final credentials = ServiceAccountCredentials.fromJson(accountJson);
      final projectId = Firebase.app().options.projectId;

      final client = await clientViaServiceAccount(credentials, [_scope]);
      try {
        final uri = Uri.parse(
          'https://fcm.googleapis.com/v1/projects/$projectId/messages:send',
        );

        for (final token in fcmTokens) {
          final response = await client.post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': {
                'token': token,
                'notification': {'title': title, 'body': body},
                'data': {
                  'appointmentId': ?appointmentId,
                  'role': role,
                },
                'android': {
                  'notification': {
                    'channel_id': 'campusknock_high',
                    'priority': 'HIGH',
                  },
                },
                'apns': {
                  'payload': {
                    'aps': {'sound': 'default'},
                  },
                },
              },
            }),
          );

          if (response.statusCode != 200) {
            debugPrint(
              'FcmDirectService: send failed [${response.statusCode}]: '
              '${response.body}',
            );
          }
        }
      } finally {
        client.close();
      }
    } on Object catch (e, s) {
      debugPrint('FcmDirectService.sendToUser error: $e\n$s');
    }
  }
}
