import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/datasources/log_datasource.dart';
import 'package:campusknock/data/repositories/log_repository.dart';

class _RecordingLogDatasource implements LogDatasource {
  final List<Map<String, dynamic>> calls = [];

  @override
  Future<void> log({
    required String userId,
    required String action,
    String? targetId,
    String? targetType,
    Map<String, dynamic>? metadata,
  }) async {
    calls.add({
      'userId': userId,
      'action': action,
      'targetId': ?targetId,
      'targetType': ?targetType,
      'metadata': ?metadata,
    });
  }
}

void main() {
  late _RecordingLogDatasource fake;
  late LogRepository repository;

  setUp(() {
    fake = _RecordingLogDatasource();
    repository = LogRepository(fake);
  });

  group('Auth helpers', () {
    test('logSignIn → action=auth.sign_in', () async {
      await repository.logSignIn('u1');
      expect(fake.calls, [
        {'userId': 'u1', 'action': 'auth.sign_in'},
      ]);
    });

    test('logSignUp → action=auth.sign_up with role metadata', () async {
      await repository.logSignUp('u1');
      expect(fake.calls.single['action'], 'auth.sign_up');
      expect(fake.calls.single['metadata'], {'role': 'student'});
    });

    test('logSignOut → action=auth.sign_out', () async {
      await repository.logSignOut('u1');
      expect(fake.calls.single['action'], 'auth.sign_out');
    });
  });

  group('Appointment helpers', () {
    test('logAppointmentCreate carries instructorId metadata when provided',
        () async {
      await repository.logAppointmentCreate(
        'student-1',
        'appt-1',
        instructorId: 'instr-1',
      );
      expect(fake.calls.single, {
        'userId': 'student-1',
        'action': 'appointment.create',
        'targetId': 'appt-1',
        'targetType': 'appointment',
        'metadata': {'instructorId': 'instr-1'},
      });
    });

    test('logAppointmentCreate omits metadata when instructorId is null',
        () async {
      await repository.logAppointmentCreate('s', 'a');
      expect(fake.calls.single.containsKey('metadata'), isFalse);
    });

    test('logAppointmentApprove', () async {
      await repository.logAppointmentApprove('instr', 'a');
      expect(fake.calls.single['action'], 'appointment.approve');
      expect(fake.calls.single['targetId'], 'a');
      expect(fake.calls.single['targetType'], 'appointment');
    });

    test('logAppointmentReject', () async {
      await repository.logAppointmentReject('instr', 'a');
      expect(fake.calls.single['action'], 'appointment.reject');
    });

    test('logAppointmentCancel records cancelledBy metadata', () async {
      await repository.logAppointmentCancel('s', 'a', cancelledBy: 'student');
      expect(fake.calls.single['metadata'], {'cancelledBy': 'student'});
    });

    test('logAppointmentDelete', () async {
      await repository.logAppointmentDelete('admin', 'a');
      expect(fake.calls.single['action'], 'appointment.delete');
    });
  });

  group('Admin instructor helpers', () {
    test('logInstructorCreate', () async {
      await repository.logInstructorCreate('admin', 'instr');
      expect(fake.calls.single, {
        'userId': 'admin',
        'action': 'admin.instructor.create',
        'targetId': 'instr',
        'targetType': 'user',
      });
    });

    test('logInstructorDelete', () async {
      await repository.logInstructorDelete('admin', 'instr');
      expect(fake.calls.single['action'], 'admin.instructor.delete');
    });

    test('logInstructorToggleActive picks activate when newValue is true',
        () async {
      await repository.logInstructorToggleActive(
        'admin',
        'instr',
        newValue: true,
      );
      expect(fake.calls.single['action'], 'admin.instructor.activate');
    });

    test('logInstructorToggleActive picks deactivate when newValue is false',
        () async {
      await repository.logInstructorToggleActive(
        'admin',
        'instr',
        newValue: false,
      );
      expect(fake.calls.single['action'], 'admin.instructor.deactivate');
    });
  });

  group('Admin department helpers', () {
    test('logDepartmentCreate, update, delete map to correct actions', () async {
      await repository.logDepartmentCreate('admin', 'd1');
      await repository.logDepartmentUpdate('admin', 'd1');
      await repository.logDepartmentDelete('admin', 'd1');

      final actions = fake.calls.map((c) => c['action']).toList();
      expect(actions, [
        'admin.department.create',
        'admin.department.update',
        'admin.department.delete',
      ]);
      for (final c in fake.calls) {
        expect(c['targetId'], 'd1');
        expect(c['targetType'], 'department');
      }
    });

    test('logDepartmentImport stores count in metadata', () async {
      await repository.logDepartmentImport('admin', count: 17);
      expect(fake.calls.single['action'], 'admin.department.import');
      expect(fake.calls.single['metadata'], {'count': 17});
    });
  });

  group('Admin rejection-reason helpers', () {
    test('create / delete', () async {
      await repository.logRejectionReasonCreate('admin', 'r1');
      await repository.logRejectionReasonDelete('admin', 'r1');
      expect(
        fake.calls.map((c) => c['action']).toList(),
        ['admin.rejection_reason.create', 'admin.rejection_reason.delete'],
      );
      expect(fake.calls.first['targetType'], 'rejectionReason');
    });

    test('import stores count', () async {
      await repository.logRejectionReasonImport('admin', count: 4);
      expect(fake.calls.single['metadata'], {'count': 4});
    });
  });

  group('Admin student helpers', () {
    test('logStudentToggleActive: true → activate', () async {
      await repository.logStudentToggleActive(
        'admin',
        's',
        newValue: true,
      );
      expect(fake.calls.single['action'], 'admin.student.activate');
    });

    test('logStudentToggleActive: false → deactivate', () async {
      await repository.logStudentToggleActive(
        'admin',
        's',
        newValue: false,
      );
      expect(fake.calls.single['action'], 'admin.student.deactivate');
    });
  });
}
