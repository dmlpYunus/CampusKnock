import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/models/student_model.dart';

void main() {
  group('StudentModel', () {
    test('JSON round-trip preserves all fields', () {
      const original = StudentModel(
        uid: 'u1',
        studentNumber: '2024001',
        departmentId: 'dept_cs',
      );

      final json = original.toJson();
      final restored = StudentModel.fromJson(json);

      expect(restored, original);
    });

    test('departmentId is optional and round-trips as null', () {
      const original = StudentModel(uid: 'u1', studentNumber: '2024001');
      final restored = StudentModel.fromJson(original.toJson());
      expect(restored.departmentId, isNull);
      expect(restored, original);
    });

    test('toFirestore strips uid (it is the document id)', () {
      const model = StudentModel(
        uid: 'u1',
        studentNumber: '2024001',
        departmentId: 'dept_cs',
      );
      final map = model.toFirestore();
      expect(map.containsKey('uid'), isFalse);
      expect(map['studentNumber'], '2024001');
      expect(map['departmentId'], 'dept_cs');
    });

    test('copyWith updates only the changed field', () {
      const original = StudentModel(
        uid: 'u1',
        studentNumber: '2024001',
        departmentId: 'dept_cs',
      );
      final updated = original.copyWith(departmentId: 'dept_math');
      expect(updated.uid, 'u1');
      expect(updated.studentNumber, '2024001');
      expect(updated.departmentId, 'dept_math');
    });
  });
}
