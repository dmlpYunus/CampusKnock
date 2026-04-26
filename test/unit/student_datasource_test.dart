import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/core/constants/app_constants.dart';
import 'package:campusknock/data/datasources/student_datasource.dart';
import 'package:campusknock/data/models/student_model.dart';

StudentModel _student({
  String uid = 'stu-1',
  String studentNumber = '20190001',
  String? departmentId,
}) =>
    StudentModel(
      uid: uid,
      studentNumber: studentNumber,
      departmentId: departmentId,
    );

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late StudentDatasource datasource;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    datasource = StudentDatasource(fakeFirestore);
  });

  // ── getStudent ────────────────────────────────────────────────────────────

  group('StudentDatasource.getStudent', () {
    test('returns null when document does not exist', () async {
      expect(await datasource.getStudent('no-uid'), isNull);
    });

    test('returns StudentModel when document exists', () async {
      await datasource.createStudent(_student(uid: 's1', studentNumber: '20190001'));

      final result = await datasource.getStudent('s1');

      expect(result, isNotNull);
      expect(result!.uid, 's1');
      expect(result.studentNumber, '20190001');
    });
  });

  // ── createStudent ─────────────────────────────────────────────────────────

  group('StudentDatasource.createStudent', () {
    test('writes document with correct fields', () async {
      await datasource.createStudent(
        _student(uid: 's-new', studentNumber: '20210042', departmentId: 'dept-cs'),
      );

      final doc = await fakeFirestore
          .collection(AppConstants.studentsCollection)
          .doc('s-new')
          .get();
      expect(doc.exists, isTrue);
      expect(doc['studentNumber'], '20210042');
      expect(doc['departmentId'], 'dept-cs');
    });
  });

  // ── updateStudent ─────────────────────────────────────────────────────────

  group('StudentDatasource.updateStudent', () {
    test('updates only the specified fields', () async {
      await datasource.createStudent(
        _student(uid: 's-upd', studentNumber: '20190002', departmentId: 'dept-a'),
      );

      await datasource.updateStudent('s-upd', {'departmentId': 'dept-b'});

      final result = await datasource.getStudent('s-upd');
      expect(result!.departmentId, 'dept-b');
      expect(result.studentNumber, '20190002'); // unchanged
    });
  });

  // ── getStudentByNumber ────────────────────────────────────────────────────

  group('StudentDatasource.getStudentByNumber', () {
    test('returns null when no student has that number', () async {
      expect(await datasource.getStudentByNumber('99999999'), isNull);
    });

    test('returns student with matching student number', () async {
      await datasource.createStudent(_student(uid: 's2', studentNumber: '20210001'));
      await datasource.createStudent(_student(uid: 's3', studentNumber: '20210002'));

      final result = await datasource.getStudentByNumber('20210001');

      expect(result, isNotNull);
      expect(result!.uid, 's2');
      expect(result.studentNumber, '20210001');
    });

    test('returns only the first match when multiple exist (limit 1)', () async {
      // Edge case: duplicate student numbers (shouldn't happen in prod, but
      // the datasource must not throw)
      await datasource.createStudent(_student(uid: 'sa', studentNumber: 'DUPE'));
      await datasource.createStudent(_student(uid: 'sb', studentNumber: 'DUPE'));

      final result = await datasource.getStudentByNumber('DUPE');
      expect(result, isNotNull); // returns one, not throws
    });
  });

  // ── getAllStudents ────────────────────────────────────────────────────────

  group('StudentDatasource.getAllStudents', () {
    test('returns empty list when collection is empty', () async {
      expect(await datasource.getAllStudents(), isEmpty);
    });

    test('returns all students', () async {
      await datasource.createStudent(_student(uid: 'x1', studentNumber: '1'));
      await datasource.createStudent(_student(uid: 'x2', studentNumber: '2'));

      final result = await datasource.getAllStudents();
      expect(result, hasLength(2));
    });
  });
}
