// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rejection_reason_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RejectionReasonModel _$RejectionReasonModelFromJson(
  Map<String, dynamic> json,
) => _RejectionReasonModel(
  id: json['id'] as String,
  label: LocalizedString.fromJson(json['label'] as Map<String, dynamic>),
  type: $enumDecode(_$RejectionReasonTypeEnumMap, json['type']),
  createdBy: json['createdBy'] as String,
);

Map<String, dynamic> _$RejectionReasonModelToJson(
  _RejectionReasonModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'label': instance.label,
  'type': _$RejectionReasonTypeEnumMap[instance.type]!,
  'createdBy': instance.createdBy,
};

const _$RejectionReasonTypeEnumMap = {
  RejectionReasonType.rejection: 'rejection',
  RejectionReasonType.cancellation: 'cancellation',
};
