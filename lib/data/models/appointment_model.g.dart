// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppointmentModel _$AppointmentModelFromJson(Map<String, dynamic> json) =>
    _AppointmentModel(
      id: json['id'] as String,
      studentId: json['studentId'] as String,
      instructorId: json['instructorId'] as String,
      departmentId: json['departmentId'] as String,
      slotDate: json['slotDate'] as String,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      status: $enumDecode(_$AppointmentStatusEnumMap, json['status']),
      topic: json['topic'] as String?,
      originalTopic: json['originalTopic'] as String?,
      zoomLink: json['zoomLink'] as String?,
      zoomMeetingId: json['zoomMeetingId'] as String?,
      rejectionReasonId: json['rejectionReasonId'] as String?,
      rejectionNote: json['rejectionNote'] as String?,
      cancelledBy: $enumDecodeNullable(
        _$CancelledByEnumMap,
        json['cancelledBy'],
      ),
      cancellationReasonId: json['cancellationReasonId'] as String?,
      cancellationNote: json['cancellationNote'] as String?,
      createdAt: const TimestampConverter().fromJson(json['createdAt']),
      updatedAt: const TimestampConverter().fromJson(json['updatedAt']),
      responseDeadline: const TimestampConverter().fromJson(
        json['responseDeadline'],
      ),
      approvedAt: const TimestampConverter().fromJson(json['approvedAt']),
      rejectedAt: const TimestampConverter().fromJson(json['rejectedAt']),
    );

Map<String, dynamic> _$AppointmentModelToJson(_AppointmentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'studentId': instance.studentId,
      'instructorId': instance.instructorId,
      'departmentId': instance.departmentId,
      'slotDate': instance.slotDate,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
      'status': _$AppointmentStatusEnumMap[instance.status]!,
      'topic': instance.topic,
      'originalTopic': instance.originalTopic,
      'zoomLink': instance.zoomLink,
      'zoomMeetingId': instance.zoomMeetingId,
      'rejectionReasonId': instance.rejectionReasonId,
      'rejectionNote': instance.rejectionNote,
      'cancelledBy': _$CancelledByEnumMap[instance.cancelledBy],
      'cancellationReasonId': instance.cancellationReasonId,
      'cancellationNote': instance.cancellationNote,
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
      'updatedAt': const TimestampConverter().toJson(instance.updatedAt),
      'responseDeadline': const TimestampConverter().toJson(
        instance.responseDeadline,
      ),
      'approvedAt': const TimestampConverter().toJson(instance.approvedAt),
      'rejectedAt': const TimestampConverter().toJson(instance.rejectedAt),
    };

const _$AppointmentStatusEnumMap = {
  AppointmentStatus.pending: 'pending',
  AppointmentStatus.approved: 'approved',
  AppointmentStatus.rejected: 'rejected',
  AppointmentStatus.cancelled: 'cancelled',
  AppointmentStatus.expired: 'expired',
};

const _$CancelledByEnumMap = {
  CancelledBy.student: 'student',
  CancelledBy.instructor: 'instructor',
  CancelledBy.admin: 'admin',
};
