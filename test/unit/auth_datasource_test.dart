import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:campusknock/data/datasources/auth_datasource.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

class _MockUserCredential extends Mock implements UserCredential {}

class _FakeAuthCredential extends Fake implements AuthCredential {}

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeAuthCredential());
  });

  late _MockFirebaseAuth firebaseAuth;
  late AuthDatasource datasource;

  setUp(() {
    firebaseAuth = _MockFirebaseAuth();
    datasource = AuthDatasource(firebaseAuth);
  });

  group('signInWithEmailAndPassword', () {
    test('forwards email/password to FirebaseAuth and returns the credential',
        () async {
      final cred = _MockUserCredential();
      when(
        () => firebaseAuth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => cred);

      final result = await datasource.signInWithEmailAndPassword(
        email: 'a@b.c',
        password: 'pw',
      );

      expect(result, cred);
      verify(
        () => firebaseAuth.signInWithEmailAndPassword(
          email: 'a@b.c',
          password: 'pw',
        ),
      ).called(1);
    });

    test('propagates FirebaseAuthException', () async {
      when(
        () => firebaseAuth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer(
        (_) async => throw FirebaseAuthException(code: 'wrong-password'),
      );

      await expectLater(
        datasource.signInWithEmailAndPassword(email: 'a@b.c', password: 'pw'),
        throwsA(isA<FirebaseAuthException>()
            .having((e) => e.code, 'code', 'wrong-password')),
      );
    });
  });

  group('createUserWithEmailAndPassword', () {
    test('forwards args and returns the credential', () async {
      final cred = _MockUserCredential();
      when(
        () => firebaseAuth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => cred);

      final result = await datasource.createUserWithEmailAndPassword(
        email: 'new@x.com',
        password: 'NewPass1',
      );

      expect(result, cred);
      verify(
        () => firebaseAuth.createUserWithEmailAndPassword(
          email: 'new@x.com',
          password: 'NewPass1',
        ),
      ).called(1);
    });
  });

  group('sendPasswordResetEmail', () {
    test('forwards the email', () async {
      when(() => firebaseAuth.sendPasswordResetEmail(email: any(named: 'email')))
          .thenAnswer((_) async {});

      await datasource.sendPasswordResetEmail('forgot@x.com');

      verify(
        () => firebaseAuth.sendPasswordResetEmail(email: 'forgot@x.com'),
      ).called(1);
    });
  });

  group('signOut', () {
    test('delegates to FirebaseAuth.signOut', () async {
      when(() => firebaseAuth.signOut()).thenAnswer((_) async {});

      await datasource.signOut();

      verify(() => firebaseAuth.signOut()).called(1);
    });
  });

  group('updatePassword', () {
    test('updates the password on the current user', () async {
      final user = _MockUser();
      when(() => firebaseAuth.currentUser).thenReturn(user);
      when(() => user.updatePassword(any())).thenAnswer((_) async {});

      await datasource.updatePassword('NewPass1');

      verify(() => user.updatePassword('NewPass1')).called(1);
    });

    test('throws when there is no authenticated user', () async {
      when(() => firebaseAuth.currentUser).thenReturn(null);

      await expectLater(
        datasource.updatePassword('NewPass1'),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('No authenticated user'),
        )),
      );
    });
  });

  group('reauthenticate', () {
    test('builds an EmailAuthProvider credential from the email/password '
        'and reauthenticates the current user', () async {
      final user = _MockUser();
      when(() => firebaseAuth.currentUser).thenReturn(user);
      when(() => user.reauthenticateWithCredential(any()))
          .thenAnswer((_) async => _MockUserCredential());

      await datasource.reauthenticate(email: 'a@b.c', password: 'pw');

      final captured = verify(
        () => user.reauthenticateWithCredential(captureAny()),
      ).captured;
      expect(captured, hasLength(1));
      // EmailAuthProvider returns a sealed AuthCredential we cannot inspect
      // directly, so verify the type and provider id.
      final credential = captured.first as AuthCredential;
      expect(credential.providerId, 'password');
    });

    test('throws when there is no authenticated user', () async {
      when(() => firebaseAuth.currentUser).thenReturn(null);

      await expectLater(
        datasource.reauthenticate(email: 'a@b.c', password: 'pw'),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('No authenticated user'),
        )),
      );
    });
  });

  group('properties', () {
    test('currentUser returns FirebaseAuth.currentUser', () {
      final user = _MockUser();
      when(() => firebaseAuth.currentUser).thenReturn(user);
      expect(datasource.currentUser, user);
    });

    test('authStateChanges forwards the FirebaseAuth stream', () async {
      final user = _MockUser();
      when(() => firebaseAuth.authStateChanges())
          .thenAnswer((_) => Stream.value(user));

      final emitted = await datasource.authStateChanges.first;
      expect(emitted, user);
    });
  });
}
