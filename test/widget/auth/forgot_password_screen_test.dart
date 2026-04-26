import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:campusknock/presentation/auth/forgot_password/forgot_password_screen.dart';
import 'package:campusknock/data/repositories/auth_repository.dart';
import 'package:campusknock/presentation/shared/providers/repository_providers.dart';
import 'package:campusknock/core/localization/l10n/app_localizations.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepo;

  setUp(() {
    mockAuthRepo = MockAuthRepository();
  });

  Widget createSubject() {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockAuthRepo),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('tr'),
        home: ForgotPasswordScreen(),
      ),
    );
  }

  group('ForgotPasswordScreen Widget Tests', () {
    testWidgets('shows validation error on empty submit', (tester) async {
      await tester.pumpWidget(createSubject());
      await tester.pumpAndSettle();

      final submitBtn = find.byType(OutlinedButton);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.textContaining('boş'), findsWidgets);
    });

    testWidgets('shows loading then switches to success view', (tester) async {
      when(() => mockAuthRepo.sendPasswordReset('user@example.com'))
          .thenAnswer((_) async => {}); // Just complete

      await tester.pumpWidget(createSubject());
      await tester.pumpAndSettle();

      final emailField = find.byType(TextFormField);
      await tester.enterText(emailField, 'user@example.com');
      await tester.pumpAndSettle();

      final submitBtn = find.byType(OutlinedButton);
      await tester.tap(submitBtn);

      await tester.pumpAndSettle();

      // UI should transition to _buildEmailSentScreen and "E-posta Gönderildi" text appears
      expect(find.text('E-posta Gönderildi'), findsOneWidget);

      // Verify that the repository was called
      verify(() => mockAuthRepo.sendPasswordReset('user@example.com'))
          .called(1);
    });
  });
}
