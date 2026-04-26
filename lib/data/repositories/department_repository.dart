import '../datasources/department_datasource.dart';
import '../models/department_model.dart';

class DepartmentRepository {
  DepartmentRepository(this._datasource);

  final DepartmentDatasource _datasource;

  Stream<List<DepartmentModel>> watchDepartments() =>
      _datasource.watchDepartments();

  Future<List<DepartmentModel>> getDepartments() =>
      _datasource.getDepartments();

  Future<DepartmentModel?> getDepartment(String id) =>
      _datasource.getDepartment(id);

  Future<void> createDepartment(DepartmentModel department) =>
      _datasource.createDepartment(department);

  Future<void> createDepartmentWithId(DepartmentModel department) =>
      _datasource.createDepartmentWithId(department);

  Future<void> updateDepartment(String id, LocalizedString name) =>
      _datasource.updateDepartment(id, name);

  Future<void> deleteDepartment(String id) =>
      _datasource.deleteDepartment(id);
}
