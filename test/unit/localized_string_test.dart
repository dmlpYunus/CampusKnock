import 'package:flutter_test/flutter_test.dart';
import 'package:campusknock/data/models/department_model.dart';

void main() {
  const ls = LocalizedString(
    tr: 'Bilgisayar Mühendisliği',
    en: 'Computer Engineering',
  );

  // ─── localized() ─────────────────────────────────────────────────────────────
  group('LocalizedString.localized', () {
    test('returns Turkish string for "tr" locale code', () {
      expect(ls.localized('tr'), 'Bilgisayar Mühendisliği');
    });

    test('returns English string for "en" locale code', () {
      expect(ls.localized('en'), 'Computer Engineering');
    });

    test('falls back to Turkish for an unknown locale code', () {
      expect(ls.localized('fr'), 'Bilgisayar Mühendisliği');
    });

    test('falls back to Turkish for German locale code', () {
      expect(ls.localized('de'), 'Bilgisayar Mühendisliği');
    });

    test('falls back to Turkish for empty locale code', () {
      expect(ls.localized(''), 'Bilgisayar Mühendisliği');
    });

    test('works correctly with single-word strings', () {
      const simple = LocalizedString(tr: 'Matematik', en: 'Mathematics');
      expect(simple.localized('tr'), 'Matematik');
      expect(simple.localized('en'), 'Mathematics');
    });

    test('is case-sensitive: "EN" is not treated as English', () {
      // Locale codes are always lowercase in Flutter
      expect(ls.localized('EN'), 'Bilgisayar Mühendisliği');
    });
  });
}
