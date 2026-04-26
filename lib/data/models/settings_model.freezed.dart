// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settings_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GlobalSettings {

 int get maxActiveAppointmentsPerInstructor; bool get deadlineEnabled; int get deadlineNearMinutes; int get deadlineMidMinutes; int get responseDeadlineHours;
/// Create a copy of GlobalSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GlobalSettingsCopyWith<GlobalSettings> get copyWith => _$GlobalSettingsCopyWithImpl<GlobalSettings>(this as GlobalSettings, _$identity);

  /// Serializes this GlobalSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GlobalSettings&&(identical(other.maxActiveAppointmentsPerInstructor, maxActiveAppointmentsPerInstructor) || other.maxActiveAppointmentsPerInstructor == maxActiveAppointmentsPerInstructor)&&(identical(other.deadlineEnabled, deadlineEnabled) || other.deadlineEnabled == deadlineEnabled)&&(identical(other.deadlineNearMinutes, deadlineNearMinutes) || other.deadlineNearMinutes == deadlineNearMinutes)&&(identical(other.deadlineMidMinutes, deadlineMidMinutes) || other.deadlineMidMinutes == deadlineMidMinutes)&&(identical(other.responseDeadlineHours, responseDeadlineHours) || other.responseDeadlineHours == responseDeadlineHours));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,maxActiveAppointmentsPerInstructor,deadlineEnabled,deadlineNearMinutes,deadlineMidMinutes,responseDeadlineHours);

@override
String toString() {
  return 'GlobalSettings(maxActiveAppointmentsPerInstructor: $maxActiveAppointmentsPerInstructor, deadlineEnabled: $deadlineEnabled, deadlineNearMinutes: $deadlineNearMinutes, deadlineMidMinutes: $deadlineMidMinutes, responseDeadlineHours: $responseDeadlineHours)';
}


}

/// @nodoc
abstract mixin class $GlobalSettingsCopyWith<$Res>  {
  factory $GlobalSettingsCopyWith(GlobalSettings value, $Res Function(GlobalSettings) _then) = _$GlobalSettingsCopyWithImpl;
@useResult
$Res call({
 int maxActiveAppointmentsPerInstructor, bool deadlineEnabled, int deadlineNearMinutes, int deadlineMidMinutes, int responseDeadlineHours
});




}
/// @nodoc
class _$GlobalSettingsCopyWithImpl<$Res>
    implements $GlobalSettingsCopyWith<$Res> {
  _$GlobalSettingsCopyWithImpl(this._self, this._then);

  final GlobalSettings _self;
  final $Res Function(GlobalSettings) _then;

/// Create a copy of GlobalSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maxActiveAppointmentsPerInstructor = null,Object? deadlineEnabled = null,Object? deadlineNearMinutes = null,Object? deadlineMidMinutes = null,Object? responseDeadlineHours = null,}) {
  return _then(_self.copyWith(
maxActiveAppointmentsPerInstructor: null == maxActiveAppointmentsPerInstructor ? _self.maxActiveAppointmentsPerInstructor : maxActiveAppointmentsPerInstructor // ignore: cast_nullable_to_non_nullable
as int,deadlineEnabled: null == deadlineEnabled ? _self.deadlineEnabled : deadlineEnabled // ignore: cast_nullable_to_non_nullable
as bool,deadlineNearMinutes: null == deadlineNearMinutes ? _self.deadlineNearMinutes : deadlineNearMinutes // ignore: cast_nullable_to_non_nullable
as int,deadlineMidMinutes: null == deadlineMidMinutes ? _self.deadlineMidMinutes : deadlineMidMinutes // ignore: cast_nullable_to_non_nullable
as int,responseDeadlineHours: null == responseDeadlineHours ? _self.responseDeadlineHours : responseDeadlineHours // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [GlobalSettings].
extension GlobalSettingsPatterns on GlobalSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GlobalSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GlobalSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GlobalSettings value)  $default,){
final _that = this;
switch (_that) {
case _GlobalSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GlobalSettings value)?  $default,){
final _that = this;
switch (_that) {
case _GlobalSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int maxActiveAppointmentsPerInstructor,  bool deadlineEnabled,  int deadlineNearMinutes,  int deadlineMidMinutes,  int responseDeadlineHours)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GlobalSettings() when $default != null:
return $default(_that.maxActiveAppointmentsPerInstructor,_that.deadlineEnabled,_that.deadlineNearMinutes,_that.deadlineMidMinutes,_that.responseDeadlineHours);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int maxActiveAppointmentsPerInstructor,  bool deadlineEnabled,  int deadlineNearMinutes,  int deadlineMidMinutes,  int responseDeadlineHours)  $default,) {final _that = this;
switch (_that) {
case _GlobalSettings():
return $default(_that.maxActiveAppointmentsPerInstructor,_that.deadlineEnabled,_that.deadlineNearMinutes,_that.deadlineMidMinutes,_that.responseDeadlineHours);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int maxActiveAppointmentsPerInstructor,  bool deadlineEnabled,  int deadlineNearMinutes,  int deadlineMidMinutes,  int responseDeadlineHours)?  $default,) {final _that = this;
switch (_that) {
case _GlobalSettings() when $default != null:
return $default(_that.maxActiveAppointmentsPerInstructor,_that.deadlineEnabled,_that.deadlineNearMinutes,_that.deadlineMidMinutes,_that.responseDeadlineHours);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GlobalSettings implements GlobalSettings {
  const _GlobalSettings({this.maxActiveAppointmentsPerInstructor = AppConstants.defaultMaxActiveAppointments, this.deadlineEnabled = true, this.deadlineNearMinutes = 30, this.deadlineMidMinutes = 60, this.responseDeadlineHours = AppConstants.defaultResponseDeadlineHours});
  factory _GlobalSettings.fromJson(Map<String, dynamic> json) => _$GlobalSettingsFromJson(json);

@override@JsonKey() final  int maxActiveAppointmentsPerInstructor;
@override@JsonKey() final  bool deadlineEnabled;
@override@JsonKey() final  int deadlineNearMinutes;
@override@JsonKey() final  int deadlineMidMinutes;
@override@JsonKey() final  int responseDeadlineHours;

/// Create a copy of GlobalSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GlobalSettingsCopyWith<_GlobalSettings> get copyWith => __$GlobalSettingsCopyWithImpl<_GlobalSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GlobalSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GlobalSettings&&(identical(other.maxActiveAppointmentsPerInstructor, maxActiveAppointmentsPerInstructor) || other.maxActiveAppointmentsPerInstructor == maxActiveAppointmentsPerInstructor)&&(identical(other.deadlineEnabled, deadlineEnabled) || other.deadlineEnabled == deadlineEnabled)&&(identical(other.deadlineNearMinutes, deadlineNearMinutes) || other.deadlineNearMinutes == deadlineNearMinutes)&&(identical(other.deadlineMidMinutes, deadlineMidMinutes) || other.deadlineMidMinutes == deadlineMidMinutes)&&(identical(other.responseDeadlineHours, responseDeadlineHours) || other.responseDeadlineHours == responseDeadlineHours));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,maxActiveAppointmentsPerInstructor,deadlineEnabled,deadlineNearMinutes,deadlineMidMinutes,responseDeadlineHours);

@override
String toString() {
  return 'GlobalSettings(maxActiveAppointmentsPerInstructor: $maxActiveAppointmentsPerInstructor, deadlineEnabled: $deadlineEnabled, deadlineNearMinutes: $deadlineNearMinutes, deadlineMidMinutes: $deadlineMidMinutes, responseDeadlineHours: $responseDeadlineHours)';
}


}

/// @nodoc
abstract mixin class _$GlobalSettingsCopyWith<$Res> implements $GlobalSettingsCopyWith<$Res> {
  factory _$GlobalSettingsCopyWith(_GlobalSettings value, $Res Function(_GlobalSettings) _then) = __$GlobalSettingsCopyWithImpl;
@override @useResult
$Res call({
 int maxActiveAppointmentsPerInstructor, bool deadlineEnabled, int deadlineNearMinutes, int deadlineMidMinutes, int responseDeadlineHours
});




}
/// @nodoc
class __$GlobalSettingsCopyWithImpl<$Res>
    implements _$GlobalSettingsCopyWith<$Res> {
  __$GlobalSettingsCopyWithImpl(this._self, this._then);

  final _GlobalSettings _self;
  final $Res Function(_GlobalSettings) _then;

/// Create a copy of GlobalSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maxActiveAppointmentsPerInstructor = null,Object? deadlineEnabled = null,Object? deadlineNearMinutes = null,Object? deadlineMidMinutes = null,Object? responseDeadlineHours = null,}) {
  return _then(_GlobalSettings(
maxActiveAppointmentsPerInstructor: null == maxActiveAppointmentsPerInstructor ? _self.maxActiveAppointmentsPerInstructor : maxActiveAppointmentsPerInstructor // ignore: cast_nullable_to_non_nullable
as int,deadlineEnabled: null == deadlineEnabled ? _self.deadlineEnabled : deadlineEnabled // ignore: cast_nullable_to_non_nullable
as bool,deadlineNearMinutes: null == deadlineNearMinutes ? _self.deadlineNearMinutes : deadlineNearMinutes // ignore: cast_nullable_to_non_nullable
as int,deadlineMidMinutes: null == deadlineMidMinutes ? _self.deadlineMidMinutes : deadlineMidMinutes // ignore: cast_nullable_to_non_nullable
as int,responseDeadlineHours: null == responseDeadlineHours ? _self.responseDeadlineHours : responseDeadlineHours // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
