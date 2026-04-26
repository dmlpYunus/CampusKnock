import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/models/instructor_model.dart';
import 'package:campusknock/data/models/user_model.dart';
import 'package:campusknock/data/datasources/instructor_datasource.dart';
import 'package:campusknock/data/datasources/user_datasource.dart';
import 'package:campusknock/data/repositories/instructor_repository.dart';

// ─── Fakes ───────────────────────────────────────────────────────────────────

class _FakeInstructorDatasource implements InstructorDatasource {
  String? createdInstructorId;
  String? deletedInstructorId;
  String? updatedInstructorId;
  Map<String, dynamic>? updatedData;

  @override
  Future<void> createInstructor(InstructorModel instructor) async {
    createdInstructorId = instructor.uid;
  }

  @override
  Future<void> deleteInstructor(String uid) async {
    deletedInstructorId = uid;
  }

  @override
  Future<void> updateInstructor(String uid, Map<String, dynamic> data) async {
    updatedInstructorId = uid;
    updatedData = data;
  }

  // Define unused methods returning dynamic explicitly to avoid casting errors on unimplemented members
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getInstructor) return Future<InstructorModel?>.value(null);
    if (invocation.memberName == #watchInstructor) return Stream<InstructorModel?>.value(null);
    if (invocation.memberName == #getAllInstructors) return Future<List<InstructorModel>>.value([]);
    if (invocation.memberName == #addBlockedDate) return Future<void>.value();
    if (invocation.memberName == #removeBlockedDate) return Future<void>.value();
    if (invocation.memberName == #addBlockedSlot) return Future<void>.value();
    if (invocation.memberName == #removeBlockedSlot) return Future<void>.value();
    
    return super.noSuchMethod(invocation);
  }
}

class _FakeUserDatasource implements UserDatasource {
  String? createdUserId;
  String? updatedUserId;
  Map<String, dynamic>? updatedData;

  @override
  Future<void> createUser(UserModel user) async {
    createdUserId = user.uid;
  }

  @override
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    updatedUserId = uid;
    updatedData = data;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getUser) return Future<UserModel?>.value(null);
    if (invocation.memberName == #watchUser) return Stream<UserModel?>.value(null);
    if (invocation.memberName == #addFcmToken) return Future<void>.value();
    if (invocation.memberName == #removeFcmToken) return Future<void>.value();
    
    return super.noSuchMethod(invocation);
  }
}

// ─── Tests ───────────────────────────────────────────────────────────────────

void main() {
  late _FakeInstructorDatasource fakeInstructorDs;
  late _FakeUserDatasource fakeUserDs;
  late InstructorRepository repository;

  setUp(() {
    fakeInstructorDs = _FakeInstructorDatasource();
    fakeUserDs = _FakeUserDatasource();
    repository = InstructorRepository(
      instructorDatasource: fakeInstructorDs,
      userDatasource: fakeUserDs,
    );
  });

  group('InstructorRepository.createInstructor', () {
    test('creates user doc and instructor doc concurrently', () async {
      const user = UserModel(
        uid: 'user-1',
        firstName: 'John',
        lastName: 'Doe',
        email: 'john@example.com',
        role: UserRole.instructor,
      );
      const instructor = InstructorModel(
        uid: 'user-1',
        title: 'Dr.',
        departmentId: 'dept-1',
      );

      await repository.createInstructor(user: user, instructor: instructor);

      expect(fakeUserDs.createdUserId, 'user-1');
      expect(fakeInstructorDs.createdInstructorId, 'user-1');
    });
  });

  group('InstructorRepository.deleteInstructor', () {
    test('deletes instructor doc and marks user as inactive', () async {
      await repository.deleteInstructor('inst-123');

      expect(fakeInstructorDs.deletedInstructorId, 'inst-123');
      expect(fakeUserDs.updatedUserId, 'inst-123');
      expect(fakeUserDs.updatedData?['isActive'], isFalse);
    });
  });

  group('InstructorRepository.updateAvailability', () {
    test('updates weeklySlots when provided', () async {
      const slots = [
        WeeklySlot(dayOfWeek: 2, startTime: '09:00', endTime: '12:00'),
      ];

      await repository.updateAvailability('inst-1', weeklySlots: slots);

      expect(fakeInstructorDs.updatedInstructorId, 'inst-1');
      expect(fakeInstructorDs.updatedData?.containsKey('weeklySlots'), isTrue);
      
      final updatedSlots = fakeInstructorDs.updatedData?['weeklySlots'] as List<dynamic>;
      expect(updatedSlots.length, 1);
      final firstSlot = updatedSlots.first as Map<String, dynamic>;
      expect(firstSlot['dayOfWeek'], 2);
    });

    test('updates workingHours when provided', () async {
      const hours = WorkingHours(start: '10:00', end: '15:00');

      await repository.updateAvailability('inst-1', workingHours: hours);

      expect(fakeInstructorDs.updatedInstructorId, 'inst-1');
      expect(fakeInstructorDs.updatedData?.containsKey('workingHours'), isTrue);
      
      final updatedHours = fakeInstructorDs.updatedData?['workingHours'] as Map;
      expect(updatedHours['start'], '10:00');
      expect(updatedHours['end'], '15:00');
    });

    test('does not update missing fields', () async {
      // Only workingHours provided
      const hours = WorkingHours();
      await repository.updateAvailability('inst-1', workingHours: hours);

      expect(fakeInstructorDs.updatedData?.containsKey('weeklySlots'), isFalse);
    });
  });
}
