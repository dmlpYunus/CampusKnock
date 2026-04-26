import 'package:flutter_test/flutter_test.dart';
import 'package:campusknock/data/models/department_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  group('DepartmentModel.toFirestore', () {
    test('does not include "id" key in the result map', () {
      final now = DateTime.now();
      final model = DepartmentModel(
        id: 'dept-123',
        name: const LocalizedString(tr: 'Matematik', en: 'Math'),
        createdBy: 'admin-1',
        createdAt: now,
      );
      final map = model.toFirestore();
      
      expect(map.containsKey('id'), isFalse);
      expect(map['createdBy'], 'admin-1');
      final nameMap = map['name'] as Map<String, dynamic>;
      expect(nameMap['tr'], 'Matematik');
      expect(nameMap['en'], 'Math');
      expect(map['createdAt'], isA<Timestamp>());
    });
  });
}
