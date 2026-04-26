// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationModel _$NotificationModelFromJson(Map<String, dynamic> json) =>
    _NotificationModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      type: json['type'] as String,
      title: LocalizedString.fromJson(json['title'] as Map<String, dynamic>),
      body: LocalizedString.fromJson(json['body'] as Map<String, dynamic>),
      appointmentId: json['appointmentId'] as String?,
      read: json['read'] as bool? ?? false,
      createdAt: const TimestampConverter().fromJson(json['createdAt']),
    );

Map<String, dynamic> _$NotificationModelToJson(_NotificationModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'type': instance.type,
      'title': instance.title,
      'body': instance.body,
      'appointmentId': instance.appointmentId,
      'read': instance.read,
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
    };
