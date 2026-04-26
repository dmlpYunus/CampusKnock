import 'package:flutter_test/flutter_test.dart';
import 'package:campusknock/data/repositories/user_repository.dart';
import 'package:campusknock/data/datasources/user_datasource.dart';
import 'package:campusknock/data/models/user_model.dart';

class _FakeUserDatasource implements UserDatasource {
  String? updatedUserId;
  Map<String, dynamic>? updatedData;
  String? addedTokenUserId;
  String? addedToken;
  String? removedTokenUserId;
  String? removedToken;

  @override
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    updatedUserId = uid;
    updatedData = data;
  }

  @override
  Future<void> addFcmToken(String uid, String token) async {
    addedTokenUserId = uid;
    addedToken = token;
  }

  @override
  Future<void> removeFcmToken(String uid, String token) async {
    removedTokenUserId = uid;
    removedToken = token;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getUser) return Future<UserModel?>.value(null);
    if (invocation.memberName == #watchUser) return Stream<UserModel?>.value(null);
    if (invocation.memberName == #createUser) return Future<void>.value();
    return super.noSuchMethod(invocation);
  }
}

void main() {
  late _FakeUserDatasource fakeDatasource;
  late UserRepository repository;

  setUp(() {
    fakeDatasource = _FakeUserDatasource();
    repository = UserRepository(fakeDatasource);
  });

  group('UserRepository', () {
    test('updateLanguage passes correctly formatted map', () async {
      await repository.updateLanguage('u1', AppLanguage.en);
      expect(fakeDatasource.updatedUserId, 'u1');
      expect(fakeDatasource.updatedData?['language'], 'en');
    });

    test('updateTheme passes correctly formatted map', () async {
      await repository.updateTheme('u1', AppThemeMode.dark);
      expect(fakeDatasource.updatedUserId, 'u1');
      expect(fakeDatasource.updatedData?['theme'], 'dark');
    });

    test('updateReminderSettings passes JSON map', () async {
      const settings = ReminderSettings(beforeMinutes: 30);
      await repository.updateReminderSettings('u1', settings);
      expect(fakeDatasource.updatedUserId, 'u1');
      final settingsJson = fakeDatasource.updatedData?['reminderSettings'] as Map<String, dynamic>;
      expect(settingsJson['beforeMinutes'], 30);
    });

    test('addFcmToken propagates correctly', () async {
      await repository.addFcmToken('u1', 'token123');
      expect(fakeDatasource.addedTokenUserId, 'u1');
      expect(fakeDatasource.addedToken, 'token123');
    });

    test('removeFcmToken propagates correctly', () async {
      await repository.removeFcmToken('u1', 'token123');
      expect(fakeDatasource.removedTokenUserId, 'u1');
      expect(fakeDatasource.removedToken, 'token123');
    });
  });
}
