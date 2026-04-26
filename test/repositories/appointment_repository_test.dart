import 'package:flutter_test/flutter_test.dart';
import 'package:campusknock/data/datasources/appointment_datasource.dart';
import 'package:campusknock/data/models/appointment_model.dart';
import 'package:campusknock/data/repositories/appointment_repository.dart';

// ─── Manual fake datasource ───────────────────────────────────────────────────
//
// Implements AppointmentDatasource as an interface so no FirebaseFirestore
// instance is needed. All unused methods return safe no-op values.
// Spy fields (capturedId, capturedStatus, capturedExtra) let tests assert
// what arguments were forwarded to updateStatus().

class _FakeDatasource implements AppointmentDatasource {
  _FakeDatasource({
    List<AppointmentModel>? activeList,
    List<AppointmentModel>? slotList,
  })  : _activeList = activeList ?? [],
        _slotList = slotList ?? [];

  final List<AppointmentModel> _activeList;
  final List<AppointmentModel> _slotList;

  // Spy fields – captured after the first updateStatus call.
  String? capturedId;
  AppointmentStatus? capturedStatus;
  Map<String, dynamic>? capturedExtra;

  @override
  Future<List<AppointmentModel>> getInstructorActiveAppointments(
    String instructorId,
    String studentId,
  ) async =>
      _activeList;

  @override
  Future<List<AppointmentModel>> getSlotAppointments(
    String instructorId,
    String slotDate,
    String startTime,
  ) async =>
      _slotList;

  @override
  Future<void> updateStatus(
    String id,
    AppointmentStatus status, {
    Map<String, dynamic>? extra,
  }) async {
    capturedId = id;
    capturedStatus = status;
    capturedExtra = extra;
  }

  // ── No-op stubs for the rest of the public API ───────────────────────────────

  @override
  Future<AppointmentModel> createAppointment(AppointmentModel appointment) async =>
      appointment;

  @override
  Future<void> deleteAppointment(String id) async {}

  @override
  Future<AppointmentModel?> getAppointment(String id) async => null;

  @override
  Future<void> updateAppointment(String id, Map<String, dynamic> data) async {}

  @override
  Stream<AppointmentModel?> watchAppointment(String id) => Stream.value(null);

  @override
  Stream<List<AppointmentModel>> watchInstructorAppointments(
          String instructorId) =>
      Stream.value([]);

  @override
  Stream<List<AppointmentModel>> watchStudentAppointments(String studentId) =>
      Stream.value([]);

  @override
  Future<List<AppointmentModel>> getStudentAppointments(
    String studentId,
  ) async =>
      [];

  @override
  Future<List<AppointmentModel>> getAllAppointments({
    String? status,
    String? instructorId,
    String? studentId,
  }) async =>
      [];

  @override
  Future<List<AppointmentModel>> getApprovedAppointmentsForDate(
    String instructorId,
    String slotDate,
  ) async =>
      _slotList.where((a) => a.status == AppointmentStatus.approved).toList();
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

AppointmentModel _appt({
  AppointmentStatus status = AppointmentStatus.pending,
  bool future = true,
}) =>
    AppointmentModel(
      id: 'appt-1',
      studentId: 's1',
      instructorId: 'i1',
      departmentId: 'd1',
      slotDate: future ? '01.01.2050' : '01.01.2020',
      startTime: '09:00',
      endTime: '09:30',
      status: status,
    );

// ─── Tests ───────────────────────────────────────────────────────────────────

void main() {
  // ─── getActiveCountForInstructor ─────────────────────────────────────────────
  group('AppointmentRepository.getActiveCountForInstructor', () {
    test('returns 0 when datasource returns an empty list', () async {
      final repo = AppointmentRepository(_FakeDatasource());
      expect(await repo.getActiveCountForInstructor('i1', 's1'), 0);
    });

    test('returns the length of the list returned by datasource', () async {
      final fake = _FakeDatasource(activeList: [
        _appt(status: AppointmentStatus.pending, future: true),
        _appt(status: AppointmentStatus.approved, future: true),
      ]);
      expect(await AppointmentRepository(fake).getActiveCountForInstructor('i1', 's1'), 2);
    });

    test('counts past-marked appointments as returned (filtering is in datasource)', () async {
      // The repository simply returns list.length; past filtering is the
      // datasource's responsibility (already tested via AppointmentDatasource).
      final fake = _FakeDatasource(activeList: [
        _appt(status: AppointmentStatus.pending, future: false),
      ]);
      expect(
          await AppointmentRepository(fake).getActiveCountForInstructor('i1', 's1'), 1);
    });
  });

  // ─── getSlotRequestCount ─────────────────────────────────────────────────────
  group('AppointmentRepository.getSlotRequestCount', () {
    test('returns 0 when no appointments exist for the slot', () async {
      final repo = AppointmentRepository(_FakeDatasource());
      expect(
          await repo.getSlotRequestCount('i1', '01.01.2050', '09:00'), 0);
    });

    test('returns correct count for existing slot appointments', () async {
      final fake = _FakeDatasource(slotList: [
        _appt(),
        _appt(),
      ]);
      expect(
          await AppointmentRepository(fake)
              .getSlotRequestCount('i1', '01.01.2050', '09:00'),
          2);
    });
  });

  // ─── approve ─────────────────────────────────────────────────────────────────
  group('AppointmentRepository.approve', () {
    test('calls datasource.updateStatus with AppointmentStatus.approved', () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake).approve('appt-123');
      expect(fake.capturedId, 'appt-123');
      expect(fake.capturedStatus, AppointmentStatus.approved);
    });

    test('includes zoomLink and zoomMeetingId in extra when both provided',
        () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake).approve(
        'appt-1',
        zoomLink: 'https://zoom.us/j/123456',
        zoomMeetingId: 'mtg-abc',
      );
      expect(fake.capturedExtra?['zoomLink'], 'https://zoom.us/j/123456');
      expect(fake.capturedExtra?['zoomMeetingId'], 'mtg-abc');
    });

    test('does NOT include zoomLink key in extra when not provided', () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake).approve('appt-1');
      expect(fake.capturedExtra?.containsKey('zoomLink'), isFalse);
    });

    test('does NOT include zoomMeetingId key in extra when not provided',
        () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake).approve('appt-1');
      expect(fake.capturedExtra?.containsKey('zoomMeetingId'), isFalse);
    });
  });

  // ─── reject ──────────────────────────────────────────────────────────────────
  group('AppointmentRepository.reject', () {
    test('calls datasource.updateStatus with AppointmentStatus.rejected',
        () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake).reject('appt-1', reasonId: 'reason-1');
      expect(fake.capturedStatus, AppointmentStatus.rejected);
    });

    test('includes rejectionReasonId in extra', () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake).reject('appt-1', reasonId: 'reason-42');
      expect(fake.capturedExtra?['rejectionReasonId'], 'reason-42');
    });

    test('includes rejectionNote in extra when provided', () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake)
          .reject('appt-1', reasonId: 'r1', note: 'Custom note');
      expect(fake.capturedExtra?['rejectionNote'], 'Custom note');
    });

    test('does NOT include rejectionNote key in extra when note is null',
        () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake).reject('appt-1', reasonId: 'r1');
      expect(fake.capturedExtra?.containsKey('rejectionNote'), isFalse);
    });
  });

  // ─── cancel ──────────────────────────────────────────────────────────────────
  group('AppointmentRepository.cancel', () {
    test('calls datasource.updateStatus with AppointmentStatus.cancelled',
        () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake)
          .cancel('appt-1', cancelledBy: CancelledBy.student);
      expect(fake.capturedStatus, AppointmentStatus.cancelled);
    });

    test('serializes CancelledBy.student as "student"', () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake)
          .cancel('appt-1', cancelledBy: CancelledBy.student);
      expect(fake.capturedExtra?['cancelledBy'], 'student');
    });

    test('serializes CancelledBy.instructor as "instructor"', () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake)
          .cancel('appt-1', cancelledBy: CancelledBy.instructor);
      expect(fake.capturedExtra?['cancelledBy'], 'instructor');
    });

    test('serializes CancelledBy.admin as "admin"', () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake)
          .cancel('appt-1', cancelledBy: CancelledBy.admin);
      expect(fake.capturedExtra?['cancelledBy'], 'admin');
    });

    test('includes cancellationNote in extra when provided', () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake).cancel(
        'appt-1',
        cancelledBy: CancelledBy.instructor,
        note: 'Urgent conflict',
      );
      expect(fake.capturedExtra?['cancellationNote'], 'Urgent conflict');
    });

    test('does NOT include cancellationNote key when note is null', () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake)
          .cancel('appt-1', cancelledBy: CancelledBy.student);
      expect(fake.capturedExtra?.containsKey('cancellationNote'), isFalse);
    });

    test('includes cancellationReasonId in extra when provided', () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake).cancel(
        'appt-1',
        cancelledBy: CancelledBy.instructor,
        reasonId: 'cancel-reason-1',
      );
      expect(fake.capturedExtra?['cancellationReasonId'], 'cancel-reason-1');
    });

    test('does NOT include cancellationReasonId key when reasonId is null',
        () async {
      final fake = _FakeDatasource();
      await AppointmentRepository(fake)
          .cancel('appt-1', cancelledBy: CancelledBy.student);
      expect(
          fake.capturedExtra?.containsKey('cancellationReasonId'), isFalse);
    });
  });
}
