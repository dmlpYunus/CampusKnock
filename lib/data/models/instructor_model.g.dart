// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'instructor_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WeeklySlot _$WeeklySlotFromJson(Map<String, dynamic> json) => _WeeklySlot(
  dayOfWeek: (json['dayOfWeek'] as num).toInt(),
  startTime: json['startTime'] as String,
  endTime: json['endTime'] as String,
);

Map<String, dynamic> _$WeeklySlotToJson(_WeeklySlot instance) =>
    <String, dynamic>{
      'dayOfWeek': instance.dayOfWeek,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
    };

_BlockedSlot _$BlockedSlotFromJson(Map<String, dynamic> json) => _BlockedSlot(
  name: json['name'] as String?,
  date: json['date'] as String?,
  endDate: json['endDate'] as String?,
  daysOfWeek:
      (json['daysOfWeek'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const [],
  startTime: json['startTime'] as String?,
  endTime: json['endTime'] as String?,
);

Map<String, dynamic> _$BlockedSlotToJson(_BlockedSlot instance) =>
    <String, dynamic>{
      'name': ?instance.name,
      'date': ?instance.date,
      'endDate': ?instance.endDate,
      'daysOfWeek': instance.daysOfWeek,
      'startTime': ?instance.startTime,
      'endTime': ?instance.endTime,
    };

_WorkingHours _$WorkingHoursFromJson(Map<String, dynamic> json) =>
    _WorkingHours(
      start: json['start'] as String? ?? '09:00',
      end: json['end'] as String? ?? '17:00',
    );

Map<String, dynamic> _$WorkingHoursToJson(_WorkingHours instance) =>
    <String, dynamic>{'start': instance.start, 'end': instance.end};

_InstructorModel _$InstructorModelFromJson(Map<String, dynamic> json) =>
    _InstructorModel(
      uid: json['uid'] as String,
      title: json['title'] as String,
      departmentId: json['departmentId'] as String?,
      weeklySlots:
          (json['weeklySlots'] as List<dynamic>?)
              ?.map((e) => WeeklySlot.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      blockedDates:
          (json['blockedDates'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      blockedSlots:
          (json['blockedSlots'] as List<dynamic>?)
              ?.map((e) => BlockedSlot.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      workingHours: json['workingHours'] == null
          ? const WorkingHours()
          : WorkingHours.fromJson(json['workingHours'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$InstructorModelToJson(_InstructorModel instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'title': instance.title,
      'departmentId': instance.departmentId,
      'weeklySlots': instance.weeklySlots,
      'blockedDates': instance.blockedDates,
      'blockedSlots': instance.blockedSlots,
      'workingHours': instance.workingHours,
    };
