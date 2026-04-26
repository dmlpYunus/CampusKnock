import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:campusknock/presentation/auth/login/login_screen.dart';

import 'package:campusknock/presentation/shared/providers/repository_providers.dart';
import 'package:campusknock/data/repositories/auth_repository.dart';
import 'package:campusknock/data/models/user_model.dart';
import 'package:campusknock/core/localization/l10n/app_localizations.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepo;

  setUp(() {
    mockAuthRepo = MockAuthRepository();
    // Initialize dotenv with an empty map so FeatureFlags.firstSetupEnabled
    // doesn't throw NotInitializedError during widget build.
    dotenv.loadFromString(isOptional: true);
  });

  Widget createSubject() {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockAuthRepo),
      ],
      // AppLocalizations getters return lists that cannot evaluate to const at compile-time here
      // ignore: prefer_const_constructors
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('tr'),
        home: const LoginScreen(),
      ),
    );
  }

  group('LoginScreen Widget Tests', () {
    testWidgets('shows validation errors when fields are empty', (tester) async {
      await tester.pumpWidget(createSubject());
      await tester.pumpAndSettle(); // Wait for AsyncNotifier build()

      // Find the login button
      final loginButton = find.byType(OutlinedButton);
      expect(loginButton, findsOneWidget);

      // Tap it without entering text
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      // "boş bırakılamaz" message should appear twice (email and password)
      expect(find.textContaining('boş'), findsWidgets);
      
      // The authenticaton method should NEVER be called on error
      verifyNever(() => mockAuthRepo.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ));
    });

    testWidgets('shows loading indicator when signIn is processing', (tester) async {
      // Simulate a slightly delayed login process to capture the loading state
      final completer = Completer<UserModel>();
      when(() => mockAuthRepo.signIn(
            email: 'test@university.edu.tr',
            password: 'Password1',
          )).thenAnswer((_) => completer.future);

      await tester.pumpWidget(createSubject());
      await tester.pumpAndSettle(); // Wait for AsyncNotifier build()

      // Enter valid email
      await tester.enterText(
        find.byType(TextFormField).first,
        'test@university.edu.tr',
      );
      
      // Enter valid password
      await tester.enterText(
        find.byType(TextFormField).last,
        'Password1',
      );

      await tester.pumpAndSettle(); // settle text updates

      // Tap Login
      await tester.tap(find.byType(OutlinedButton));
      await tester.pump(); // Start the async action

      // CircularProgressIndicator should appear
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // Button should disappear
      expect(find.byType(OutlinedButton), findsNothing);

      // Resolve the future to stop loading
      completer.complete(const UserModel(
        uid: 'user-1',
        firstName: 'Test',
        lastName: 'User',
        email: 'test@university.edu.tr',
        role: UserRole.student,
      ));
      await tester.pumpAndSettle();

      // Loading should be gone, button returns or screen changes
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows error dialog when login fails', (tester) async {
      when(() => mockAuthRepo.signIn(
            email: 'test@university.edu.tr',
            password: 'BadPassword',
          )).thenThrow(Exception('wrong-password'));

      await tester.pumpWidget(createSubject());
      await tester.pumpAndSettle(); // Wait for AsyncNotifier build()

      // Enter email
      await tester.enterText(
        find.byType(TextFormField).first,
        'test@university.edu.tr',
      );
      
      // Enter bad password
      await tester.enterText(
        find.byType(TextFormField).last,
        'BadPassword',
      );

      // Tap Login
      await tester.tap(find.byType(OutlinedButton));
      await tester.pumpAndSettle(); 

      // Expect an AlertDialog dialog to be shown
      expect(find.byType(AlertDialog), findsOneWidget);
      // Expect our mapped friendly error text for wrong credentials
      expect(find.textContaining('Email veya şifre hatalı'), findsOneWidget);
    });
  });
}
