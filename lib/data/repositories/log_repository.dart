import '../datasources/log_datasource.dart';

class LogRepository {
  LogRepository(this._log);

  final LogDatasource _log;

  // ── Auth ──────────────────────────────────────────────────────────────────

  Future<void> logSignIn(String uid) =>
      _log.log(userId: uid, action: 'auth.sign_in');

  Future<void> logSignUp(String uid) => _log.log(
        userId: uid,
        action: 'auth.sign_up',
        metadata: {'role': 'student'},
      );

  Future<void> logSignOut(String uid) =>
      _log.log(userId: uid, action: 'auth.sign_out');

  // ── Appointments ─────────────────────────────────────────────────────────

  Future<void> logAppointmentCreate(
    String actorId,
    String appointmentId, {
    String? instructorId,
  }) =>
      _log.log(
        userId: actorId,
        action: 'appointment.create',
        targetId: appointmentId,
        targetType: 'appointment',
        metadata: instructorId != null ? {'instructorId': instructorId} : null,
      );

  Future<void> logAppointmentApprove(String actorId, String appointmentId) =>
      _log.log(
        userId: actorId,
        action: 'appointment.approve',
        targetId: appointmentId,
        targetType: 'appointment',
      );

  Future<void> logAppointmentReject(String actorId, String appointmentId) =>
      _log.log(
        userId: actorId,
        action: 'appointment.reject',
        targetId: appointmentId,
        targetType: 'appointment',
      );

  Future<void> logAppointmentCancel(
    String actorId,
    String appointmentId, {
    required String cancelledBy,
  }) =>
      _log.log(
        userId: actorId,
        action: 'appointment.cancel',
        targetId: appointmentId,
        targetType: 'appointment',
        metadata: {'cancelledBy': cancelledBy},
      );

  Future<void> logAppointmentDelete(String actorId, String appointmentId) =>
      _log.log(
        userId: actorId,
        action: 'appointment.delete',
        targetId: appointmentId,
        targetType: 'appointment',
      );

  // ── Admin: Instructors ────────────────────────────────────────────────────

  Future<void> logInstructorCreate(String adminId, String instructorId) =>
      _log.log(
        userId: adminId,
        action: 'admin.instructor.create',
        targetId: instructorId,
        targetType: 'user',
      );

  Future<void> logInstructorDelete(String adminId, String instructorId) =>
      _log.log(
        userId: adminId,
        action: 'admin.instructor.delete',
        targetId: instructorId,
        targetType: 'user',
      );

  Future<void> logInstructorToggleActive(
    String adminId,
    String instructorId, {
    required bool newValue,
  }) =>
      _log.log(
        userId: adminId,
        action: newValue
            ? 'admin.instructor.activate'
            : 'admin.instructor.deactivate',
        targetId: instructorId,
        targetType: 'user',
      );

  // ── Admin: Departments ───────────────────────────────────────────────────

  Future<void> logDepartmentCreate(String adminId, String departmentId) =>
      _log.log(
        userId: adminId,
        action: 'admin.department.create',
        targetId: departmentId,
        targetType: 'department',
      );

  Future<void> logDepartmentUpdate(String adminId, String departmentId) =>
      _log.log(
        userId: adminId,
        action: 'admin.department.update',
        targetId: departmentId,
        targetType: 'department',
      );

  Future<void> logDepartmentDelete(String adminId, String departmentId) =>
      _log.log(
        userId: adminId,
        action: 'admin.department.delete',
        targetId: departmentId,
        targetType: 'department',
      );

  Future<void> logDepartmentImport(String adminId, {required int count}) =>
      _log.log(
        userId: adminId,
        action: 'admin.department.import',
        metadata: {'count': count},
      );

  // ── Admin: Rejection Reasons ──────────────────────────────────────────────

  Future<void> logRejectionReasonCreate(String adminId, String reasonId) =>
      _log.log(
        userId: adminId,
        action: 'admin.rejection_reason.create',
        targetId: reasonId,
        targetType: 'rejectionReason',
      );

  Future<void> logRejectionReasonDelete(String adminId, String reasonId) =>
      _log.log(
        userId: adminId,
        action: 'admin.rejection_reason.delete',
        targetId: reasonId,
        targetType: 'rejectionReason',
      );

  Future<void> logRejectionReasonImport(String adminId, {required int count}) =>
      _log.log(
        userId: adminId,
        action: 'admin.rejection_reason.import',
        metadata: {'count': count},
      );

  // ── Admin: Students ───────────────────────────────────────────────────────

  Future<void> logStudentToggleActive(
    String adminId,
    String studentId, {
    required bool newValue,
  }) =>
      _log.log(
        userId: adminId,
        action:
            newValue ? 'admin.student.activate' : 'admin.student.deactivate',
        targetId: studentId,
        targetType: 'user',
      );
}
