import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/core/constants/app_constants.dart';
import 'package:campusknock/data/datasources/instructor_datasource.dart';
import 'package:campusknock/data/models/instructor_model.dart';

InstructorModel _instructor({
  String uid = 'inst-1',
  String title = 'Dr.',
  String departmentId = 'dept-cs',
  List<String> blockedDates = const [],
  List<BlockedSlot> blockedSlots = const [],
}) =>
    InstructorModel(
      uid: uid,
      title: title,
      departmentId: departmentId,
      blockedDates: blockedDates,
      blockedSlots: blockedSlots,
    );

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late InstructorDatasource datasource;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    datasource = InstructorDatasource(fakeFirestore);
  });

  // ── getInstructor ─────────────────────────────────────────────────────────

  group('InstructorDatasource.getInstructor', () {
    test('returns null when document does not exist', () async {
      expect(await datasource.getInstructor('no-uid'), isNull);
    });

    test('returns InstructorModel when document exists', () async {
      await datasource.createInstructor(
        _instructor(uid: 'i1', title: 'Prof. Dr.', departmentId: 'dept-math'),
      );

      final result = await datasource.getInstructor('i1');

      expect(result, isNotNull);
      expect(result!.uid, 'i1');
      expect(result.title, 'Prof. Dr.');
      expect(result.departmentId, 'dept-math');
    });
  });

  // ── getAllInstructors ─────────────────────────────────────────────────────

  group('InstructorDatasource.getAllInstructors', () {
    test('returns empty list when collection is empty', () async {
      expect(await datasource.getAllInstructors(), isEmpty);
    });

    test('returns all instructors', () async {
      await datasource.createInstructor(_instructor(uid: 'i1'));
      await datasource.createInstructor(_instructor(uid: 'i2'));
      await datasource.createInstructor(_instructor(uid: 'i3'));

      final result = await datasource.getAllInstructors();
      expect(result, hasLength(3));
    });
  });

  // ── createInstructor ──────────────────────────────────────────────────────

  group('InstructorDatasource.createInstructor', () {
    test('writes document with correct fields', () async {
      await datasource.createInstructor(
        _instructor(uid: 'i-new', title: 'Doç. Dr.', departmentId: 'dept-phys'),
      );

      final doc = await fakeFirestore
          .collection(AppConstants.instructorsCollection)
          .doc('i-new')
          .get();
      expect(doc.exists, isTrue);
      expect(doc['title'], 'Doç. Dr.');
      expect(doc['departmentId'], 'dept-phys');
    });
  });

  // ── updateInstructor ──────────────────────────────────────────────────────

  group('InstructorDatasource.updateInstructor', () {
    test('updates only the specified fields', () async {
      await datasource.createInstructor(
        _instructor(uid: 'i-upd', title: 'Dr.', departmentId: 'dept-cs'),
      );

      await datasource.updateInstructor('i-upd', {'title': 'Prof. Dr.'});

      final result = await datasource.getInstructor('i-upd');
      expect(result!.title, 'Prof. Dr.');
      expect(result.departmentId, 'dept-cs'); // unchanged
    });
  });

  // ── deleteInstructor ──────────────────────────────────────────────────────

  group('InstructorDatasource.deleteInstructor', () {
    test('removes the document', () async {
      await datasource.createInstructor(_instructor(uid: 'i-del'));

      await datasource.deleteInstructor('i-del');

      expect(await datasource.getInstructor('i-del'), isNull);
    });
  });

  // ── blockedDates ──────────────────────────────────────────────────────────

  group('InstructorDatasource blocked dates', () {
    test('addBlockedDate appends to array', () async {
      await datasource.createInstructor(_instructor(uid: 'i-bd'));

      await datasource.addBlockedDate('i-bd', '15.06.2025');

      final result = await datasource.getInstructor('i-bd');
      expect(result!.blockedDates, contains('15.06.2025'));
    });

    test('addBlockedDate does not duplicate', () async {
      await datasource.createInstructor(_instructor(uid: 'i-bd2'));

      await datasource.addBlockedDate('i-bd2', '20.06.2025');
      await datasource.addBlockedDate('i-bd2', '20.06.2025');

      final result = await datasource.getInstructor('i-bd2');
      expect(
        result!.blockedDates.where((d) => d == '20.06.2025'),
        hasLength(1),
      );
    });

    test('removeBlockedDate removes the date', () async {
      await datasource.createInstructor(
        _instructor(uid: 'i-bd3', blockedDates: ['10.06.2025', '11.06.2025']),
      );

      await datasource.removeBlockedDate('i-bd3', '10.06.2025');

      final result = await datasource.getInstructor('i-bd3');
      expect(result!.blockedDates, isNot(contains('10.06.2025')));
      expect(result.blockedDates, contains('11.06.2025'));
    });
  });

  // ── blockedSlots ──────────────────────────────────────────────────────────

  group('InstructorDatasource blocked slots', () {
    const slot1 = BlockedSlot(
      startTime: '09:00',
      endTime: '09:30',
      date: '01.07.2025',
    );
    const slot2 = BlockedSlot(
      startTime: '10:00',
      endTime: '10:30',
      date: '01.07.2025',
    );

    test('addBlockedSlot appends slot', () async {
      await datasource.createInstructor(_instructor(uid: 'i-bs1'));

      await datasource.addBlockedSlot('i-bs1', slot1);

      final result = await datasource.getInstructor('i-bs1');
      expect(result!.blockedSlots, hasLength(1));
      expect(result.blockedSlots.first.startTime, '09:00');
    });

    test('removeBlockedSlot removes matching slot and keeps others', () async {
      await datasource.createInstructor(
        _instructor(uid: 'i-bs2', blockedSlots: [slot1, slot2]),
      );

      await datasource.removeBlockedSlot('i-bs2', slot1);

      final result = await datasource.getInstructor('i-bs2');
      expect(result!.blockedSlots, hasLength(1));
      expect(result.blockedSlots.first.startTime, '10:00');
    });

    test('removeBlockedSlot on non-existent slot does not throw', () async {
      await datasource.createInstructor(_instructor(uid: 'i-bs3'));

      await expectLater(
        datasource.removeBlockedSlot('i-bs3', slot1),
        completes,
      );
    });
  });

  // ── watchInstructor ───────────────────────────────────────────────────────

  group('InstructorDatasource.watchInstructor', () {
    test('emits null when document does not exist', () async {
      expect(await datasource.watchInstructor('ghost').first, isNull);
    });

    test('emits model when document exists', () async {
      await datasource.createInstructor(_instructor(uid: 'i-w1'));

      final result = await datasource.watchInstructor('i-w1').first;
      expect(result, isNotNull);
      expect(result!.uid, 'i-w1');
    });
  });
}
