import 'package:flutter_test/flutter_test.dart';
import 'package:campusknock/data/models/instructor_model.dart';

void main() {
  group('InstructorModel.toFirestore', () {
    test('does not include "uid" key in the result map', () {
      const model = InstructorModel(
        uid: 'test-uid',
        title: 'Prof. Dr.',
        departmentId: 'dept-1',
      );
      final map = model.toFirestore();
      expect(map.containsKey('uid'), isFalse);
    });

    test('serializes workingHours correctly', () {
      const model = InstructorModel(
        uid: 'test-uid',
        title: 'Title',
        departmentId: 'dept-1',
        workingHours: WorkingHours(start: '08:00', end: '16:00'),
      );
      final map = model.toFirestore();
      expect(map['workingHours'], isA<Map<String, dynamic>>());
      final wh = map['workingHours'] as Map<String, dynamic>;
      expect(wh['start'], '08:00');
      expect(wh['end'], '16:00');
    });

    test('serializes weeklySlots correctly', () {
      const model = InstructorModel(
        uid: 'uid',
        title: 'Title',
        departmentId: 'dept-1',
        weeklySlots: [
          WeeklySlot(dayOfWeek: 1, startTime: '10:00', endTime: '12:00'),
        ],
      );
      final map = model.toFirestore();
      expect(map['weeklySlots'], isA<List<dynamic>>());
      final slotsList = map['weeklySlots'] as List<dynamic>;
      expect(slotsList.length, 1);
      expect(slotsList.first, isA<Map<String, dynamic>>());
      final firstSlot = slotsList.first as Map<String, dynamic>;
      expect(firstSlot['dayOfWeek'], 1);
    });

    test('serializes blockedSlots correctly', () {
      const model = InstructorModel(
        uid: 'uid',
        title: 'Title',
        departmentId: 'dept-1',
        blockedSlots: [
          BlockedSlot(name: 'Holiday', date: '01.01.2024'),
        ],
      );
      final map = model.toFirestore();
      expect(map['blockedSlots'], isA<List<dynamic>>());
      final blockedList = map['blockedSlots'] as List<dynamic>;
      expect(blockedList.length, 1);
      expect(blockedList.first, isA<Map<String, dynamic>>());
      final firstBlocked = blockedList.first as Map<String, dynamic>;
      expect(firstBlocked['name'], 'Holiday');
      expect(firstBlocked['date'], '01.01.2024');
    });
  });

  group('BlockedSlot.toJson', () {
    test('does not include null fields', () {
      const slot = BlockedSlot(date: '01.01.2024');
      final json = slot.toJson();
      expect(json.containsKey('name'), isFalse);
      expect(json.containsKey('endDate'), isFalse);
      expect(json.containsKey('startTime'), isFalse);
      expect(json.containsKey('endTime'), isFalse);
      expect(json['date'], '01.01.2024');
    });

    test('includes empty daysOfWeek array by default due to Freezed default', () {
      const slot = BlockedSlot(date: '01.01.2024');
      final json = slot.toJson();
      expect(json.containsKey('daysOfWeek'), isTrue);
      expect(json['daysOfWeek'], isEmpty);
    });
  });
}
