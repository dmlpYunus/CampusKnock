import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/models/settings_model.dart';

void main() {
  group('GlobalSettings defaults', () {
    test('uses documented defaults when no fields are provided', () {
      const settings = GlobalSettings();
      expect(settings.maxActiveAppointmentsPerInstructor, 2);
      expect(settings.deadlineEnabled, isTrue);
      expect(settings.deadlineNearMinutes, 30);
      expect(settings.deadlineMidMinutes, 60);
      expect(settings.responseDeadlineHours, 24);
    });
  });

  group('GlobalSettings JSON round-trip', () {
    test('preserves explicit values', () {
      const original = GlobalSettings(
        maxActiveAppointmentsPerInstructor: 5,
        deadlineEnabled: false,
        deadlineNearMinutes: 10,
        deadlineMidMinutes: 45,
        responseDeadlineHours: 48,
      );
      final restored = GlobalSettings.fromJson(original.toJson());
      expect(restored, original);
    });

    test('fromJson({}) yields the defaults (defensive against missing fields)',
        () {
      final settings = GlobalSettings.fromJson(<String, dynamic>{});
      expect(settings.maxActiveAppointmentsPerInstructor, 2);
      expect(settings.responseDeadlineHours, 24);
      expect(settings.deadlineEnabled, isTrue);
    });
  });

  test('copyWith only changes provided fields', () {
    const original = GlobalSettings();
    final updated = original.copyWith(responseDeadlineHours: 12);
    expect(updated.responseDeadlineHours, 12);
    expect(updated.maxActiveAppointmentsPerInstructor,
        original.maxActiveAppointmentsPerInstructor);
  });
}
