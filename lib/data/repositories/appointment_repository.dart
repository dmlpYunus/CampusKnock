import 'package:cloud_firestore/cloud_firestore.dart';
import '../datasources/appointment_datasource.dart';
import '../models/appointment_model.dart';

class AppointmentRepository {
  AppointmentRepository(this._datasource);

  final AppointmentDatasource _datasource;

  Future<AppointmentModel> createAppointment(AppointmentModel appointment) =>
      _datasource.createAppointment(appointment);

  Future<AppointmentModel?> getAppointment(String id) =>
      _datasource.getAppointment(id);

  Stream<AppointmentModel?> watchAppointment(String id) =>
      _datasource.watchAppointment(id);

  Stream<List<AppointmentModel>> watchStudentAppointments(String studentId) =>
      _datasource.watchStudentAppointments(studentId);

  Stream<List<AppointmentModel>> watchInstructorAppointments(
    String instructorId,
  ) =>
      _datasource.watchInstructorAppointments(instructorId);

  /// Returns true if the student already has a pending or approved appointment
  /// at the same [slotDate] + [startTime] with a DIFFERENT instructor.
  Future<bool> hasStudentSlotConflict(
    String studentId,
    String slotDate,
    String startTime,
    String excludeInstructorId,
  ) async {
    final list = await _datasource.getStudentAppointments(studentId);
    return list.any((a) =>
        a.slotDate == slotDate &&
        a.startTime == startTime &&
        a.instructorId != excludeInstructorId &&
        (a.status == AppointmentStatus.pending ||
            a.status == AppointmentStatus.approved));
  }

  Future<int> getActiveCountForInstructor(
    String instructorId,
    String studentId,
  ) async {
    final list = await _datasource.getInstructorActiveAppointments(
      instructorId,
      studentId,
    );
    return list.length;
  }

  Future<int> getSlotRequestCount(
    String instructorId,
    String slotDate,
    String startTime,
  ) async {
    final list = await _datasource.getSlotAppointments(
      instructorId,
      slotDate,
      startTime,
    );
    return list.length;
  }

  /// Returns the set of startTimes that are already taken (approved) on [slotDate].
  /// Optionally ignores [excludeId] (the appointment currently being processed).
  Future<Set<String>> getTakenSlotsForDate(
    String instructorId,
    String slotDate, {
    String? excludeId,
  }) async {
    final list = await _datasource.getApprovedAppointmentsForDate(
      instructorId,
      slotDate,
    );
    return list
        .where((a) => a.id != excludeId)
        .map((a) => a.startTime)
        .toSet();
  }

  /// Returns true if the slot already has an approved appointment,
  /// optionally ignoring [excludeId] (the appointment being rescheduled).
  Future<bool> isSlotTaken(
    String instructorId,
    String slotDate,
    String startTime, {
    String? excludeId,
  }) async {
    final list = await _datasource.getSlotAppointments(
      instructorId,
      slotDate,
      startTime,
    );
    return list.any(
      (a) =>
          a.status == AppointmentStatus.approved &&
          a.id != excludeId,
    );
  }

  Future<void> approve(String id, {String? zoomLink, String? zoomMeetingId}) =>
      _datasource.updateStatus(
        id,
        AppointmentStatus.approved,
        extra: {
          'zoomLink': ?zoomLink,
          'zoomMeetingId': ?zoomMeetingId,
          'approvedAt': FieldValue.serverTimestamp(),
        },
      );

  Future<void> reject(
    String id, {
    required String reasonId,
    String? note,
  }) =>
      _datasource.updateStatus(
        id,
        AppointmentStatus.rejected,
        extra: {
          'rejectionReasonId': reasonId,
          'rejectionNote': ?note,
          'rejectedAt': FieldValue.serverTimestamp(),
        },
      );

  Future<void> cancel(
    String id, {
    required CancelledBy cancelledBy,
    String? reasonId,
    String? note,
  }) =>
      _datasource.updateStatus(
        id,
        AppointmentStatus.cancelled,
        extra: {
          'cancelledBy': cancelledBy.name,
          'cancellationReasonId': ?reasonId,
          'cancellationNote': ?note,
        },
      );

  Future<void> deleteAppointment(String id) =>
      _datasource.deleteAppointment(id);

  Future<List<AppointmentModel>> getAllAppointments({
    String? status,
    String? instructorId,
    String? studentId,
  }) =>
      _datasource.getAllAppointments(
        status: status,
        instructorId: instructorId,
        studentId: studentId,
      );
}
