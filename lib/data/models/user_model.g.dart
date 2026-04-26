// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserModel _$UserModelFromJson(Map<String, dynamic> json) => _UserModel(
  uid: json['uid'] as String,
  firstName: json['firstName'] as String,
  lastName: json['lastName'] as String,
  email: json['email'] as String,
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
  language:
      $enumDecodeNullable(_$AppLanguageEnumMap, json['language']) ??
      AppLanguage.tr,
  theme:
      $enumDecodeNullable(_$AppThemeModeEnumMap, json['theme']) ??
      AppThemeMode.system,
  fcmTokens:
      (json['fcmTokens'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  isActive: json['isActive'] as bool? ?? true,
  reminderSettings: json['reminderSettings'] == null
      ? const ReminderSettings()
      : ReminderSettings.fromJson(
          json['reminderSettings'] as Map<String, dynamic>,
        ),
  createdAt: const TimestampConverter().fromJson(json['createdAt']),
);

Map<String, dynamic> _$UserModelToJson(_UserModel instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'email': instance.email,
      'role': _$UserRoleEnumMap[instance.role]!,
      'language': _$AppLanguageEnumMap[instance.language]!,
      'theme': _$AppThemeModeEnumMap[instance.theme]!,
      'fcmTokens': instance.fcmTokens,
      'isActive': instance.isActive,
      'reminderSettings': instance.reminderSettings,
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
    };

const _$UserRoleEnumMap = {
  UserRole.student: 'student',
  UserRole.instructor: 'instructor',
  UserRole.admin: 'admin',
};

const _$AppLanguageEnumMap = {AppLanguage.tr: 'tr', AppLanguage.en: 'en'};

const _$AppThemeModeEnumMap = {
  AppThemeMode.system: 'system',
  AppThemeMode.light: 'light',
  AppThemeMode.dark: 'dark',
};

_ReminderSettings _$ReminderSettingsFromJson(Map<String, dynamic> json) =>
    _ReminderSettings(
      beforeMinutes: (json['beforeMinutes'] as num?)?.toInt() ?? 60,
    );

Map<String, dynamic> _$ReminderSettingsToJson(_ReminderSettings instance) =>
    <String, dynamic>{'beforeMinutes': instance.beforeMinutes};
