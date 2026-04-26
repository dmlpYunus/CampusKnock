// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'appointment_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppointmentModel {

 String get id; String get studentId; String get instructorId; String get departmentId; String get slotDate;// DD.MM.YYYY
 String get startTime;// HH:mm
 String get endTime;// HH:mm
 AppointmentStatus get status; String? get topic; String? get originalTopic; String? get zoomLink; String? get zoomMeetingId; String? get rejectionReasonId; String? get rejectionNote; CancelledBy? get cancelledBy; String? get cancellationReasonId; String? get cancellationNote;@TimestampConverter() DateTime? get createdAt;@TimestampConverter() DateTime? get updatedAt;@TimestampConverter() DateTime? get responseDeadline;@TimestampConverter() DateTime? get approvedAt;@TimestampConverter() DateTime? get rejectedAt;
/// Create a copy of AppointmentModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentModelCopyWith<AppointmentModel> get copyWith => _$AppointmentModelCopyWithImpl<AppointmentModel>(this as AppointmentModel, _$identity);

  /// Serializes this AppointmentModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentModel&&(identical(other.id, id) || other.id == id)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.instructorId, instructorId) || other.instructorId == instructorId)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.slotDate, slotDate) || other.slotDate == slotDate)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.status, status) || other.status == status)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.originalTopic, originalTopic) || other.originalTopic == originalTopic)&&(identical(other.zoomLink, zoomLink) || other.zoomLink == zoomLink)&&(identical(other.zoomMeetingId, zoomMeetingId) || other.zoomMeetingId == zoomMeetingId)&&(identical(other.rejectionReasonId, rejectionReasonId) || other.rejectionReasonId == rejectionReasonId)&&(identical(other.rejectionNote, rejectionNote) || other.rejectionNote == rejectionNote)&&(identical(other.cancelledBy, cancelledBy) || other.cancelledBy == cancelledBy)&&(identical(other.cancellationReasonId, cancellationReasonId) || other.cancellationReasonId == cancellationReasonId)&&(identical(other.cancellationNote, cancellationNote) || other.cancellationNote == cancellationNote)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.responseDeadline, responseDeadline) || other.responseDeadline == responseDeadline)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.rejectedAt, rejectedAt) || other.rejectedAt == rejectedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,studentId,instructorId,departmentId,slotDate,startTime,endTime,status,topic,originalTopic,zoomLink,zoomMeetingId,rejectionReasonId,rejectionNote,cancelledBy,cancellationReasonId,cancellationNote,createdAt,updatedAt,responseDeadline,approvedAt,rejectedAt]);

@override
String toString() {
  return 'AppointmentModel(id: $id, studentId: $studentId, instructorId: $instructorId, departmentId: $departmentId, slotDate: $slotDate, startTime: $startTime, endTime: $endTime, status: $status, topic: $topic, originalTopic: $originalTopic, zoomLink: $zoomLink, zoomMeetingId: $zoomMeetingId, rejectionReasonId: $rejectionReasonId, rejectionNote: $rejectionNote, cancelledBy: $cancelledBy, cancellationReasonId: $cancellationReasonId, cancellationNote: $cancellationNote, createdAt: $createdAt, updatedAt: $updatedAt, responseDeadline: $responseDeadline, approvedAt: $approvedAt, rejectedAt: $rejectedAt)';
}


}

/// @nodoc
abstract mixin class $AppointmentModelCopyWith<$Res>  {
  factory $AppointmentModelCopyWith(AppointmentModel value, $Res Function(AppointmentModel) _then) = _$AppointmentModelCopyWithImpl;
@useResult
$Res call({
 String id, String studentId, String instructorId, String departmentId, String slotDate, String startTime, String endTime, AppointmentStatus status, String? topic, String? originalTopic, String? zoomLink, String? zoomMeetingId, String? rejectionReasonId, String? rejectionNote, CancelledBy? cancelledBy, String? cancellationReasonId, String? cancellationNote,@TimestampConverter() DateTime? createdAt,@TimestampConverter() DateTime? updatedAt,@TimestampConverter() DateTime? responseDeadline,@TimestampConverter() DateTime? approvedAt,@TimestampConverter() DateTime? rejectedAt
});




}
/// @nodoc
class _$AppointmentModelCopyWithImpl<$Res>
    implements $AppointmentModelCopyWith<$Res> {
  _$AppointmentModelCopyWithImpl(this._self, this._then);

  final AppointmentModel _self;
  final $Res Function(AppointmentModel) _then;

/// Create a copy of AppointmentModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? studentId = null,Object? instructorId = null,Object? departmentId = null,Object? slotDate = null,Object? startTime = null,Object? endTime = null,Object? status = null,Object? topic = freezed,Object? originalTopic = freezed,Object? zoomLink = freezed,Object? zoomMeetingId = freezed,Object? rejectionReasonId = freezed,Object? rejectionNote = freezed,Object? cancelledBy = freezed,Object? cancellationReasonId = freezed,Object? cancellationNote = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? responseDeadline = freezed,Object? approvedAt = freezed,Object? rejectedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,instructorId: null == instructorId ? _self.instructorId : instructorId // ignore: cast_nullable_to_non_nullable
as String,departmentId: null == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as String,slotDate: null == slotDate ? _self.slotDate : slotDate // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppointmentStatus,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String?,originalTopic: freezed == originalTopic ? _self.originalTopic : originalTopic // ignore: cast_nullable_to_non_nullable
as String?,zoomLink: freezed == zoomLink ? _self.zoomLink : zoomLink // ignore: cast_nullable_to_non_nullable
as String?,zoomMeetingId: freezed == zoomMeetingId ? _self.zoomMeetingId : zoomMeetingId // ignore: cast_nullable_to_non_nullable
as String?,rejectionReasonId: freezed == rejectionReasonId ? _self.rejectionReasonId : rejectionReasonId // ignore: cast_nullable_to_non_nullable
as String?,rejectionNote: freezed == rejectionNote ? _self.rejectionNote : rejectionNote // ignore: cast_nullable_to_non_nullable
as String?,cancelledBy: freezed == cancelledBy ? _self.cancelledBy : cancelledBy // ignore: cast_nullable_to_non_nullable
as CancelledBy?,cancellationReasonId: freezed == cancellationReasonId ? _self.cancellationReasonId : cancellationReasonId // ignore: cast_nullable_to_non_nullable
as String?,cancellationNote: freezed == cancellationNote ? _self.cancellationNote : cancellationNote // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,responseDeadline: freezed == responseDeadline ? _self.responseDeadline : responseDeadline // ignore: cast_nullable_to_non_nullable
as DateTime?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectedAt: freezed == rejectedAt ? _self.rejectedAt : rejectedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppointmentModel].
extension AppointmentModelPatterns on AppointmentModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppointmentModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppointmentModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppointmentModel value)  $default,){
final _that = this;
switch (_that) {
case _AppointmentModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppointmentModel value)?  $default,){
final _that = this;
switch (_that) {
case _AppointmentModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String studentId,  String instructorId,  String departmentId,  String slotDate,  String startTime,  String endTime,  AppointmentStatus status,  String? topic,  String? originalTopic,  String? zoomLink,  String? zoomMeetingId,  String? rejectionReasonId,  String? rejectionNote,  CancelledBy? cancelledBy,  String? cancellationReasonId,  String? cancellationNote, @TimestampConverter()  DateTime? createdAt, @TimestampConverter()  DateTime? updatedAt, @TimestampConverter()  DateTime? responseDeadline, @TimestampConverter()  DateTime? approvedAt, @TimestampConverter()  DateTime? rejectedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppointmentModel() when $default != null:
return $default(_that.id,_that.studentId,_that.instructorId,_that.departmentId,_that.slotDate,_that.startTime,_that.endTime,_that.status,_that.topic,_that.originalTopic,_that.zoomLink,_that.zoomMeetingId,_that.rejectionReasonId,_that.rejectionNote,_that.cancelledBy,_that.cancellationReasonId,_that.cancellationNote,_that.createdAt,_that.updatedAt,_that.responseDeadline,_that.approvedAt,_that.rejectedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String studentId,  String instructorId,  String departmentId,  String slotDate,  String startTime,  String endTime,  AppointmentStatus status,  String? topic,  String? originalTopic,  String? zoomLink,  String? zoomMeetingId,  String? rejectionReasonId,  String? rejectionNote,  CancelledBy? cancelledBy,  String? cancellationReasonId,  String? cancellationNote, @TimestampConverter()  DateTime? createdAt, @TimestampConverter()  DateTime? updatedAt, @TimestampConverter()  DateTime? responseDeadline, @TimestampConverter()  DateTime? approvedAt, @TimestampConverter()  DateTime? rejectedAt)  $default,) {final _that = this;
switch (_that) {
case _AppointmentModel():
return $default(_that.id,_that.studentId,_that.instructorId,_that.departmentId,_that.slotDate,_that.startTime,_that.endTime,_that.status,_that.topic,_that.originalTopic,_that.zoomLink,_that.zoomMeetingId,_that.rejectionReasonId,_that.rejectionNote,_that.cancelledBy,_that.cancellationReasonId,_that.cancellationNote,_that.createdAt,_that.updatedAt,_that.responseDeadline,_that.approvedAt,_that.rejectedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String studentId,  String instructorId,  String departmentId,  String slotDate,  String startTime,  String endTime,  AppointmentStatus status,  String? topic,  String? originalTopic,  String? zoomLink,  String? zoomMeetingId,  String? rejectionReasonId,  String? rejectionNote,  CancelledBy? cancelledBy,  String? cancellationReasonId,  String? cancellationNote, @TimestampConverter()  DateTime? createdAt, @TimestampConverter()  DateTime? updatedAt, @TimestampConverter()  DateTime? responseDeadline, @TimestampConverter()  DateTime? approvedAt, @TimestampConverter()  DateTime? rejectedAt)?  $default,) {final _that = this;
switch (_that) {
case _AppointmentModel() when $default != null:
return $default(_that.id,_that.studentId,_that.instructorId,_that.departmentId,_that.slotDate,_that.startTime,_that.endTime,_that.status,_that.topic,_that.originalTopic,_that.zoomLink,_that.zoomMeetingId,_that.rejectionReasonId,_that.rejectionNote,_that.cancelledBy,_that.cancellationReasonId,_that.cancellationNote,_that.createdAt,_that.updatedAt,_that.responseDeadline,_that.approvedAt,_that.rejectedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppointmentModel extends AppointmentModel {
  const _AppointmentModel({required this.id, required this.studentId, required this.instructorId, required this.departmentId, required this.slotDate, required this.startTime, required this.endTime, required this.status, this.topic, this.originalTopic, this.zoomLink, this.zoomMeetingId, this.rejectionReasonId, this.rejectionNote, this.cancelledBy, this.cancellationReasonId, this.cancellationNote, @TimestampConverter() this.createdAt, @TimestampConverter() this.updatedAt, @TimestampConverter() this.responseDeadline, @TimestampConverter() this.approvedAt, @TimestampConverter() this.rejectedAt}): super._();
  factory _AppointmentModel.fromJson(Map<String, dynamic> json) => _$AppointmentModelFromJson(json);

@override final  String id;
@override final  String studentId;
@override final  String instructorId;
@override final  String departmentId;
@override final  String slotDate;
// DD.MM.YYYY
@override final  String startTime;
// HH:mm
@override final  String endTime;
// HH:mm
@override final  AppointmentStatus status;
@override final  String? topic;
@override final  String? originalTopic;
@override final  String? zoomLink;
@override final  String? zoomMeetingId;
@override final  String? rejectionReasonId;
@override final  String? rejectionNote;
@override final  CancelledBy? cancelledBy;
@override final  String? cancellationReasonId;
@override final  String? cancellationNote;
@override@TimestampConverter() final  DateTime? createdAt;
@override@TimestampConverter() final  DateTime? updatedAt;
@override@TimestampConverter() final  DateTime? responseDeadline;
@override@TimestampConverter() final  DateTime? approvedAt;
@override@TimestampConverter() final  DateTime? rejectedAt;

/// Create a copy of AppointmentModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentModelCopyWith<_AppointmentModel> get copyWith => __$AppointmentModelCopyWithImpl<_AppointmentModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppointmentModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppointmentModel&&(identical(other.id, id) || other.id == id)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.instructorId, instructorId) || other.instructorId == instructorId)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.slotDate, slotDate) || other.slotDate == slotDate)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.status, status) || other.status == status)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.originalTopic, originalTopic) || other.originalTopic == originalTopic)&&(identical(other.zoomLink, zoomLink) || other.zoomLink == zoomLink)&&(identical(other.zoomMeetingId, zoomMeetingId) || other.zoomMeetingId == zoomMeetingId)&&(identical(other.rejectionReasonId, rejectionReasonId) || other.rejectionReasonId == rejectionReasonId)&&(identical(other.rejectionNote, rejectionNote) || other.rejectionNote == rejectionNote)&&(identical(other.cancelledBy, cancelledBy) || other.cancelledBy == cancelledBy)&&(identical(other.cancellationReasonId, cancellationReasonId) || other.cancellationReasonId == cancellationReasonId)&&(identical(other.cancellationNote, cancellationNote) || other.cancellationNote == cancellationNote)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.responseDeadline, responseDeadline) || other.responseDeadline == responseDeadline)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.rejectedAt, rejectedAt) || other.rejectedAt == rejectedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,studentId,instructorId,departmentId,slotDate,startTime,endTime,status,topic,originalTopic,zoomLink,zoomMeetingId,rejectionReasonId,rejectionNote,cancelledBy,cancellationReasonId,cancellationNote,createdAt,updatedAt,responseDeadline,approvedAt,rejectedAt]);

@override
String toString() {
  return 'AppointmentModel(id: $id, studentId: $studentId, instructorId: $instructorId, departmentId: $departmentId, slotDate: $slotDate, startTime: $startTime, endTime: $endTime, status: $status, topic: $topic, originalTopic: $originalTopic, zoomLink: $zoomLink, zoomMeetingId: $zoomMeetingId, rejectionReasonId: $rejectionReasonId, rejectionNote: $rejectionNote, cancelledBy: $cancelledBy, cancellationReasonId: $cancellationReasonId, cancellationNote: $cancellationNote, createdAt: $createdAt, updatedAt: $updatedAt, responseDeadline: $responseDeadline, approvedAt: $approvedAt, rejectedAt: $rejectedAt)';
}


}

/// @nodoc
abstract mixin class _$AppointmentModelCopyWith<$Res> implements $AppointmentModelCopyWith<$Res> {
  factory _$AppointmentModelCopyWith(_AppointmentModel value, $Res Function(_AppointmentModel) _then) = __$AppointmentModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String studentId, String instructorId, String departmentId, String slotDate, String startTime, String endTime, AppointmentStatus status, String? topic, String? originalTopic, String? zoomLink, String? zoomMeetingId, String? rejectionReasonId, String? rejectionNote, CancelledBy? cancelledBy, String? cancellationReasonId, String? cancellationNote,@TimestampConverter() DateTime? createdAt,@TimestampConverter() DateTime? updatedAt,@TimestampConverter() DateTime? responseDeadline,@TimestampConverter() DateTime? approvedAt,@TimestampConverter() DateTime? rejectedAt
});




}
/// @nodoc
class __$AppointmentModelCopyWithImpl<$Res>
    implements _$AppointmentModelCopyWith<$Res> {
  __$AppointmentModelCopyWithImpl(this._self, this._then);

  final _AppointmentModel _self;
  final $Res Function(_AppointmentModel) _then;

/// Create a copy of AppointmentModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? studentId = null,Object? instructorId = null,Object? departmentId = null,Object? slotDate = null,Object? startTime = null,Object? endTime = null,Object? status = null,Object? topic = freezed,Object? originalTopic = freezed,Object? zoomLink = freezed,Object? zoomMeetingId = freezed,Object? rejectionReasonId = freezed,Object? rejectionNote = freezed,Object? cancelledBy = freezed,Object? cancellationReasonId = freezed,Object? cancellationNote = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? responseDeadline = freezed,Object? approvedAt = freezed,Object? rejectedAt = freezed,}) {
  return _then(_AppointmentModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,instructorId: null == instructorId ? _self.instructorId : instructorId // ignore: cast_nullable_to_non_nullable
as String,departmentId: null == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as String,slotDate: null == slotDate ? _self.slotDate : slotDate // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppointmentStatus,topic: freezed == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String?,originalTopic: freezed == originalTopic ? _self.originalTopic : originalTopic // ignore: cast_nullable_to_non_nullable
as String?,zoomLink: freezed == zoomLink ? _self.zoomLink : zoomLink // ignore: cast_nullable_to_non_nullable
as String?,zoomMeetingId: freezed == zoomMeetingId ? _self.zoomMeetingId : zoomMeetingId // ignore: cast_nullable_to_non_nullable
as String?,rejectionReasonId: freezed == rejectionReasonId ? _self.rejectionReasonId : rejectionReasonId // ignore: cast_nullable_to_non_nullable
as String?,rejectionNote: freezed == rejectionNote ? _self.rejectionNote : rejectionNote // ignore: cast_nullable_to_non_nullable
as String?,cancelledBy: freezed == cancelledBy ? _self.cancelledBy : cancelledBy // ignore: cast_nullable_to_non_nullable
as CancelledBy?,cancellationReasonId: freezed == cancellationReasonId ? _self.cancellationReasonId : cancellationReasonId // ignore: cast_nullable_to_non_nullable
as String?,cancellationNote: freezed == cancellationNote ? _self.cancellationNote : cancellationNote // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,responseDeadline: freezed == responseDeadline ? _self.responseDeadline : responseDeadline // ignore: cast_nullable_to_non_nullable
as DateTime?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectedAt: freezed == rejectedAt ? _self.rejectedAt : rejectedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
