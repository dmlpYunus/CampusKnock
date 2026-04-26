// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GlobalSettings _$GlobalSettingsFromJson(Map<String, dynamic> json) =>
    _GlobalSettings(
      maxActiveAppointmentsPerInstructor:
          (json['maxActiveAppointmentsPerInstructor'] as num?)?.toInt() ??
          AppConstants.defaultMaxActiveAppointments,
      deadlineEnabled: json['deadlineEnabled'] as bool? ?? true,
      deadlineNearMinutes: (json['deadlineNearMinutes'] as num?)?.toInt() ?? 30,
      deadlineMidMinutes: (json['deadlineMidMinutes'] as num?)?.toInt() ?? 60,
      responseDeadlineHours:
          (json['responseDeadlineHours'] as num?)?.toInt() ??
          AppConstants.defaultResponseDeadlineHours,
    );

Map<String, dynamic> _$GlobalSettingsToJson(_GlobalSettings instance) =>
    <String, dynamic>{
      'maxActiveAppointmentsPerInstructor':
          instance.maxActiveAppointmentsPerInstructor,
      'deadlineEnabled': instance.deadlineEnabled,
      'deadlineNearMinutes': instance.deadlineNearMinutes,
      'deadlineMidMinutes': instance.deadlineMidMinutes,
      'responseDeadlineHours': instance.responseDeadlineHours,
    };
