import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import '../datasources/auth_datasource.dart';
import '../datasources/user_datasource.dart';
import '../datasources/student_datasource.dart';
import '../models/user_model.dart';
import '../models/student_model.dart';
import 'log_repository.dart';

class AuthRepository {
  AuthRepository({
    required AuthDatasource authDatasource,
    required UserDatasource userDatasource,
    required StudentDatasource studentDatasource,
    required LogRepository logRepository,
  })  : _auth = authDatasource,
        _users = userDatasource,
        _students = studentDatasource,
        _log = logRepository;

  final AuthDatasource _auth;
  final UserDatasource _users;
  final StudentDatasource _students;
  final LogRepository _log;

  Stream<User?> get authStateChanges => _auth.authStateChanges;
  User? get currentUser => _auth.currentUser;

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = await _users.getUser(credential.user!.uid);
    if (user == null) throw Exception('User record not found');
    if (!user.isActive) throw Exception('Account is deactivated');
    unawaited(_log.logSignIn(user.uid));
    return user;
  }

  Future<UserModel> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String studentNumber,
    String? departmentId,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    final userModel = UserModel(
      uid: uid,
      firstName: firstName,
      lastName: lastName,
      email: email,
      role: UserRole.student,
      createdAt: DateTime.now(),
    );
    final studentModel = StudentModel(
      uid: uid,
      studentNumber: studentNumber,
      departmentId: departmentId,
    );

    await Future.wait([
      _users.createUser(userModel),
      _students.createStudent(studentModel),
    ]);
    unawaited(_log.logSignUp(uid));
    return userModel;
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email);

  Future<void> signOut() async {
    final uid = _auth.currentUser?.uid;
    await _auth.signOut();
    if (uid != null) unawaited(_log.logSignOut(uid));
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No authenticated user');
    await _auth.reauthenticate(email: user.email!, password: currentPassword);
    await _auth.updatePassword(newPassword);
  }
}
