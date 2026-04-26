// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudentModel _$StudentModelFromJson(Map<String, dynamic> json) =>
    _StudentModel(
      uid: json['uid'] as String,
      studentNumber: json['studentNumber'] as String,
      departmentId: json['departmentId'] as String?,
    );

Map<String, dynamic> _$StudentModelToJson(_StudentModel instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'studentNumber': instance.studentNumber,
      'departmentId': instance.departmentId,
    };
