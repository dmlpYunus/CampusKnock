import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/localization/l10n/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/models/user_model.dart';
import 'firebase_options.dart';
import 'presentation/shared/providers/auth_providers.dart';
import 'presentation/shared/providers/fcm_provider.dart';

/// Background message handler — runs in a separate isolate.
/// Firebase must be re-initialised here because the isolate is fresh.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // The in-app Firestore notification is written by whoever triggers the push,
  // so no additional work is needed here.
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env', mergeWith: {});

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Register the background message handler before the app starts
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  if (!kIsWeb) {
    FlutterError.onError =
        FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(FirebaseCrashlytics.instance.recordError(error, stack, fatal: true));
      return true;
    };
  }

  runApp(
    const ProviderScope(
      child: CampusKnockApp(),
    ),
  );
}

class CampusKnockApp extends ConsumerWidget {
  const CampusKnockApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keep FCM initializer alive for the lifetime of the app
    ref.watch(fcmInitializerProvider);

    final router = ref.watch(routerProvider);
    final user = ref.watch(currentUserProvider).asData?.value;

    final themeMode = user != null
        ? switch (user.theme) {
            AppThemeMode.light => ThemeMode.light,
            AppThemeMode.dark => ThemeMode.dark,
            _ => ThemeMode.system,
          }
        : ref.watch(guestThemeModeProvider);

    return MaterialApp.router(
      title: 'CampusKnock',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('tr'),
        Locale('en'),
      ],
      locale: user != null
          ? (user.language == AppLanguage.en
              ? const Locale('en')
              : const Locale('tr'))
          : ref.watch(guestLocaleProvider),
    );
  }
}
