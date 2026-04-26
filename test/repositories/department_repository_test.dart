import 'package:flutter_test/flutter_test.dart';
import 'package:campusknock/data/repositories/department_repository.dart';
import 'package:campusknock/data/datasources/department_datasource.dart';
import 'package:campusknock/data/models/department_model.dart';

class _FakeDepartmentDatasource implements DepartmentDatasource {
  String? updatedDeptId;
  LocalizedString? updatedName;

  @override
  Future<void> updateDepartment(String id, LocalizedString name) async {
    updatedDeptId = id;
    updatedName = name;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #createDepartment) return Future<void>.value();
    if (invocation.memberName == #deleteDepartment) return Future<void>.value();
    if (invocation.memberName == #getDepartment) return Future<DepartmentModel?>.value(null);
    if (invocation.memberName == #getDepartments) return Future<List<DepartmentModel>>.value([]);
    if (invocation.memberName == #watchDepartments) return Stream<List<DepartmentModel>>.value([]);
    return super.noSuchMethod(invocation);
  }
}

void main() {
  group('DepartmentRepository', () {
    test('updateDepartment propagates correctly', () async {
      final fakeDs = _FakeDepartmentDatasource();
      final repo = DepartmentRepository(fakeDs);
      
      const newName = LocalizedString(tr: 'Fizik', en: 'Physics');
      await repo.updateDepartment('dept-1', newName);

      expect(fakeDs.updatedDeptId, 'dept-1');
      expect(fakeDs.updatedName?.tr, 'Fizik');
      expect(fakeDs.updatedName?.en, 'Physics');
    });
  });
}
