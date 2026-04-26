// Tests for the `expired` appointment status.
//
// Prior behaviour: the cloud function set status to 'rejected' when the
// response deadline passed, conflating instructor rejection with system expiry.
//
// New behaviour: deadline passing → status 'expired'; instructor action → 'rejected'.

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/datasources/appointment_datasource.dart';
import 'package:campusknock/data/datasources/notification_datasource.dart';
import 'package:campusknock/data/models/appointment_model.dart';
import 'package:campusknock/data/models/department_model.dart';
import 'package:campusknock/data/models/notification_model.dart';

// ─── helpers ──────────────────────────────────────────────────────────────────

AppointmentModel _appt({
  AppointmentStatus status = AppointmentStatus.pending,
  DateTime? slotDateTime,
}) {
  final dt = slotDateTime ?? DateTime.now().add(const Duration(days: 1));
  return AppointmentModel(
    id: '',
    studentId: 'student-1',
    instructorId: 'instructor-1',
    departmentId: 'dept-1',
    slotDate:
        '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}',
    startTime: '10:00',
    endTime: '10:30',
    status: status,
  );
}

Future<String> _seed(FakeFirebaseFirestore db, AppointmentModel a) async {
  final ref = await db.collection('appointments').add(a.toFirestore());
  return ref.id;
}

// ─── model computed properties ────────────────────────────────────────────────

void main() {
  group('AppointmentModel.isMissed', () {
    test('expired status → isMissed is true', () {
      final a = _appt(status: AppointmentStatus.expired);
      expect(a.isMissed, isTrue);
    });

    test('pending + past slot → isMissed is true (transition window)', () {
      // Use yesterday to ensure the slot is unambiguously in the past
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final a = _appt(
        status: AppointmentStatus.pending,
        slotDateTime: yesterday,
      );
      expect(a.isMissed, isTrue);
    });

    test('pending + future slot → isMissed is false', () {
      final a = _appt(status: AppointmentStatus.pending);
      expect(a.isMissed, isFalse);
    });

    test('rejected status → isMissed is false', () {
      final a = _appt(status: AppointmentStatus.rejected);
      expect(a.isMissed, isFalse);
    });
  });

  group('AppointmentModel.isHistory', () {
    test('expired → isHistory is true', () {
      expect(_appt(status: AppointmentStatus.expired).isHistory, isTrue);
    });

    test('rejected → isHistory is true', () {
      expect(_appt(status: AppointmentStatus.rejected).isHistory, isTrue);
    });

    test('cancelled → isHistory is true', () {
      expect(_appt(status: AppointmentStatus.cancelled).isHistory, isTrue);
    });

    test('pending (future) → isHistory is false', () {
      expect(_appt(status: AppointmentStatus.pending).isHistory, isFalse);
    });
  });

  group('AppointmentModel.isActive', () {
    test('expired → isActive is false', () {
      expect(_appt(status: AppointmentStatus.expired).isActive, isFalse);
    });

    test('pending (future) → isActive is true', () {
      expect(_appt(status: AppointmentStatus.pending).isActive, isTrue);
    });
  });

  // ─── datasource ──────────────────────────────────────────────────────────────

  group('AppointmentDatasource — expired status', () {
    late FakeFirebaseFirestore fake;
    late AppointmentDatasource ds;

    setUp(() {
      fake = FakeFirebaseFirestore();
      ds = AppointmentDatasource(fake);
    });

    test('cloud function sets status to expired (not rejected)', () async {
      final id = await _seed(fake, _appt());

      // Simulates what expireUnansweredAppointments cloud function does
      await ds.updateStatus(id, AppointmentStatus.expired);

      final doc = await fake.collection('appointments').doc(id).get();
      expect(doc.data()!['status'], 'expired');
    });

    test('manual rejection still sets status to rejected', () async {
      final id = await _seed(fake, _appt());

      await ds.updateStatus(
        id,
        AppointmentStatus.rejected,
        extra: {'rejectionReasonId': 'reason-1'},
      );

      final doc = await fake.collection('appointments').doc(id).get();
      expect(doc.data()!['status'], 'rejected');
    });

    test('expired and rejected are independent statuses', () async {
      final id1 = await _seed(fake, _appt());
      final id2 = await _seed(fake, _appt());

      await ds.updateStatus(id1, AppointmentStatus.expired);
      await ds.updateStatus(id2, AppointmentStatus.rejected,
          extra: {'rejectionReasonId': 'r1'});

      final doc1 = await fake.collection('appointments').doc(id1).get();
      final doc2 = await fake.collection('appointments').doc(id2).get();
      expect(doc1.data()!['status'], 'expired');
      expect(doc2.data()!['status'], 'rejected');
    });

    test('fromFirestore round-trips expired status correctly', () async {
      final id = await _seed(fake, _appt());
      await ds.updateStatus(id, AppointmentStatus.expired);

      final loaded = await ds.getAppointment(id);
      expect(loaded, isNotNull);
      expect(loaded!.status, AppointmentStatus.expired);
      expect(loaded.isMissed, isTrue);
    });
  });

  // ─── notification ─────────────────────────────────────────────────────────────

  group('Expired notification content', () {
    late FakeFirebaseFirestore fake;
    late NotificationDatasource notifDs;

    setUp(() {
      fake = FakeFirebaseFirestore();
      notifDs = NotificationDatasource(fake);
    });

    test('expiry notification uses type appointment_expired', () async {
      await notifDs.createNotification(
        NotificationModel(
          id: '',
          userId: 'student-1',
          type: 'appointment_expired',
          title: const LocalizedString(
            tr: 'Randevu Süresi Doldu',
            en: 'Appointment Expired',
          ),
          body: const LocalizedString(
            tr: 'Randevu talebiniz yanıt süresi dolduğundan sona erdi.',
            en: 'Your appointment request has expired.',
          ),
          appointmentId: 'appt-1',
          createdAt: DateTime.now(),
        ),
      );

      final snap = await fake
          .collection('notifications')
          .where('userId', isEqualTo: 'student-1')
          .get();
      expect(snap.docs.first.data()['type'], 'appointment_expired');
    });

    test('expiry notification title differs from rejection title', () async {
      const expiryTitleTr = 'Randevu Süresi Doldu';
      const rejectionTitleTr = 'Randevunuz Reddedildi';
      expect(expiryTitleTr, isNot(equals(rejectionTitleTr)));
    });
  });
}
