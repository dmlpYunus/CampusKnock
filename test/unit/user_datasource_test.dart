import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/core/constants/app_constants.dart';
import 'package:campusknock/data/datasources/user_datasource.dart';
import 'package:campusknock/data/models/user_model.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late UserDatasource datasource;

  /// Writes a minimal user document directly to the fake Firestore.
  Future<void> seedUser({
    String uid = 'uid-1',
    String firstName = 'Ali',
    String lastName = 'Veli',
    String email = 'ali@uni.edu.tr',
    String role = 'student',
  }) =>
      fakeFirestore.collection(AppConstants.usersCollection).doc(uid).set({
        'uid': uid,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'role': role,
        'isActive': true,
        'createdAt': DateTime(2025, 1, 1),
        'fcmTokens': <String>[],
      });

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    datasource = UserDatasource(fakeFirestore);
  });

  // ── getUser ───────────────────────────────────────────────────────────────

  group('UserDatasource.getUser', () {
    test('returns null when document does not exist', () async {
      expect(await datasource.getUser('no-such-uid'), isNull);
    });

    test('returns UserModel when document exists', () async {
      await seedUser(uid: 'u1', firstName: 'Ayşe', role: 'instructor');

      final user = await datasource.getUser('u1');

      expect(user, isNotNull);
      expect(user!.uid, 'u1');
      expect(user.firstName, 'Ayşe');
      expect(user.role, UserRole.instructor);
    });
  });

  // ── watchUser ─────────────────────────────────────────────────────────────

  group('UserDatasource.watchUser', () {
    test('emits null when document does not exist', () async {
      expect(
        await datasource.watchUser('ghost').first,
        isNull,
      );
    });

    test('emits UserModel when document exists', () async {
      await seedUser(uid: 'u2');

      final user = await datasource.watchUser('u2').first;

      expect(user, isNotNull);
      expect(user!.uid, 'u2');
    });

    test('emits updated model after document changes', () async {
      await seedUser(uid: 'u3', firstName: 'Mehmet');

      // Subscribe BEFORE the mutation so we capture both events.
      final eventsFuture = datasource.watchUser('u3').take(2).toList();
      await Future<void>.delayed(Duration.zero); // let initial event through

      await fakeFirestore
          .collection(AppConstants.usersCollection)
          .doc('u3')
          .update({'firstName': 'Fatma'});

      final events = await eventsFuture;
      expect(events.first!.firstName, 'Mehmet');
      expect(events.last!.firstName, 'Fatma');
    });
  });

  // ── createUser ────────────────────────────────────────────────────────────

  group('UserDatasource.createUser', () {
    test('writes document with correct fields', () async {
      final user = UserModel(
        uid: 'new-uid',
        firstName: 'Zeynep',
        lastName: 'Kaya',
        email: 'zeynep@uni.edu.tr',
        role: UserRole.admin,
        isActive: true,
        createdAt: DateTime(2025, 6, 1),
      );

      await datasource.createUser(user);

      final doc = await fakeFirestore
          .collection(AppConstants.usersCollection)
          .doc('new-uid')
          .get();
      expect(doc.exists, isTrue);
      expect(doc['firstName'], 'Zeynep');
      expect(doc['role'], 'admin');
      expect(doc['isActive'], isTrue);
    });
  });

  // ── updateUser ────────────────────────────────────────────────────────────

  group('UserDatasource.updateUser', () {
    test('updates only the specified fields', () async {
      await seedUser(uid: 'u4', firstName: 'Osman');

      await datasource.updateUser('u4', {'firstName': 'Osman Güncellendi'});

      final doc = await fakeFirestore
          .collection(AppConstants.usersCollection)
          .doc('u4')
          .get();
      expect(doc['firstName'], 'Osman Güncellendi');
      // Other fields should be unchanged
      expect(doc['lastName'], 'Veli');
    });
  });

  // ── addFcmToken / removeFcmToken ──────────────────────────────────────────

  group('UserDatasource FCM token management', () {
    test('addFcmToken appends token to array', () async {
      await seedUser(uid: 'u5');

      await datasource.addFcmToken('u5', 'token-abc');

      final doc = await fakeFirestore
          .collection(AppConstants.usersCollection)
          .doc('u5')
          .get();
      final tokens = List<String>.from(doc['fcmTokens'] as List);
      expect(tokens, contains('token-abc'));
    });

    test('addFcmToken does not duplicate tokens', () async {
      await seedUser(uid: 'u6');

      await datasource.addFcmToken('u6', 'token-dup');
      await datasource.addFcmToken('u6', 'token-dup');

      final doc = await fakeFirestore
          .collection(AppConstants.usersCollection)
          .doc('u6')
          .get();
      final tokens = List<String>.from(doc['fcmTokens'] as List);
      expect(tokens.where((t) => t == 'token-dup'), hasLength(1));
    });

    test('removeFcmToken removes existing token', () async {
      await fakeFirestore
          .collection(AppConstants.usersCollection)
          .doc('u7')
          .set({
        'uid': 'u7',
        'firstName': 'A',
        'lastName': 'B',
        'email': 'a@b.com',
        'role': 'student',
        'isActive': true,
        'createdAt': DateTime(2025, 1, 1),
        'fcmTokens': ['token-1', 'token-2'],
      });

      await datasource.removeFcmToken('u7', 'token-1');

      final doc = await fakeFirestore
          .collection(AppConstants.usersCollection)
          .doc('u7')
          .get();
      final tokens = List<String>.from(doc['fcmTokens'] as List);
      expect(tokens, isNot(contains('token-1')));
      expect(tokens, contains('token-2'));
    });
  });
}
