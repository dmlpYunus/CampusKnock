import '../datasources/user_datasource.dart';
import '../models/user_model.dart';

class UserRepository {
  UserRepository(this._datasource);

  final UserDatasource _datasource;

  Future<UserModel?> getUser(String uid) => _datasource.getUser(uid);

  Stream<UserModel?> watchUser(String uid) => _datasource.watchUser(uid);

  Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      _datasource.updateUser(uid, data);

  Future<void> updateLanguage(String uid, AppLanguage language) =>
      _datasource.updateUser(uid, {'language': language.name});

  Future<void> updateTheme(String uid, AppThemeMode theme) =>
      _datasource.updateUser(uid, {'theme': theme.name});

  Future<void> updateReminderSettings(
    String uid,
    ReminderSettings settings,
  ) =>
      _datasource.updateUser(uid, {'reminderSettings': settings.toJson()});

  Future<void> addFcmToken(String uid, String token) =>
      _datasource.addFcmToken(uid, token);

  Future<void> removeFcmToken(String uid, String token) =>
      _datasource.removeFcmToken(uid, token);

  Future<void> removeFcmTokenFromOtherUsers(String currentUid, String token) =>
      _datasource.removeFcmTokenFromOtherUsers(currentUid, token);
}
