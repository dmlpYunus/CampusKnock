import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/department_model.dart';
import '../../core/constants/app_constants.dart';

class DepartmentDatasource {
  DepartmentDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(AppConstants.departmentsCollection);

  Stream<List<DepartmentModel>> watchDepartments() => _col
      .snapshots()
      .map((snap) {
        final list = snap.docs.map(DepartmentModel.fromFirestore).toList()
          ..sort((a, b) => a.name.tr.compareTo(b.name.tr));
        return list;
      });

  Future<List<DepartmentModel>> getDepartments() async {
    final snap = await _col.get();
    final list = snap.docs.map(DepartmentModel.fromFirestore).toList()
      ..sort((a, b) => a.name.tr.compareTo(b.name.tr));
    return list;
  }

  Future<DepartmentModel?> getDepartment(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return DepartmentModel.fromFirestore(doc);
  }

  Future<void> createDepartment(DepartmentModel department) =>
      _col.add(department.toFirestore());

  /// Creates a department with an explicit document ID (used by CSV import and seed).
  /// Uses set() so re-importing the same ID updates the existing document.
  Future<void> createDepartmentWithId(DepartmentModel department) =>
      _col.doc(department.id).set(department.toFirestore());

  Future<void> updateDepartment(String id, LocalizedString name) =>
      _col.doc(id).update({'name': name.toJson()});

  Future<void> deleteDepartment(String id) => _col.doc(id).delete();
}
