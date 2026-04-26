import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/core/constants/app_constants.dart';
import 'package:campusknock/data/datasources/settings_datasource.dart';
import 'package:campusknock/data/models/rejection_reason_model.dart';
import 'package:campusknock/data/models/department_model.dart';

// Helper to build a RejectionReasonModel for tests.
RejectionReasonModel _reason({
  String id = 'r1',
  String tr = 'Randevu alınamadı',
  String en = 'Appointment unavailable',
  RejectionReasonType type = RejectionReasonType.rejection,
  String createdBy = 'admin-uid',
}) =>
    RejectionReasonModel(
      id: id,
      label: LocalizedString(tr: tr, en: en),
      type: type,
      createdBy: createdBy,
    );

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late SettingsDatasource datasource;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    datasource = SettingsDatasource(fakeFirestore);
  });

  // ── getGlobalSettings ─────────────────────────────────────────────────────

  group('SettingsDatasource.getGlobalSettings', () {
    test('returns default GlobalSettings when document does not exist',
        () async {
      final result = await datasource.getGlobalSettings();

      expect(result.maxActiveAppointmentsPerInstructor,
          AppConstants.defaultMaxActiveAppointments);
      expect(result.responseDeadlineHours,
          AppConstants.defaultResponseDeadlineHours);
      expect(result.deadlineEnabled, true);
      expect(result.deadlineNearMinutes, 30);
      expect(result.deadlineMidMinutes, 60);
    });

    test('returns stored values when document exists', () async {
      await fakeFirestore
          .collection(AppConstants.settingsCollection)
          .doc(AppConstants.globalSettingsDoc)
          .set({
        'maxActiveAppointmentsPerInstructor': 5,
        'responseDeadlineHours': 48,
        'deadlineEnabled': false,
        'deadlineNearMinutes': 15,
        'deadlineMidMinutes': 45,
      });

      final result = await datasource.getGlobalSettings();

      expect(result.maxActiveAppointmentsPerInstructor, 5);
      expect(result.responseDeadlineHours, 48);
      expect(result.deadlineEnabled, false);
      expect(result.deadlineNearMinutes, 15);
      expect(result.deadlineMidMinutes, 45);
    });
  });

  // ── updateGlobalSettings ──────────────────────────────────────────────────

  group('SettingsDatasource.updateGlobalSettings', () {
    test('creates document when it does not exist', () async {
      await datasource
          .updateGlobalSettings({'maxActiveAppointmentsPerInstructor': 3});

      final result = await datasource.getGlobalSettings();
      expect(result.maxActiveAppointmentsPerInstructor, 3);
    });

    test('merges fields without overwriting unrelated fields', () async {
      await fakeFirestore
          .collection(AppConstants.settingsCollection)
          .doc(AppConstants.globalSettingsDoc)
          .set({
        'maxActiveAppointmentsPerInstructor': 2,
        'responseDeadlineHours': 24,
        'deadlineNearMinutes': 30,
      });

      await datasource.updateGlobalSettings({'deadlineNearMinutes': 20});

      final result = await datasource.getGlobalSettings();
      expect(result.deadlineNearMinutes, 20);
      expect(result.maxActiveAppointmentsPerInstructor, 2);
      expect(result.responseDeadlineHours, 24);
    });

    test('overwrites a field with a new value', () async {
      await datasource
          .updateGlobalSettings({'responseDeadlineHours': 72});

      final result = await datasource.getGlobalSettings();
      expect(result.responseDeadlineHours, 72);
    });
  });

  // ── watchGlobalSettings ───────────────────────────────────────────────────

  group('SettingsDatasource.watchGlobalSettings', () {
    test('emits default settings when document does not exist', () async {
      final result = await datasource.watchGlobalSettings().first;

      expect(result.maxActiveAppointmentsPerInstructor,
          AppConstants.defaultMaxActiveAppointments);
    });

    test('emits stored settings when document exists', () async {
      await fakeFirestore
          .collection(AppConstants.settingsCollection)
          .doc(AppConstants.globalSettingsDoc)
          .set({'maxActiveAppointmentsPerInstructor': 10});

      final result = await datasource.watchGlobalSettings().first;
      expect(result.maxActiveAppointmentsPerInstructor, 10);
    });

    test('emits updated value after document changes', () async {
      // Subscribe before mutation
      final eventsFuture =
          datasource.watchGlobalSettings().take(2).toList();
      await Future<void>.delayed(Duration.zero);

      await datasource
          .updateGlobalSettings({'maxActiveAppointmentsPerInstructor': 7});

      final events = await eventsFuture;
      expect(events.last.maxActiveAppointmentsPerInstructor, 7);
    });
  });

  // ── watchRejectionReasons ─────────────────────────────────────────────────

  group('SettingsDatasource.watchRejectionReasons', () {
    test('emits empty list when collection is empty', () async {
      final result = await datasource.watchRejectionReasons().first;
      expect(result, isEmpty);
    });

    test('emits all reasons after one is added', () async {
      final eventsFuture =
          datasource.watchRejectionReasons().take(2).toList();
      await Future<void>.delayed(Duration.zero);

      await datasource.addRejectionReason(_reason());

      final events = await eventsFuture;
      expect(events.last, hasLength(1));
      expect(events.last.first.label.tr, 'Randevu alınamadı');
    });

    test('emits updated list after reason is deleted', () async {
      await datasource.addRejectionReason(_reason());
      final snap = await fakeFirestore
          .collection(AppConstants.rejectionReasonsCollection)
          .get();
      final docId = snap.docs.first.id;

      final eventsFuture =
          datasource.watchRejectionReasons().take(2).toList();
      await Future<void>.delayed(Duration.zero);

      await datasource.deleteRejectionReason(docId);

      final events = await eventsFuture;
      expect(events.last, isEmpty);
    });
  });

  // ── addRejectionReason ────────────────────────────────────────────────────

  group('SettingsDatasource.addRejectionReason', () {
    test('writes document to rejectionReasons collection', () async {
      await datasource.addRejectionReason(_reason(
        tr: 'Müsait değilim',
        en: 'Not available',
        type: RejectionReasonType.cancellation,
        createdBy: 'uid-admin',
      ));

      final snap = await fakeFirestore
          .collection(AppConstants.rejectionReasonsCollection)
          .get();
      expect(snap.docs, hasLength(1));
      final data = snap.docs.first.data();
      expect(data['createdBy'], 'uid-admin');
      expect(data['type'], 'cancellation');
    });

    test('each call creates a separate document', () async {
      await datasource.addRejectionReason(_reason(tr: 'Neden 1', en: 'R1'));
      await datasource.addRejectionReason(_reason(tr: 'Neden 2', en: 'R2'));

      final snap = await fakeFirestore
          .collection(AppConstants.rejectionReasonsCollection)
          .get();
      expect(snap.docs, hasLength(2));
    });
  });

  // ── deleteRejectionReason ─────────────────────────────────────────────────

  group('SettingsDatasource.deleteRejectionReason', () {
    test('removes the document', () async {
      await datasource.addRejectionReason(_reason());
      final snap = await fakeFirestore
          .collection(AppConstants.rejectionReasonsCollection)
          .get();
      final docId = snap.docs.first.id;

      await datasource.deleteRejectionReason(docId);

      final after = await fakeFirestore
          .collection(AppConstants.rejectionReasonsCollection)
          .get();
      expect(after.docs, isEmpty);
    });

    test('does not affect other documents', () async {
      await datasource.addRejectionReason(_reason(tr: 'A', en: 'A'));
      await datasource.addRejectionReason(_reason(tr: 'B', en: 'B'));
      final snap = await fakeFirestore
          .collection(AppConstants.rejectionReasonsCollection)
          .get();
      final firstId = snap.docs.first.id;

      await datasource.deleteRejectionReason(firstId);

      final after = await fakeFirestore
          .collection(AppConstants.rejectionReasonsCollection)
          .get();
      expect(after.docs, hasLength(1));
    });
  });
}
