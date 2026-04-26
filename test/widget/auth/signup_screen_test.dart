import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:campusknock/core/localization/l10n/app_localizations.dart';
import 'package:campusknock/data/models/department_model.dart';
import 'package:campusknock/data/repositories/auth_repository.dart';
import 'package:campusknock/data/repositories/department_repository.dart';
import 'package:campusknock/data/repositories/student_repository.dart';
import 'package:campusknock/presentation/auth/signup/signup_screen.dart';
import 'package:campusknock/presentation/shared/providers/repository_providers.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockDepartmentRepository extends Mock implements DepartmentRepository {}

class _MockStudentRepository extends Mock implements StudentRepository {}

void main() {
  late _MockAuthRepository authRepo;
  late _MockDepartmentRepository deptRepo;
  late _MockStudentRepository studentRepo;

  const department = DepartmentModel(
    id: 'dept_cs',
    name: LocalizedString(
      tr: 'Bilgisayar Mühendisliği',
      en: 'Computer Engineering',
    ),
    createdBy: 'admin',
  );

  setUp(() {
    authRepo = _MockAuthRepository();
    deptRepo = _MockDepartmentRepository();
    studentRepo = _MockStudentRepository();

    when(() => deptRepo.getDepartments())
        .thenAnswer((_) async => const [department]);
    when(() => studentRepo.isStudentNumberTaken(any()))
        .thenAnswer((_) async => false);
  });

  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepo),
        departmentRepositoryProvider.overrideWithValue(deptRepo),
        studentRepositoryProvider.overrideWithValue(studentRepo),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('tr'),
        home: SignupScreen(),
      ),
    );
  }

  Future<void> tapRegister(WidgetTester tester) async {
    final registerButton = find.widgetWithText(OutlinedButton, 'Kayıt Ol');
    expect(registerButton, findsOneWidget);
    await tester.ensureVisible(registerButton);
    await tester.pumpAndSettle();
    await tester.tap(registerButton);
    await tester.pumpAndSettle();
  }

  group('SignupScreen', () {
    testWidgets('shows required-field errors and a department error when '
        'submitted empty', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      await tapRegister(tester);

      expect(find.text('Ad boş bırakılamaz'), findsOneWidget);
      expect(find.text('Soyad boş bırakılamaz'), findsOneWidget);
      expect(find.text('Email boş bırakılamaz'), findsOneWidget);
      expect(find.text('Öğrenci numarası boş bırakılamaz'), findsOneWidget);
      expect(find.text('Şifre boş bırakılamaz'), findsOneWidget);
      // The department field renders the label "Bölüm seçin" as both the
      // placeholder text AND the validator error, so we expect ≥2 matches.
      expect(find.text('Bölüm seçin'), findsAtLeastNWidgets(2));

      verifyNever(() => authRepo.signUp(
            firstName: any(named: 'firstName'),
            lastName: any(named: 'lastName'),
            email: any(named: 'email'),
            password: any(named: 'password'),
            studentNumber: any(named: 'studentNumber'),
            departmentId: any(named: 'departmentId'),
          ));
    });

    testWidgets('shows confirm-password mismatch error when passwords differ',
        (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      final passField = find.widgetWithText(TextFormField, 'Şifre').first;
      final confirmField =
          find.widgetWithText(TextFormField, 'Şifre Tekrar').first;

      await tester.ensureVisible(passField);
      await tester.pumpAndSettle();
      await tester.enterText(passField, 'Secret123!');

      await tester.ensureVisible(confirmField);
      await tester.pumpAndSettle();
      await tester.enterText(confirmField, 'Different456!');
      await tester.pumpAndSettle();

      await tapRegister(tester);

      expect(find.text('Şifreler eşleşmiyor'), findsOneWidget);
    });
  });
}
