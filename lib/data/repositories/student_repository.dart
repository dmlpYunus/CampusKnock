import '../datasources/student_datasource.dart';
import '../models/student_model.dart';

class StudentRepository {
  StudentRepository(this._datasource);

  final StudentDatasource _datasource;

  Future<StudentModel?> getStudent(String uid) =>
      _datasource.getStudent(uid);

  Future<void> createStudent(StudentModel student) =>
      _datasource.createStudent(student);

  Future<void> updateStudent(String uid, Map<String, dynamic> data) =>
      _datasource.updateStudent(uid, data);

  Future<StudentModel?> getStudentByNumber(String studentNumber) =>
      _datasource.getStudentByNumber(studentNumber);

  Future<bool> isStudentNumberTaken(
    String studentNumber, {
    String? excludeUid,
  }) async {
    final student = await _datasource.getStudentByNumber(studentNumber);
    if (student == null) return false;
    return student.uid != excludeUid;
  }

  Future<List<StudentModel>> getAllStudents() =>
      _datasource.getAllStudents();
}
