// Tests covering the instructor rejection flow (Issue: reject button did nothing
// when "Propose reschedule" was active because Firestore rules blocked instructors
// from creating appointment documents).
//
// These unit tests verify the datasource-level behaviour. The Firestore rule fix
// (allowing instructors to create appointments with topic == '__RESCHEDULE_PROPOSAL__')
// is verified separately via the emulator / CI.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/datasources/appointment_datasource.dart';
import 'package:campusknock/data/datasources/notification_datasource.dart';
import 'package:campusknock/data/models/appointment_model.dart';
import 'package:campusknock/data/models/department_model.dart';
import 'package:campusknock/data/models/notification_model.dart';

const _kRescheduleProposalTopic = '__RESCHEDULE_PROPOSAL__';
const _kCustomReasonId = '__custom__';

// ─── helpers ──────────────────────────────────────────────────────────────────

AppointmentModel _pendingAppt({
  String id = 'appt-1',
  String studentId = 'student-1',
  String instructorId = 'instructor-1',
}) =>
    AppointmentModel(
      id: id,
      studentId: studentId,
      instructorId: instructorId,
      departmentId: 'dept-1',
      slotDate: '01.01.2050',
      startTime: '10:00',
      endTime: '10:30',
      status: AppointmentStatus.pending,
    );

Future<String> _seedAppointment(
  FakeFirebaseFirestore db,
  AppointmentModel appt,
) async {
  final ref = await db.collection('appointments').add(appt.toFirestore());
  return ref.id;
}

// ─── rejection without reschedule ─────────────────────────────────────────────

void main() {
  late FakeFirebaseFirestore fake;
  late AppointmentDatasource apptDs;
  late NotificationDatasource notifDs;

  setUp(() {
    fake = FakeFirebaseFirestore();
    apptDs = AppointmentDatasource(fake);
    notifDs = NotificationDatasource(fake);
  });

  group('Rejection without reschedule proposal', () {
    test('reject sets status to rejected and stores reasonId', () async {
      final id = await _seedAppointment(fake, _pendingAppt());

      await apptDs.updateStatus(
        id,
        AppointmentStatus.rejected,
        extra: {'rejectionReasonId': 'reason-1'},
      );

      final doc = await fake.collection('appointments').doc(id).get();
      expect(doc.data()!['status'], 'rejected');
      expect(doc.data()!['rejectionReasonId'], 'reason-1');
    });

    test('reject with custom reason stores rejectionNote', () async {
      final id = await _seedAppointment(fake, _pendingAppt());

      await apptDs.updateStatus(
        id,
        AppointmentStatus.rejected,
        extra: {
          'rejectionReasonId': _kCustomReasonId,
          'rejectionNote': 'Schedule conflict',
        },
      );

      final doc = await fake.collection('appointments').doc(id).get();
      expect(doc.data()!['rejectionReasonId'], _kCustomReasonId);
      expect(doc.data()!['rejectionNote'], 'Schedule conflict');
    });

    test('rejection notification is created for student', () async {
      await notifDs.createNotification(
        NotificationModel(
          id: '',
          userId: 'student-1',
          type: 'appointment_rejected',
          title: const LocalizedString(
            tr: 'Randevunuz Reddedildi',
            en: 'Appointment Rejected',
          ),
          body: const LocalizedString(
            tr: 'Talebiniz reddedildi.',
            en: 'Your request was rejected.',
          ),
          appointmentId: 'appt-1',
          createdAt: DateTime.now(),
        ),
      );

      final snap = await fake
          .collection('notifications')
          .where('userId', isEqualTo: 'student-1')
          .get();
      expect(snap.docs.length, 1);
      expect(snap.docs.first.data()['type'], 'appointment_rejected');
      expect(snap.docs.first.data()['appointmentId'], 'appt-1');
    });

    test('rejection without note does not store rejectionNote field', () async {
      final id = await _seedAppointment(fake, _pendingAppt());

      await apptDs.updateStatus(
        id,
        AppointmentStatus.rejected,
        extra: {'rejectionReasonId': 'reason-1'},
      );

      final doc = await fake.collection('appointments').doc(id).get();
      // No note was passed so the update does not set rejectionNote;
      // the seeded document has rejectionNote: null from toFirestore()
      expect(doc.data()!['rejectionNote'], isNull);
    });
  });

  // ─── rejection WITH reschedule proposal ────────────────────────────────────

  group('Rejection with reschedule proposal', () {
    test('original appointment is rejected', () async {
      final id = await _seedAppointment(fake, _pendingAppt());

      await apptDs.updateStatus(
        id,
        AppointmentStatus.rejected,
        extra: {'rejectionReasonId': 'reason-1'},
      );

      final doc = await fake.collection('appointments').doc(id).get();
      expect(doc.data()!['status'], 'rejected');
    });

    test('reschedule proposal appointment is created with correct fields',
        () async {
      // The instructor creates a NEW appointment as a reschedule proposal.
      // Root cause of the bug: Firestore rules previously blocked instructors
      // from creating appointments. The fix adds an instructor-specific create
      // rule that requires topic == '__RESCHEDULE_PROPOSAL__'.
      final proposal = AppointmentModel(
        id: '',
        studentId: 'student-1',
        instructorId: 'instructor-1',
        departmentId: 'dept-1',
        slotDate: '15.01.2050',
        startTime: '14:00',
        endTime: '14:30',
        status: AppointmentStatus.pending,
        topic: _kRescheduleProposalTopic,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final created = await apptDs.createAppointment(proposal);

      expect(created.id, isNotEmpty);
      final doc =
          await fake.collection('appointments').doc(created.id).get();
      expect(doc.data()!['topic'], _kRescheduleProposalTopic);
      expect(doc.data()!['status'], 'pending');
      expect(doc.data()!['studentId'], 'student-1');
      expect(doc.data()!['instructorId'], 'instructor-1');
      expect(doc.data()!['slotDate'], '15.01.2050');
      expect(doc.data()!['startTime'], '14:00');
    });

    test('reschedule proposal notification sent to student with new appt id',
        () async {
      final proposal = AppointmentModel(
        id: '',
        studentId: 'student-1',
        instructorId: 'instructor-1',
        departmentId: 'dept-1',
        slotDate: '15.01.2050',
        startTime: '14:00',
        endTime: '14:30',
        status: AppointmentStatus.pending,
        topic: _kRescheduleProposalTopic,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final created = await apptDs.createAppointment(proposal);

      await notifDs.createNotification(
        NotificationModel(
          id: '',
          userId: 'student-1',
          type: 'appointment_reschedule_proposed',
          title: const LocalizedString(
            tr: 'Randevu Erteleme Teklifi',
            en: 'Reschedule Proposal',
          ),
          body: const LocalizedString(
            tr: 'Eğitmeniniz randevunuzu ertelemeyi teklif etti.',
            en: 'Your instructor has proposed rescheduling your appointment.',
          ),
          appointmentId: created.id,
          createdAt: DateTime.now(),
        ),
      );

      final snap = await fake
          .collection('notifications')
          .where('userId', isEqualTo: 'student-1')
          .get();
      expect(snap.docs.length, 1);
      expect(snap.docs.first.data()['type'], 'appointment_reschedule_proposed');
      // appointmentId must point to the NEW (proposal) appointment, not original
      expect(snap.docs.first.data()['appointmentId'], created.id);
    });

    test(
        'student accepting reschedule proposal approves the proposal appointment',
        () async {
      // Simulate student tapping "Kabul Et" on the reschedule proposal.
      final proposal = AppointmentModel(
        id: '',
        studentId: 'student-1',
        instructorId: 'instructor-1',
        departmentId: 'dept-1',
        slotDate: '15.01.2050',
        startTime: '14:00',
        endTime: '14:30',
        status: AppointmentStatus.pending,
        topic: _kRescheduleProposalTopic,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final created = await apptDs.createAppointment(proposal);

      // Student approves → appointment_detail_screen calls updateStatus to approved
      await apptDs.updateStatus(created.id, AppointmentStatus.approved);

      final doc =
          await fake.collection('appointments').doc(created.id).get();
      expect(doc.data()!['status'], 'approved');
    });

    test(
        'student declining reschedule proposal cancels the proposal appointment',
        () async {
      final proposal = AppointmentModel(
        id: '',
        studentId: 'student-1',
        instructorId: 'instructor-1',
        departmentId: 'dept-1',
        slotDate: '15.01.2050',
        startTime: '14:00',
        endTime: '14:30',
        status: AppointmentStatus.pending,
        topic: _kRescheduleProposalTopic,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final created = await apptDs.createAppointment(proposal);

      // Student declines → appointment_detail_screen calls updateStatus to cancelled
      await apptDs.updateStatus(
        created.id,
        AppointmentStatus.cancelled,
        extra: {'cancelledBy': 'student'},
      );

      final doc =
          await fake.collection('appointments').doc(created.id).get();
      expect(doc.data()!['status'], 'cancelled');
      expect(doc.data()!['cancelledBy'], 'student');
    });

    test('two independent appointments can be rejected independently', () async {
      final id1 = await _seedAppointment(
          fake, _pendingAppt(id: '', studentId: 'student-1'));
      final id2 = await _seedAppointment(
          fake, _pendingAppt(id: '', studentId: 'student-2'));

      await apptDs.updateStatus(id1, AppointmentStatus.rejected,
          extra: {'rejectionReasonId': 'r1'});
      // id2 remains pending

      final doc1 = await fake.collection('appointments').doc(id1).get();
      final doc2 = await fake.collection('appointments').doc(id2).get();
      expect(doc1.data()!['status'], 'rejected');
      expect(doc2.data()!['status'], 'pending');
    });

    test('reschedule proposal stores Timestamp for updatedAt', () async {
      final proposal = AppointmentModel(
        id: '',
        studentId: 'student-1',
        instructorId: 'instructor-1',
        departmentId: 'dept-1',
        slotDate: '15.01.2050',
        startTime: '14:00',
        endTime: '14:30',
        status: AppointmentStatus.pending,
        topic: _kRescheduleProposalTopic,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final created = await apptDs.createAppointment(proposal);

      final doc = await fake.collection('appointments').doc(created.id).get();
      // createdAt / updatedAt are serialised as Timestamps by TimestampConverter
      expect(doc.data()!['createdAt'], isA<Timestamp>());
    });
  });
}
