import 'package:flutter_test/flutter_test.dart';
import 'package:campusknock/core/utils/date_utils.dart';

void main() {
  // ─── formatDate ──────────────────────────────────────────────────────────────
  group('AppDateUtils.formatDate', () {
    test('formats DateTime to DD.MM.YYYY', () {
      expect(AppDateUtils.formatDate(DateTime(2024, 3, 15)), '15.03.2024');
    });

    test('pads single-digit day and month with zeros', () {
      expect(AppDateUtils.formatDate(DateTime(2024, 1, 5)), '05.01.2024');
    });

    test('handles end-of-year date', () {
      expect(AppDateUtils.formatDate(DateTime(2023, 12, 31)), '31.12.2023');
    });
  });

  // ─── formatTime ──────────────────────────────────────────────────────────────
  group('AppDateUtils.formatTime', () {
    test('formats DateTime to HH:mm with leading zero', () {
      expect(AppDateUtils.formatTime(DateTime(2024, 1, 1, 9, 30)), '09:30');
    });

    test('formats noon correctly', () {
      expect(AppDateUtils.formatTime(DateTime(2024, 1, 1, 12, 0)), '12:00');
    });

    test('formats midnight correctly', () {
      expect(AppDateUtils.formatTime(DateTime(2024, 1, 1, 0, 0)), '00:00');
    });

    test('formats 23:59 correctly', () {
      expect(AppDateUtils.formatTime(DateTime(2024, 1, 1, 23, 59)), '23:59');
    });
  });

  // ─── formatDateTime ──────────────────────────────────────────────────────────
  group('AppDateUtils.formatDateTime', () {
    test('formats to DD.MM.YYYY HH:mm', () {
      expect(
        AppDateUtils.formatDateTime(DateTime(2024, 6, 10, 14, 30)),
        '10.06.2024 14:30',
      );
    });

    test('pads single-digit values correctly', () {
      expect(
        AppDateUtils.formatDateTime(DateTime(2024, 1, 5, 9, 5)),
        '05.01.2024 09:05',
      );
    });
  });

  // ─── parseDate ───────────────────────────────────────────────────────────────
  group('AppDateUtils.parseDate', () {
    test('parses valid DD.MM.YYYY string correctly', () {
      final result = AppDateUtils.parseDate('15.03.2024');
      expect(result, isNotNull);
      expect(result!.day, 15);
      expect(result.month, 3);
      expect(result.year, 2024);
    });

    test('returns null for ISO format (wrong format)', () {
      expect(AppDateUtils.parseDate('2024-03-15'), isNull);
    });

    test('returns null for empty string', () {
      expect(AppDateUtils.parseDate(''), isNull);
    });

    test('returns null for non-date string', () {
      expect(AppDateUtils.parseDate('not-a-date'), isNull);
    });

    test('round-trips through formatDate → parseDate', () {
      final original = DateTime(2024, 7, 4);
      final formatted = AppDateUtils.formatDate(original);
      final parsed = AppDateUtils.parseDate(formatted);
      expect(parsed?.day, original.day);
      expect(parsed?.month, original.month);
      expect(parsed?.year, original.year);
    });
  });

  // ─── parseTime ───────────────────────────────────────────────────────────────
  group('AppDateUtils.parseTime', () {
    test('parses valid HH:mm string correctly', () {
      final result = AppDateUtils.parseTime('09:30');
      expect(result, isNotNull);
      expect(result!.hour, 9);
      expect(result.minute, 30);
    });

    test('parses midnight (00:00)', () {
      final result = AppDateUtils.parseTime('00:00');
      expect(result?.hour, 0);
      expect(result?.minute, 0);
    });

    test('returns null for 12-hour AM/PM format', () {
      expect(AppDateUtils.parseTime('9:30 AM'), isNull);
    });

    test('returns null for non-time string', () {
      expect(AppDateUtils.parseTime('not-a-time'), isNull);
    });

    test('round-trips through formatTime → parseTime', () {
      final original = DateTime(2024, 1, 1, 14, 45);
      final formatted = AppDateUtils.formatTime(original);
      final parsed = AppDateUtils.parseTime(formatted);
      expect(parsed?.hour, original.hour);
      expect(parsed?.minute, original.minute);
    });
  });

  // ─── generateSlots ───────────────────────────────────────────────────────────
  group('AppDateUtils.generateSlots', () {
    test('generates 4 slots for 09:00 to 11:00', () {
      final slots = AppDateUtils.generateSlots('09:00', '11:00');
      expect(slots, ['09:00', '09:30', '10:00', '10:30']);
    });

    test('generates 16 slots for a full 09:00–17:00 working day', () {
      final slots = AppDateUtils.generateSlots('09:00', '17:00');
      expect(slots.length, 16);
      expect(slots.first, '09:00');
      expect(slots.last, '16:30');
    });

    test('generates exactly 1 slot when range is exactly 30 minutes', () {
      final slots = AppDateUtils.generateSlots('09:00', '09:30');
      expect(slots, ['09:00']);
    });

    test('returns empty list when end is before start', () {
      expect(AppDateUtils.generateSlots('17:00', '09:00'), isEmpty);
    });

    test('returns empty list when start equals end', () {
      expect(AppDateUtils.generateSlots('09:00', '09:00'), isEmpty);
    });

    test('returns empty list for invalid start time', () {
      expect(AppDateUtils.generateSlots('invalid', '17:00'), isEmpty);
    });

    test('returns empty list for invalid end time', () {
      expect(AppDateUtils.generateSlots('09:00', 'invalid'), isEmpty);
    });

    test('all generated slot strings are valid HH:mm format', () {
      final slots = AppDateUtils.generateSlots('09:00', '12:00');
      for (final slot in slots) {
        expect(slot, matches(RegExp(r'^\d{2}:\d{2}$')));
      }
    });
  });

  // ─── isDateInPast ─────────────────────────────────────────────────────────────
  group('AppDateUtils.isDateInPast', () {
    test('returns true for a clearly past date (2020)', () {
      expect(AppDateUtils.isDateInPast('01.01.2020'), isTrue);
    });

    test('returns false for a clearly future date (2050)', () {
      expect(AppDateUtils.isDateInPast('01.01.2050'), isFalse);
    });

    test('returns false for invalid date string', () {
      expect(AppDateUtils.isDateInPast('not-a-date'), isFalse);
    });

    test('returns false for empty string', () {
      expect(AppDateUtils.isDateInPast(''), isFalse);
    });

    test('returns false for today (today is not strictly before today)', () {
      final now = DateTime.now();
      final todayStr =
          '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';
      expect(AppDateUtils.isDateInPast(todayStr), isFalse);
    });
  });

  // ─── isAppointmentPast ────────────────────────────────────────────────────────
  group('AppDateUtils.isAppointmentPast', () {
    test('returns true for a past date and time', () {
      expect(AppDateUtils.isAppointmentPast('01.01.2020', '09:00'), isTrue);
    });

    test('returns false for a future date and time', () {
      expect(AppDateUtils.isAppointmentPast('01.01.2050', '09:00'), isFalse);
    });

    test('returns false for invalid date string', () {
      expect(AppDateUtils.isAppointmentPast('not-a-date', '09:00'), isFalse);
    });

    test('returns false for invalid time string', () {
      expect(AppDateUtils.isAppointmentPast('01.01.2020', 'not-a-time'),
          isFalse);
    });

    test('returns false for both invalid date and time', () {
      expect(AppDateUtils.isAppointmentPast('bad-date', 'bad-time'), isFalse);
    });
  });
}
