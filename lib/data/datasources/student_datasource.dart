import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';
import '../../core/constants/app_constants.dart';

class StudentDatasource {
  StudentDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(AppConstants.studentsCollection);

  Future<StudentModel?> getStudent(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    return StudentModel.fromFirestore(doc);
  }

  Future<void> createStudent(StudentModel student) =>
      _col.doc(student.uid).set(student.toFirestore());

  Future<void> updateStudent(String uid, Map<String, dynamic> data) =>
      _col.doc(uid).update(data);

  Future<StudentModel?> getStudentByNumber(String studentNumber) async {
    try {
      final snap = await _col
          .where('studentNumber', isEqualTo: studentNumber)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return null;
      return StudentModel.fromFirestore(snap.docs.first);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }

  Future<List<StudentModel>> getAllStudents() async {
    final snap = await _col.get();
    return snap.docs.map(StudentModel.fromFirestore).toList();
  }
}
