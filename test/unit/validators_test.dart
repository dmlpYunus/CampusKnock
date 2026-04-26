import 'package:flutter_test/flutter_test.dart';
import 'package:campusknock/core/utils/validators.dart';

void main() {
  // ─── email() ─────────────────────────────────────────────────────────────────
  group('AppValidators.email', () {
    test('returns error when null', () {
      expect(AppValidators.email(null), isNotNull);
    });

    test('returns error when empty', () {
      expect(AppValidators.email(''), isNotNull);
    });

    test('returns error for missing @ symbol', () {
      expect(AppValidators.email('notanemail'), isNotNull);
    });

    test('returns error for missing TLD', () {
      expect(AppValidators.email('user@domain'), isNotNull);
    });

    test('returns null for valid email', () {
      expect(AppValidators.email('user@example.com'), isNull);
    });
  });

  // ─── emailValidator(locale) ───────────────────────────────────────────────────
  group('AppValidators.emailValidator', () {
    test('TR - returns Turkish error when empty', () {
      final validator = AppValidators.emailValidator('tr');
      expect(validator(''), contains('boş'));
    });

    test('EN - returns English error when empty', () {
      final validator = AppValidators.emailValidator('en');
      expect(validator(''), contains('cannot be empty'));
    });

    test('TR - returns Turkish error for invalid format', () {
      final validator = AppValidators.emailValidator('tr');
      expect(validator('bad-email'), contains('Geçerli'));
    });

    test('EN - returns English error for invalid format', () {
      final validator = AppValidators.emailValidator('en');
      expect(validator('bad-email'), contains('valid'));
    });

    test('returns null for valid email - TR locale', () {
      expect(AppValidators.emailValidator('tr')('user@example.com'), isNull);
    });

    test('returns null for valid email - EN locale', () {
      expect(AppValidators.emailValidator('en')('user@example.com'), isNull);
    });
  });

  // ─── password() ──────────────────────────────────────────────────────────────
  group('AppValidators.password', () {
    test('returns error when null', () {
      expect(AppValidators.password(null), isNotNull);
    });

    test('returns error when empty', () {
      expect(AppValidators.password(''), isNotNull);
    });

    test('returns error when shorter than 8 characters', () {
      expect(AppValidators.password('Ab1'), isNotNull);
    });

    test('returns error when no uppercase letter', () {
      expect(AppValidators.password('password1'), isNotNull);
    });

    test('returns error when no digit', () {
      expect(AppValidators.password('PasswordA'), isNotNull);
    });

    test('returns null for valid password (>= 8 chars, uppercase, digit)', () {
      expect(AppValidators.password('Password1'), isNull);
    });

    test('returns null for long complex password', () {
      expect(AppValidators.password('MySecurePass99!'), isNull);
    });
  });

  // ─── passwordLocalized() ─────────────────────────────────────────────────────
  group('AppValidators.passwordLocalized', () {
    test('TR - empty password returns Turkish error', () {
      expect(AppValidators.passwordLocalized('', 'tr'), contains('boş'));
    });

    test('EN - empty password returns English error', () {
      expect(
          AppValidators.passwordLocalized('', 'en'), contains('cannot be empty'));
    });

    test('TR - too short returns Turkish error', () {
      expect(AppValidators.passwordLocalized('Ab1', 'tr'), contains('karakter'));
    });

    test('EN - too short returns English error', () {
      expect(
          AppValidators.passwordLocalized('Ab1', 'en'), contains('characters'));
    });

    test('TR - no uppercase returns Turkish error', () {
      expect(
          AppValidators.passwordLocalized('password1', 'tr'), contains('büyük'));
    });

    test('EN - no uppercase returns English error', () {
      expect(AppValidators.passwordLocalized('password1', 'en'),
          contains('uppercase'));
    });

    test('TR - no digit returns Turkish error', () {
      expect(
          AppValidators.passwordLocalized('PasswordA', 'tr'), contains('rakam'));
    });

    test('EN - no digit returns English error', () {
      expect(
          AppValidators.passwordLocalized('PasswordA', 'en'), contains('number'));
    });

    test('valid password returns null - TR', () {
      expect(AppValidators.passwordLocalized('Password1', 'tr'), isNull);
    });

    test('valid password returns null - EN', () {
      expect(AppValidators.passwordLocalized('Password1', 'en'), isNull);
    });
  });

  // ─── confirmPassword() ───────────────────────────────────────────────────────
  group('AppValidators.confirmPassword', () {
    test('returns error when confirm is null', () {
      expect(AppValidators.confirmPassword(null, 'Password1'), isNotNull);
    });

    test('returns error when confirm is empty', () {
      expect(AppValidators.confirmPassword('', 'Password1'), isNotNull);
    });

    test('returns error when passwords do not match', () {
      expect(
          AppValidators.confirmPassword('Password2', 'Password1'), isNotNull);
    });

    test('returns null when passwords match', () {
      expect(AppValidators.confirmPassword('Password1', 'Password1'), isNull);
    });

    test('TR - empty confirm shows Turkish error containing "boş"', () {
      final result =
          AppValidators.confirmPassword('', 'Password1', locale: 'tr');
      expect(result, contains('boş'));
    });

    test('TR - mismatch shows Turkish error', () {
      final result =
          AppValidators.confirmPassword('pw1', 'pw2', locale: 'tr');
      expect(result, contains('eşleşmiyor'));
    });

    test('EN - mismatch shows English error', () {
      final result =
          AppValidators.confirmPassword('pw1', 'pw2', locale: 'en');
      expect(result, contains('do not match'));
    });

    test('EN - empty confirm shows English error', () {
      final result =
          AppValidators.confirmPassword('', 'Password1', locale: 'en');
      expect(result, contains('confirm'));
    });
  });

  // ─── required() ──────────────────────────────────────────────────────────────
  group('AppValidators.required', () {
    test('returns error for null', () {
      expect(AppValidators.required(null), isNotNull);
    });

    test('returns error for empty string', () {
      expect(AppValidators.required(''), isNotNull);
    });

    test('returns error for whitespace-only string', () {
      expect(AppValidators.required('   '), isNotNull);
    });

    test('returns null for a non-empty value', () {
      expect(AppValidators.required('hello'), isNull);
    });

    test('TR - error includes the provided label', () {
      final result = AppValidators.required('', label: 'Ad', locale: 'tr');
      expect(result, contains('Ad'));
    });

    test('EN - error includes the provided label', () {
      final result =
          AppValidators.required('', label: 'Name', locale: 'en');
      expect(result, contains('Name'));
    });

    test('TR - uses default label when none provided', () {
      final result = AppValidators.required('', locale: 'tr');
      expect(result, contains('Bu alan'));
    });

    test('EN - uses default label when none provided', () {
      final result = AppValidators.required('', locale: 'en');
      expect(result, contains('This field'));
    });
  });

  // ─── studentNumber() ─────────────────────────────────────────────────────────
  group('AppValidators.studentNumber', () {
    test('returns error for null', () {
      expect(AppValidators.studentNumber(null), isNotNull);
    });

    test('returns error for empty string', () {
      expect(AppValidators.studentNumber(''), isNotNull);
    });

    test('returns error for whitespace-only string', () {
      expect(AppValidators.studentNumber('   '), isNotNull);
    });

    test('returns null for valid student number', () {
      expect(AppValidators.studentNumber('20210001'), isNull);
    });
  });

  // ─── studentNumberLocalized() ────────────────────────────────────────────────
  group('AppValidators.studentNumberLocalized', () {
    test('TR - returns Turkish error for empty', () {
      final result = AppValidators.studentNumberLocalized('', 'tr');
      expect(result, contains('numara'));
    });

    test('EN - returns English error for empty', () {
      final result = AppValidators.studentNumberLocalized('', 'en');
      expect(result, contains('cannot be empty'));
    });

    test('returns null for valid number - TR', () {
      expect(
          AppValidators.studentNumberLocalized('20210001', 'tr'), isNull);
    });

    test('returns null for valid number - EN', () {
      expect(
          AppValidators.studentNumberLocalized('20210001', 'en'), isNull);
    });
  });

  // ─── requiredMessage() ───────────────────────────────────────────────────────
  group('AppValidators.requiredMessage', () {
    test('TR - returns Turkish required message', () {
      expect(AppValidators.requiredMessage('tr'), contains('boş bırakılamaz'));
    });

    test('EN - returns English required message', () {
      expect(
          AppValidators.requiredMessage('en'), contains('cannot be empty'));
    });
  });
}
