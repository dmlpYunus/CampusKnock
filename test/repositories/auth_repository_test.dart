import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:campusknock/data/datasources/auth_datasource.dart';
import 'package:campusknock/data/datasources/log_datasource.dart';
import 'package:campusknock/data/datasources/student_datasource.dart';
import 'package:campusknock/data/datasources/user_datasource.dart';
import 'package:campusknock/data/models/student_model.dart';
import 'package:campusknock/data/models/user_model.dart';
import 'package:campusknock/data/repositories/auth_repository.dart';
import 'package:campusknock/data/repositories/log_repository.dart';

class _FakeAuthDatasource implements AuthDatasource {
  UserCredential? signInResult;
  Exception? signInError;
  UserCredential? createUserResult;
  Exception? createUserError;
  Exception? reauthError;
  Exception? updatePasswordError;

  String? signedInEmail;
  String? signedInPassword;
  String? createdEmail;
  String? createdPassword;
  String? reauthEmail;
  String? reauthPassword;
  String? updatedPassword;
  String? passwordResetEmail;
  bool signOutCalled = false;

  User? currentUserOverride;

  @override
  User? get currentUser => currentUserOverride;

  @override
  Stream<User?> get authStateChanges => const Stream.empty();

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    signedInEmail = email;
    signedInPassword = password;
    if (signInError != null) throw signInError!;
    return signInResult!;
  }

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    createdEmail = email;
    createdPassword = password;
    if (createUserError != null) throw createUserError!;
    return createUserResult!;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    passwordResetEmail = email;
  }

  @override
  Future<void> signOut() async {
    signOutCalled = true;
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    updatedPassword = newPassword;
    if (updatePasswordError != null) throw updatePasswordError!;
  }

  @override
  Future<void> reauthenticate({
    required String email,
    required String password,
  }) async {
    reauthEmail = email;
    reauthPassword = password;
    if (reauthError != null) throw reauthError!;
  }
}

class _FakeUserDatasource implements UserDatasource {
  final Map<String, UserModel> users = {};
  final List<UserModel> created = [];

  @override
  Future<UserModel?> getUser(String uid) async => users[uid];

  @override
  Future<void> createUser(UserModel user) async {
    created.add(user);
    users[user.uid] = user;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStudentDatasource implements StudentDatasource {
  final List<StudentModel> created = [];

  @override
  Future<void> createStudent(StudentModel student) async {
    created.add(student);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeLogDatasource implements LogDatasource {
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

class _MockUser extends Mock implements User {}

class _MockUserCredential extends Mock implements UserCredential {}

UserCredential _credentialFor({required String uid, String? email}) {
  final user = _MockUser();
  when(() => user.uid).thenReturn(uid);
  when(() => user.email).thenReturn(email);
  final cred = _MockUserCredential();
  when(() => cred.user).thenReturn(user);
  return cred;
}

void main() {
  late _FakeAuthDatasource fakeAuth;
  late _FakeUserDatasource fakeUsers;
  late _FakeStudentDatasource fakeStudents;
  late _FakeLogDatasource fakeLog;
  late AuthRepository repository;

  setUp(() {
    fakeAuth = _FakeAuthDatasource();
    fakeUsers = _FakeUserDatasource();
    fakeStudents = _FakeStudentDatasource();
    fakeLog = _FakeLogDatasource();
    repository = AuthRepository(
      authDatasource: fakeAuth,
      userDatasource: fakeUsers,
      studentDatasource: fakeStudents,
      logRepository: LogRepository(fakeLog),
    );
  });

  group('AuthRepository.signIn', () {
    test('returns active user and logs sign-in', () async {
      final user = UserModel(
        uid: 'u1',
        firstName: 'Ada',
        lastName: 'Lovelace',
        email: 'ada@x.com',
        role: UserRole.student,
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      );
      fakeUsers.users['u1'] = user;
      fakeAuth.signInResult = _credentialFor(uid: 'u1', email: 'ada@x.com');

      final result = await repository.signIn(
        email: 'ada@x.com',
        password: 'pw',
      );

      expect(result.uid, 'u1');
      expect(fakeAuth.signedInEmail, 'ada@x.com');
      expect(fakeAuth.signedInPassword, 'pw');

      // logSignIn is fire-and-forget — yield once so it can run.
      await Future<void>.delayed(Duration.zero);
      expect(fakeLog.calls, hasLength(1));
      expect(fakeLog.calls.first['action'], 'auth.sign_in');
      expect(fakeLog.calls.first['userId'], 'u1');
    });

    test('throws when user record is missing in Firestore', () async {
      fakeAuth.signInResult = _credentialFor(uid: 'u1', email: 'ada@x.com');

      expect(
        () => repository.signIn(email: 'ada@x.com', password: 'pw'),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('User record not found'),
        )),
      );
    });

    test('throws when account is deactivated', () async {
      fakeUsers.users['u1'] = UserModel(
        uid: 'u1',
        firstName: 'Ada',
        lastName: 'Lovelace',
        email: 'ada@x.com',
        role: UserRole.student,
        isActive: false,
        createdAt: DateTime(2026, 1, 1),
      );
      fakeAuth.signInResult = _credentialFor(uid: 'u1', email: 'ada@x.com');

      expect(
        () => repository.signIn(email: 'ada@x.com', password: 'pw'),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('deactivated'),
        )),
      );
    });

    test('propagates Firebase auth errors', () async {
      fakeAuth.signInError = FirebaseAuthException(code: 'wrong-password');

      expect(
        () => repository.signIn(email: 'a@b.c', password: 'bad'),
        throwsA(isA<FirebaseAuthException>()),
      );
    });
  });

  group('AuthRepository.signUp', () {
    test('creates user + student records in parallel and logs sign-up',
        () async {
      fakeAuth.createUserResult = _credentialFor(uid: 'u9');

      final result = await repository.signUp(
        firstName: 'Ada',
        lastName: 'Lovelace',
        email: 'ada@x.com',
        password: 'pw',
        studentNumber: '42',
        departmentId: 'dept_cs',
      );

      expect(result.uid, 'u9');
      expect(result.role, UserRole.student);
      expect(fakeUsers.created, hasLength(1));
      expect(fakeUsers.created.first.uid, 'u9');
      expect(fakeUsers.created.first.firstName, 'Ada');
      expect(fakeStudents.created, hasLength(1));
      expect(fakeStudents.created.first.uid, 'u9');
      expect(fakeStudents.created.first.studentNumber, '42');
      expect(fakeStudents.created.first.departmentId, 'dept_cs');

      await Future<void>.delayed(Duration.zero);
      expect(fakeLog.calls, hasLength(1));
      expect(fakeLog.calls.first['action'], 'auth.sign_up');
      expect(fakeLog.calls.first['metadata'], {'role': 'student'});
    });

    test('accepts null departmentId', () async {
      fakeAuth.createUserResult = _credentialFor(uid: 'u9');

      await repository.signUp(
        firstName: 'A',
        lastName: 'B',
        email: 'a@b.c',
        password: 'pw',
        studentNumber: '1',
      );

      expect(fakeStudents.created.first.departmentId, isNull);
    });
  });

  group('AuthRepository.sendPasswordReset', () {
    test('forwards email to datasource', () async {
      await repository.sendPasswordReset('forgot@x.com');
      expect(fakeAuth.passwordResetEmail, 'forgot@x.com');
    });
  });

  group('AuthRepository.signOut', () {
    test('signs out and logs when a user was signed in', () async {
      final user = _MockUser();
      when(() => user.uid).thenReturn('u1');
      fakeAuth.currentUserOverride = user;

      await repository.signOut();

      expect(fakeAuth.signOutCalled, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(fakeLog.calls, hasLength(1));
      expect(fakeLog.calls.first['action'], 'auth.sign_out');
      expect(fakeLog.calls.first['userId'], 'u1');
    });

    test('signs out without logging when no user is present', () async {
      fakeAuth.currentUserOverride = null;

      await repository.signOut();

      expect(fakeAuth.signOutCalled, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(fakeLog.calls, isEmpty);
    });
  });

  group('AuthRepository.changePassword', () {
    test('reauthenticates with current password then updates', () async {
      final user = _MockUser();
      when(() => user.email).thenReturn('ada@x.com');
      fakeAuth.currentUserOverride = user;

      await repository.changePassword(
        currentPassword: 'old',
        newPassword: 'NewPass1',
      );

      expect(fakeAuth.reauthEmail, 'ada@x.com');
      expect(fakeAuth.reauthPassword, 'old');
      expect(fakeAuth.updatedPassword, 'NewPass1');
    });

    test('throws when no authenticated user', () async {
      fakeAuth.currentUserOverride = null;

      expect(
        () => repository.changePassword(
          currentPassword: 'old',
          newPassword: 'NewPass1',
        ),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('No authenticated user'),
        )),
      );
    });

    test('does not call updatePassword when reauthenticate fails', () async {
      final user = _MockUser();
      when(() => user.email).thenReturn('ada@x.com');
      fakeAuth.currentUserOverride = user;
      fakeAuth.reauthError = FirebaseAuthException(code: 'wrong-password');

      await expectLater(
        repository.changePassword(
          currentPassword: 'wrong',
          newPassword: 'NewPass1',
        ),
        throwsA(isA<FirebaseAuthException>()),
      );
      expect(fakeAuth.updatedPassword, isNull);
    });
  });
}
