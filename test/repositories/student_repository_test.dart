import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/datasources/student_datasource.dart';
import 'package:campusknock/data/models/student_model.dart';
import 'package:campusknock/data/repositories/student_repository.dart';

class _FakeStudentDatasource implements StudentDatasource {
  final Map<String, StudentModel> byUid = {};
  final Map<String, StudentModel> byNumber = {};
  final List<StudentModel> created = [];
  final List<({String uid, Map<String, dynamic> data})> updates = [];

  @override
  Future<StudentModel?> getStudent(String uid) async => byUid[uid];

  @override
  Future<void> createStudent(StudentModel student) async {
    created.add(student);
    byUid[student.uid] = student;
    byNumber[student.studentNumber] = student;
  }

  @override
  Future<void> updateStudent(String uid, Map<String, dynamic> data) async {
    updates.add((uid: uid, data: data));
  }

  @override
  Future<StudentModel?> getStudentByNumber(String studentNumber) async =>
      byNumber[studentNumber];

  @override
  Future<List<StudentModel>> getAllStudents() async => byUid.values.toList();
}

void main() {
  late _FakeStudentDatasource fake;
  late StudentRepository repository;

  setUp(() {
    fake = _FakeStudentDatasource();
    repository = StudentRepository(fake);
  });

  group('StudentRepository.isStudentNumberTaken', () {
    test('returns false when no student has that number', () async {
      expect(await repository.isStudentNumberTaken('999'), isFalse);
    });

    test('returns true when a different student already has that number',
        () async {
      fake.byNumber['42'] = const StudentModel(uid: 'u1', studentNumber: '42');
      expect(await repository.isStudentNumberTaken('42'), isTrue);
    });

    test('returns false when the number belongs to the excluded uid (self)',
        () async {
      fake.byNumber['42'] = const StudentModel(uid: 'u1', studentNumber: '42');
      expect(
        await repository.isStudentNumberTaken('42', excludeUid: 'u1'),
        isFalse,
      );
    });

    test('returns true when number belongs to someone other than excluded uid',
        () async {
      fake.byNumber['42'] = const StudentModel(uid: 'u2', studentNumber: '42');
      expect(
        await repository.isStudentNumberTaken('42', excludeUid: 'u1'),
        isTrue,
      );
    });
  });

  group('StudentRepository pass-through methods', () {
    test('getStudent returns datasource value', () async {
      const s = StudentModel(uid: 'u1', studentNumber: '1');
      fake.byUid['u1'] = s;
      expect(await repository.getStudent('u1'), s);
    });

    test('createStudent forwards to datasource', () async {
      const s = StudentModel(uid: 'u1', studentNumber: '1');
      await repository.createStudent(s);
      expect(fake.created, [s]);
    });

    test('updateStudent forwards uid + data', () async {
      await repository.updateStudent('u1', {'studentNumber': '99'});
      expect(fake.updates, hasLength(1));
      expect(fake.updates.first.uid, 'u1');
      expect(fake.updates.first.data, {'studentNumber': '99'});
    });

    test('getStudentByNumber returns datasource value', () async {
      const s = StudentModel(uid: 'u1', studentNumber: '42');
      fake.byNumber['42'] = s;
      expect(await repository.getStudentByNumber('42'), s);
    });

    test('getAllStudents returns datasource list', () async {
      const a = StudentModel(uid: 'u1', studentNumber: '1');
      const b = StudentModel(uid: 'u2', studentNumber: '2');
      fake.byUid['u1'] = a;
      fake.byUid['u2'] = b;
      final all = await repository.getAllStudents();
      expect(all.toSet(), {a, b});
    });
  });
}
