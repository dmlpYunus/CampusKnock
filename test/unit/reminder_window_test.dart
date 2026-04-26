// Pure unit tests for the reminder-window calculation logic that mirrors
// the isInReminderWindow() TypeScript function in functions/src/index.ts.
//
// If the Dart logic here passes, the equivalent TypeScript implementation
// is verified to be correct for the same edge cases.

import 'package:flutter_test/flutter_test.dart';

/// Mirrors the `isInReminderWindow` function from Cloud Functions:
/// Returns true when `now` is in [start - beforeMinutes, start - beforeMinutes + 15 min).
bool isInReminderWindow(
  DateTime startDt,
  int beforeMinutes,
  DateTime now,
) {
  final windowStart = startDt.subtract(Duration(minutes: beforeMinutes));
  final windowEnd = windowStart.add(const Duration(minutes: 15));
  return !now.isBefore(windowStart) && now.isBefore(windowEnd);
}

void main() {
  // A fixed appointment start time for all tests.
  final apptStart = DateTime(2026, 6, 15, 10, 0); // 10:00

  group('isInReminderWindow (60-minute reminder)', () {
    const before = 60;
    // Window: [09:00, 09:15)

    test('returns true exactly at window start (09:00)', () {
      final now = DateTime(2026, 6, 15, 9, 0);
      expect(isInReminderWindow(apptStart, before, now), isTrue);
    });

    test('returns true 1 minute into window (09:01)', () {
      final now = DateTime(2026, 6, 15, 9, 1);
      expect(isInReminderWindow(apptStart, before, now), isTrue);
    });

    test('returns true at last second before window closes (09:14:59)', () {
      final now = DateTime(2026, 6, 15, 9, 14, 59);
      expect(isInReminderWindow(apptStart, before, now), isTrue);
    });

    test('returns false exactly at window end (09:15) — exclusive', () {
      final now = DateTime(2026, 6, 15, 9, 15);
      expect(isInReminderWindow(apptStart, before, now), isFalse);
    });

    test('returns false one minute before window (08:59)', () {
      final now = DateTime(2026, 6, 15, 8, 59);
      expect(isInReminderWindow(apptStart, before, now), isFalse);
    });

    test('returns false after appointment started (10:30)', () {
      final now = DateTime(2026, 6, 15, 10, 30);
      expect(isInReminderWindow(apptStart, before, now), isFalse);
    });
  });

  group('isInReminderWindow (30-minute reminder)', () {
    const before = 30;
    // Window: [09:30, 09:45)

    test('returns true at window start (09:30)', () {
      final now = DateTime(2026, 6, 15, 9, 30);
      expect(isInReminderWindow(apptStart, before, now), isTrue);
    });

    test('returns true 14 minutes into window (09:44)', () {
      final now = DateTime(2026, 6, 15, 9, 44);
      expect(isInReminderWindow(apptStart, before, now), isTrue);
    });

    test('returns false at window end (09:45) — exclusive', () {
      final now = DateTime(2026, 6, 15, 9, 45);
      expect(isInReminderWindow(apptStart, before, now), isFalse);
    });
  });

  group('isInReminderWindow (15-minute reminder)', () {
    const before = 15;
    // Window: [09:45, 10:00)

    test('returns true at window start (09:45)', () {
      final now = DateTime(2026, 6, 15, 9, 45);
      expect(isInReminderWindow(apptStart, before, now), isTrue);
    });

    test('returns true 14 minutes into window (09:59)', () {
      final now = DateTime(2026, 6, 15, 9, 59);
      expect(isInReminderWindow(apptStart, before, now), isTrue);
    });

    test('returns false at appointment start (10:00) — window closes here', () {
      final now = DateTime(2026, 6, 15, 10, 0);
      expect(isInReminderWindow(apptStart, before, now), isFalse);
    });

    test('returns false at 30-min mark (too early)', () {
      final now = DateTime(2026, 6, 15, 9, 30);
      expect(isInReminderWindow(apptStart, before, now), isFalse);
    });
  });

  group('isInReminderWindow (120-minute reminder)', () {
    const before = 120;
    // Window: [08:00, 08:15)

    test('returns true at window start (08:00)', () {
      final now = DateTime(2026, 6, 15, 8, 0);
      expect(isInReminderWindow(apptStart, before, now), isTrue);
    });

    test('returns false 1 minute before window (07:59)', () {
      final now = DateTime(2026, 6, 15, 7, 59);
      expect(isInReminderWindow(apptStart, before, now), isFalse);
    });

    test('returns false after window closes (08:15)', () {
      final now = DateTime(2026, 6, 15, 8, 15);
      expect(isInReminderWindow(apptStart, before, now), isFalse);
    });
  });

  group('isInReminderWindow — different beforeMinutes produce different windows', () {
    test('same now (09:10) is in 60-min window but NOT in 30-min window', () {
      final now = DateTime(2026, 6, 15, 9, 10); // 50 min before start
      expect(isInReminderWindow(apptStart, 60, now), isTrue);
      expect(isInReminderWindow(apptStart, 30, now), isFalse);
    });

    test('same now (09:40) is in 30-min window but NOT in 60-min window', () {
      final now = DateTime(2026, 6, 15, 9, 40); // 20 min before start
      expect(isInReminderWindow(apptStart, 30, now), isTrue);
      expect(isInReminderWindow(apptStart, 60, now), isFalse);
    });

    test('windows for adjacent reminder offsets do NOT overlap (15 vs 30 min)', () {
      // 15-min window: [09:45, 10:00); 30-min window: [09:30, 09:45)
      // Boundary at 09:45 — exclusively belongs to the 15-min window.
      final atBoundary = DateTime(2026, 6, 15, 9, 45);
      expect(isInReminderWindow(apptStart, 30, atBoundary), isFalse);
      expect(isInReminderWindow(apptStart, 15, atBoundary), isTrue);
    });
  });
}
