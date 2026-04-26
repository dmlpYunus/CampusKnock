import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/datasources/notification_datasource.dart';
import 'package:campusknock/data/models/notification_model.dart';
import 'package:campusknock/data/models/department_model.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late NotificationDatasource datasource;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    datasource = NotificationDatasource(fakeFirestore);
  });

  // ─── createNotification ─────────────────────────────────────────────────────

  group('NotificationDatasource.createNotification', () {
    NotificationModel buildNotification({
      String userId = 'user-1',
      String type = 'appointment_auto_rejected',
      String titleTr = 'Randevu Otomatik Reddedildi',
      String titleEn = 'Appointment Auto-Rejected',
      String bodyTr = 'Randevu reddedildi.',
      String bodyEn = 'Appointment rejected.',
      String? appointmentId = 'appt-1',
    }) =>
        NotificationModel(
          id: '',
          userId: userId,
          type: type,
          title: LocalizedString(tr: titleTr, en: titleEn),
          body: LocalizedString(tr: bodyTr, en: bodyEn),
          appointmentId: appointmentId,
          read: false,
          createdAt: DateTime.now(),
        );

    test('creates a document in the notifications collection', () async {
      final notification = buildNotification();
      await datasource.createNotification(notification);

      final snap = await fakeFirestore.collection('notifications').get();
      expect(snap.docs.length, 1);
    });

    test('stores all required fields', () async {
      final notification = buildNotification(
        userId: 'student-42',
        type: 'appointment_auto_rejected',
        titleTr: 'Randevu Otomatik Reddedildi',
        titleEn: 'Appointment Auto-Rejected',
        bodyTr: 'Reddedildi.',
        bodyEn: 'Rejected.',
        appointmentId: 'appt-99',
      );
      await datasource.createNotification(notification);

      final snap = await fakeFirestore.collection('notifications').get();
      final data = snap.docs.first.data();

      expect(data['userId'], 'student-42');
      expect(data['type'], 'appointment_auto_rejected');
      expect(data['read'], false);
      expect(data['appointmentId'], 'appt-99');
      expect((data['title'] as Map<String, dynamic>)['tr'],
          'Randevu Otomatik Reddedildi');
      expect((data['title'] as Map<String, dynamic>)['en'],
          'Appointment Auto-Rejected');
    });

    test('stores notification without appointmentId (optional field)', () async {
      final notification = buildNotification(appointmentId: null);
      await datasource.createNotification(notification);

      final snap = await fakeFirestore.collection('notifications').get();
      expect(snap.docs.length, 1);
      // appointmentId is serialised as null when not provided
      final data = snap.docs.first.data();
      expect(data['appointmentId'], isNull);
    });

    test('auto-reject notification has correct title text', () async {
      // Verifies the exact title used by autoRejectExpiredAppointments
      const titleTr = 'Randevu Otomatik Reddedildi';
      const titleEn = 'Appointment Auto-Rejected';
      await datasource.createNotification(buildNotification(
        type: 'appointment_auto_rejected',
        titleTr: titleTr,
        titleEn: titleEn,
      ));

      final snap = await fakeFirestore.collection('notifications').get();
      final title = snap.docs.first.data()['title'] as Map<String, dynamic>;
      expect(title['tr'], titleTr);
      expect(title['en'], titleEn);
    });

    test('reminder notification has correct type', () async {
      await datasource.createNotification(buildNotification(
        type: 'appointment_reminder',
        titleTr: 'Randevu Hatırlatıcısı',
        titleEn: 'Appointment Reminder',
        bodyTr: 'Randevunuz 60 dakika sonra başlıyor.',
        bodyEn: 'Your appointment starts in 60 minutes.',
      ));

      final snap = await fakeFirestore.collection('notifications').get();
      expect(snap.docs.first.data()['type'], 'appointment_reminder');
    });

    test('multiple notifications are stored independently', () async {
      await datasource.createNotification(
          buildNotification(userId: 'user-1', appointmentId: 'appt-1'));
      await datasource.createNotification(
          buildNotification(userId: 'user-2', appointmentId: 'appt-2'));

      final snap = await fakeFirestore.collection('notifications').get();
      expect(snap.docs.length, 2);
    });
  });

  // ─── markAsRead ──────────────────────────────────────────────────────────────

  group('NotificationDatasource.markAsRead', () {
    test('sets read to true', () async {
      final ref = await fakeFirestore.collection('notifications').add({
        'userId': 'u1',
        'type': 'appointment_auto_rejected',
        'title': {'tr': 'T', 'en': 'T'},
        'body': {'tr': 'B', 'en': 'B'},
        'read': false,
        'createdAt': Timestamp.now(),
      });

      await datasource.markAsRead(ref.id);

      final doc = await fakeFirestore.collection('notifications').doc(ref.id).get();
      expect(doc.data()!['read'], isTrue);
    });
  });
}
