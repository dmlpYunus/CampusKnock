import 'package:flutter_test/flutter_test.dart';
import 'package:campusknock/data/models/appointment_model.dart';

/// Helper: creates a minimal AppointmentModel for testing computed properties.
/// [slotDate] follows DD.MM.YYYY format.
/// Pass '01.01.2020' for a past appointment, '01.01.2050' for a future one.
AppointmentModel _make({
  String slotDate = '01.01.2050',
  String startTime = '09:00',
  AppointmentStatus status = AppointmentStatus.pending,
}) =>
    AppointmentModel(
      id: 'test-id',
      studentId: 'student-1',
      instructorId: 'instructor-1',
      departmentId: 'dept-1',
      slotDate: slotDate,
      startTime: startTime,
      endTime: '09:30',
      status: status,
    );

void main() {
  // ─── isPast ───────────────────────────────────────────────────────────────────
  group('AppointmentModel.isPast', () {
    test('is false when appointment is in the future', () {
      expect(_make(slotDate: '01.01.2050').isPast, isFalse);
    });

    test('is true when appointment date is in the past', () {
      expect(_make(slotDate: '01.01.2020').isPast, isTrue);
    });

    test('is false when slotDate format is invalid', () {
      expect(_make(slotDate: 'invalid-date').isPast, isFalse);
    });

    test('is false when startTime format is invalid', () {
      // Even with a past date, invalid time means we cannot determine → false
      expect(_make(slotDate: '01.01.2020', startTime: 'bad-time').isPast,
          isFalse);
    });

    test('is false when slotDate has wrong number of parts', () {
      expect(_make(slotDate: '2020.01').isPast, isFalse);
    });
  });

  // ─── isCompleted ─────────────────────────────────────────────────────────────
  group('AppointmentModel.isCompleted', () {
    test('is true when status is approved AND appointment is past', () {
      expect(
        _make(slotDate: '01.01.2020', status: AppointmentStatus.approved)
            .isCompleted,
        isTrue,
      );
    });

    test('is false when status is approved but appointment is future', () {
      expect(
        _make(slotDate: '01.01.2050', status: AppointmentStatus.approved)
            .isCompleted,
        isFalse,
      );
    });

    test('is false when status is pending even if past', () {
      expect(
        _make(slotDate: '01.01.2020', status: AppointmentStatus.pending)
            .isCompleted,
        isFalse,
      );
    });

    test('is false when status is cancelled even if past', () {
      expect(
        _make(slotDate: '01.01.2020', status: AppointmentStatus.cancelled)
            .isCompleted,
        isFalse,
      );
    });

    test('is false when status is rejected even if past', () {
      expect(
        _make(slotDate: '01.01.2020', status: AppointmentStatus.rejected)
            .isCompleted,
        isFalse,
      );
    });
  });

  // ─── isMissed ─────────────────────────────────────────────────────────────────
  group('AppointmentModel.isMissed', () {
    test('is true when status is pending AND appointment is past', () {
      expect(
        _make(slotDate: '01.01.2020', status: AppointmentStatus.pending)
            .isMissed,
        isTrue,
      );
    });

    test('is false when status is pending but appointment is future', () {
      expect(
        _make(slotDate: '01.01.2050', status: AppointmentStatus.pending)
            .isMissed,
        isFalse,
      );
    });

    test('is false when status is approved even if past', () {
      expect(
        _make(slotDate: '01.01.2020', status: AppointmentStatus.approved)
            .isMissed,
        isFalse,
      );
    });

    test('is false when status is cancelled even if past', () {
      expect(
        _make(slotDate: '01.01.2020', status: AppointmentStatus.cancelled)
            .isMissed,
        isFalse,
      );
    });
  });

  // ─── isHistory ───────────────────────────────────────────────────────────────
  group('AppointmentModel.isHistory', () {
    test('is true when status is cancelled (regardless of date)', () {
      expect(
        _make(slotDate: '01.01.2050', status: AppointmentStatus.cancelled)
            .isHistory,
        isTrue,
      );
    });

    test('is true when status is rejected (regardless of date)', () {
      expect(
        _make(slotDate: '01.01.2050', status: AppointmentStatus.rejected)
            .isHistory,
        isTrue,
      );
    });

    test('is true when appointment date is past (even if pending)', () {
      expect(
        _make(slotDate: '01.01.2020', status: AppointmentStatus.pending)
            .isHistory,
        isTrue,
      );
    });

    test('is true when appointment is past and approved', () {
      expect(
        _make(slotDate: '01.01.2020', status: AppointmentStatus.approved)
            .isHistory,
        isTrue,
      );
    });

    test('is false when appointment is future and pending', () {
      expect(
        _make(slotDate: '01.01.2050', status: AppointmentStatus.pending)
            .isHistory,
        isFalse,
      );
    });

    test('is false when appointment is future and approved', () {
      expect(
        _make(slotDate: '01.01.2050', status: AppointmentStatus.approved)
            .isHistory,
        isFalse,
      );
    });
  });

  // ─── isActive ─────────────────────────────────────────────────────────────────
  group('AppointmentModel.isActive', () {
    test('is true when status is pending and appointment is future', () {
      expect(
        _make(slotDate: '01.01.2050', status: AppointmentStatus.pending)
            .isActive,
        isTrue,
      );
    });

    test('is true when status is approved and appointment is future', () {
      expect(
        _make(slotDate: '01.01.2050', status: AppointmentStatus.approved)
            .isActive,
        isTrue,
      );
    });

    test('is false when status is pending but appointment is past', () {
      expect(
        _make(slotDate: '01.01.2020', status: AppointmentStatus.pending)
            .isActive,
        isFalse,
      );
    });

    test('is false when status is approved but appointment is past', () {
      expect(
        _make(slotDate: '01.01.2020', status: AppointmentStatus.approved)
            .isActive,
        isFalse,
      );
    });

    test('is false when status is cancelled (future date)', () {
      expect(
        _make(slotDate: '01.01.2050', status: AppointmentStatus.cancelled)
            .isActive,
        isFalse,
      );
    });

    test('is false when status is rejected (future date)', () {
      expect(
        _make(slotDate: '01.01.2050', status: AppointmentStatus.rejected)
            .isActive,
        isFalse,
      );
    });
  });

  // ─── toFirestore ─────────────────────────────────────────────────────────────
  group('AppointmentModel.toFirestore', () {
    test('does not include "id" key in the map', () {
      final appt = _make();
      final map = appt.toFirestore();
      expect(map.containsKey('id'), isFalse);
    });

    test('includes required fields in the map', () {
      final appt = _make(status: AppointmentStatus.pending);
      final map = appt.toFirestore();
      expect(map.containsKey('studentId'), isTrue);
      expect(map.containsKey('instructorId'), isTrue);
      expect(map.containsKey('slotDate'), isTrue);
      expect(map.containsKey('startTime'), isTrue);
      expect(map.containsKey('status'), isTrue);
    });

    test('status is serialized as its string name', () {
      final map = _make(status: AppointmentStatus.approved).toFirestore();
      expect(map['status'], 'approved');
    });
  });
}
