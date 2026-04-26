import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/core/constants/app_constants.dart';
import 'package:campusknock/data/datasources/log_datasource.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late LogDatasource datasource;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    datasource = LogDatasource(fakeFirestore);
  });

  // ── log — required fields ─────────────────────────────────────────────────

  group('LogDatasource.log — required fields', () {
    test('creates a document in the logs collection', () async {
      await datasource.log(userId: 'user-1', action: 'login');

      final snap =
          await fakeFirestore.collection(AppConstants.logsCollection).get();
      expect(snap.docs, hasLength(1));
    });

    test('writes userId and action to the document', () async {
      await datasource.log(userId: 'uid-abc', action: 'appointment_created');

      final snap =
          await fakeFirestore.collection(AppConstants.logsCollection).get();
      final data = snap.docs.first.data();
      expect(data['userId'], 'uid-abc');
      expect(data['action'], 'appointment_created');
    });

    test('includes createdAt timestamp field', () async {
      await datasource.log(userId: 'u1', action: 'signup');

      final snap =
          await fakeFirestore.collection(AppConstants.logsCollection).get();
      final data = snap.docs.first.data();
      expect(data.containsKey('createdAt'), isTrue);
    });
  });

  // ── log — optional fields omitted when null ───────────────────────────────

  group('LogDatasource.log — optional fields', () {
    test('omits targetId when not provided', () async {
      await datasource.log(userId: 'u1', action: 'view');

      final snap =
          await fakeFirestore.collection(AppConstants.logsCollection).get();
      final data = snap.docs.first.data();
      expect(data.containsKey('targetId'), isFalse);
    });

    test('omits targetType when not provided', () async {
      await datasource.log(userId: 'u1', action: 'view');

      final snap =
          await fakeFirestore.collection(AppConstants.logsCollection).get();
      final data = snap.docs.first.data();
      expect(data.containsKey('targetType'), isFalse);
    });

    test('omits metadata when not provided', () async {
      await datasource.log(userId: 'u1', action: 'view');

      final snap =
          await fakeFirestore.collection(AppConstants.logsCollection).get();
      final data = snap.docs.first.data();
      expect(data.containsKey('metadata'), isFalse);
    });

    test('writes targetId when provided', () async {
      await datasource.log(
        userId: 'u1',
        action: 'appointment_approved',
        targetId: 'appt-42',
      );

      final snap =
          await fakeFirestore.collection(AppConstants.logsCollection).get();
      final data = snap.docs.first.data();
      expect(data['targetId'], 'appt-42');
    });

    test('writes targetType when provided', () async {
      await datasource.log(
        userId: 'u1',
        action: 'appointment_approved',
        targetType: 'appointment',
      );

      final snap =
          await fakeFirestore.collection(AppConstants.logsCollection).get();
      final data = snap.docs.first.data();
      expect(data['targetType'], 'appointment');
    });

    test('writes metadata map when provided', () async {
      await datasource.log(
        userId: 'u1',
        action: 'settings_updated',
        metadata: {'field': 'reminderHours', 'oldValue': 12, 'newValue': 6},
      );

      final snap =
          await fakeFirestore.collection(AppConstants.logsCollection).get();
      final data = snap.docs.first.data();
      expect(data['metadata'], isA<Map<String, dynamic>>());
      final metadata = data['metadata'] as Map<String, dynamic>;
      expect(metadata['field'], 'reminderHours');
      expect(metadata['newValue'], 6);
    });
  });

  // ── log — multiple calls create separate documents ────────────────────────

  group('LogDatasource.log — multiple calls', () {
    test('each call creates a separate document', () async {
      await datasource.log(userId: 'u1', action: 'login');
      await datasource.log(userId: 'u1', action: 'logout');
      await datasource.log(userId: 'u2', action: 'login');

      final snap =
          await fakeFirestore.collection(AppConstants.logsCollection).get();
      expect(snap.docs, hasLength(3));
    });

    test('documents from different users are independent', () async {
      await datasource.log(userId: 'user-A', action: 'signup');
      await datasource.log(userId: 'user-B', action: 'login');

      final snap =
          await fakeFirestore.collection(AppConstants.logsCollection).get();
      final userIds =
          snap.docs.map((d) => d.data()['userId'] as String).toSet();
      expect(userIds, containsAll(['user-A', 'user-B']));
    });
  });
}
