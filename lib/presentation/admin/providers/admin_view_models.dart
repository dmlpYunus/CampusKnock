import '../../../data/models/appointment_model.dart';
import '../../../data/models/instructor_model.dart';
import '../../../data/models/student_model.dart';
import '../../../data/models/user_model.dart';

class AdminAppointmentView {
  const AdminAppointmentView({
    required this.appointment,
    required this.studentName,
    required this.instructorName,
    this.departmentNameTr,
    this.departmentNameEn,
  });

  final AppointmentModel appointment;
  final String studentName;
  final String instructorName;
  final String? departmentNameTr;
  final String? departmentNameEn;

  String departmentName(String languageCode) =>
      (languageCode == 'en' ? departmentNameEn : departmentNameTr) ?? '';
}

class AdminStudentView {
  const AdminStudentView({
    required this.student,
    required this.user,
    this.departmentNameTr,
    this.departmentNameEn,
  });

  final StudentModel student;
  final UserModel user;
  final String? departmentNameTr;
  final String? departmentNameEn;

  String departmentName(String languageCode) =>
      (languageCode == 'en' ? departmentNameEn : departmentNameTr) ?? '';
}

class AdminInstructorView {
  const AdminInstructorView({
    required this.instructor,
    required this.user,
    this.departmentNameTr,
    this.departmentNameEn,
  });

  final InstructorModel instructor;
  final UserModel user;
  final String? departmentNameTr;
  final String? departmentNameEn;

  String departmentName(String languageCode) =>
      (languageCode == 'en' ? departmentNameEn : departmentNameTr) ?? '';
}
