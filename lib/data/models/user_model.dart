import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

enum UserRole { student, instructor, admin }

enum AppLanguage { tr, en }

enum AppThemeMode { system, light, dark }

@freezed
abstract class UserModel with _$UserModel {
  const factory UserModel({
    required String uid,
    required String firstName,
    required String lastName,
    required String email,
    required UserRole role,
    @Default(AppLanguage.tr) AppLanguage language,
    @Default(AppThemeMode.system) AppThemeMode theme,
    @Default([]) List<String> fcmTokens,
    @Default(true) bool isActive,
    @Default(ReminderSettings()) ReminderSettings reminderSettings,
    @TimestampConverter() DateTime? createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return UserModel.fromJson({...data, 'uid': doc.id});
  }

  const UserModel._();

  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('uid');
    json['reminderSettings'] = reminderSettings.toJson();
    return json;
  }
}

@freezed
abstract class ReminderSettings with _$ReminderSettings {
  const factory ReminderSettings({
    @Default(60) int beforeMinutes,
  }) = _ReminderSettings;

  factory ReminderSettings.fromJson(Map<String, dynamic> json) =>
      _$ReminderSettingsFromJson(json);
}

class TimestampConverter implements JsonConverter<DateTime?, dynamic> {
  const TimestampConverter();

  @override
  DateTime? fromJson(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  @override
  dynamic toJson(DateTime? date) {
    if (date == null) return null;
    return Timestamp.fromDate(date);
  }
}
