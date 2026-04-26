// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'instructor_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WeeklySlot {

 int get dayOfWeek;// 1=Mon, 7=Sun
 String get startTime;// HH:mm
 String get endTime;
/// Create a copy of WeeklySlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeeklySlotCopyWith<WeeklySlot> get copyWith => _$WeeklySlotCopyWithImpl<WeeklySlot>(this as WeeklySlot, _$identity);

  /// Serializes this WeeklySlot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeeklySlot&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,dayOfWeek,startTime,endTime);

@override
String toString() {
  return 'WeeklySlot(dayOfWeek: $dayOfWeek, startTime: $startTime, endTime: $endTime)';
}


}

/// @nodoc
abstract mixin class $WeeklySlotCopyWith<$Res>  {
  factory $WeeklySlotCopyWith(WeeklySlot value, $Res Function(WeeklySlot) _then) = _$WeeklySlotCopyWithImpl;
@useResult
$Res call({
 int dayOfWeek, String startTime, String endTime
});




}
/// @nodoc
class _$WeeklySlotCopyWithImpl<$Res>
    implements $WeeklySlotCopyWith<$Res> {
  _$WeeklySlotCopyWithImpl(this._self, this._then);

  final WeeklySlot _self;
  final $Res Function(WeeklySlot) _then;

/// Create a copy of WeeklySlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dayOfWeek = null,Object? startTime = null,Object? endTime = null,}) {
  return _then(_self.copyWith(
dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WeeklySlot].
extension WeeklySlotPatterns on WeeklySlot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeeklySlot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeeklySlot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeeklySlot value)  $default,){
final _that = this;
switch (_that) {
case _WeeklySlot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeeklySlot value)?  $default,){
final _that = this;
switch (_that) {
case _WeeklySlot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int dayOfWeek,  String startTime,  String endTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeeklySlot() when $default != null:
return $default(_that.dayOfWeek,_that.startTime,_that.endTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int dayOfWeek,  String startTime,  String endTime)  $default,) {final _that = this;
switch (_that) {
case _WeeklySlot():
return $default(_that.dayOfWeek,_that.startTime,_that.endTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int dayOfWeek,  String startTime,  String endTime)?  $default,) {final _that = this;
switch (_that) {
case _WeeklySlot() when $default != null:
return $default(_that.dayOfWeek,_that.startTime,_that.endTime);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WeeklySlot implements WeeklySlot {
  const _WeeklySlot({required this.dayOfWeek, required this.startTime, required this.endTime});
  factory _WeeklySlot.fromJson(Map<String, dynamic> json) => _$WeeklySlotFromJson(json);

@override final  int dayOfWeek;
// 1=Mon, 7=Sun
@override final  String startTime;
// HH:mm
@override final  String endTime;

/// Create a copy of WeeklySlot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeeklySlotCopyWith<_WeeklySlot> get copyWith => __$WeeklySlotCopyWithImpl<_WeeklySlot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WeeklySlotToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeeklySlot&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,dayOfWeek,startTime,endTime);

@override
String toString() {
  return 'WeeklySlot(dayOfWeek: $dayOfWeek, startTime: $startTime, endTime: $endTime)';
}


}

/// @nodoc
abstract mixin class _$WeeklySlotCopyWith<$Res> implements $WeeklySlotCopyWith<$Res> {
  factory _$WeeklySlotCopyWith(_WeeklySlot value, $Res Function(_WeeklySlot) _then) = __$WeeklySlotCopyWithImpl;
@override @useResult
$Res call({
 int dayOfWeek, String startTime, String endTime
});




}
/// @nodoc
class __$WeeklySlotCopyWithImpl<$Res>
    implements _$WeeklySlotCopyWith<$Res> {
  __$WeeklySlotCopyWithImpl(this._self, this._then);

  final _WeeklySlot _self;
  final $Res Function(_WeeklySlot) _then;

/// Create a copy of WeeklySlot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dayOfWeek = null,Object? startTime = null,Object? endTime = null,}) {
  return _then(_WeeklySlot(
dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$BlockedSlot {

// Optional display name (e.g. "Kurban Bayramı")
@JsonKey(includeIfNull: false) String? get name;// Start date "dd.MM.yyyy". Null for weekly recurring.
@JsonKey(includeIfNull: false) String? get date;// End date for date-range blocks. When set, covers date..endDate inclusive.
@JsonKey(includeIfNull: false) String? get endDate;// Weekly recurring days: 1=Mon, 7=Sun. Empty for date-specific.
 List<int> get daysOfWeek;// Null = entire day blocked. Non-null = partial time range (HH:mm).
@JsonKey(includeIfNull: false) String? get startTime;@JsonKey(includeIfNull: false) String? get endTime;
/// Create a copy of BlockedSlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockedSlotCopyWith<BlockedSlot> get copyWith => _$BlockedSlotCopyWithImpl<BlockedSlot>(this as BlockedSlot, _$identity);

  /// Serializes this BlockedSlot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedSlot&&(identical(other.name, name) || other.name == name)&&(identical(other.date, date) || other.date == date)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&const DeepCollectionEquality().equals(other.daysOfWeek, daysOfWeek)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,date,endDate,const DeepCollectionEquality().hash(daysOfWeek),startTime,endTime);

@override
String toString() {
  return 'BlockedSlot(name: $name, date: $date, endDate: $endDate, daysOfWeek: $daysOfWeek, startTime: $startTime, endTime: $endTime)';
}


}

/// @nodoc
abstract mixin class $BlockedSlotCopyWith<$Res>  {
  factory $BlockedSlotCopyWith(BlockedSlot value, $Res Function(BlockedSlot) _then) = _$BlockedSlotCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeIfNull: false) String? name,@JsonKey(includeIfNull: false) String? date,@JsonKey(includeIfNull: false) String? endDate, List<int> daysOfWeek,@JsonKey(includeIfNull: false) String? startTime,@JsonKey(includeIfNull: false) String? endTime
});




}
/// @nodoc
class _$BlockedSlotCopyWithImpl<$Res>
    implements $BlockedSlotCopyWith<$Res> {
  _$BlockedSlotCopyWithImpl(this._self, this._then);

  final BlockedSlot _self;
  final $Res Function(BlockedSlot) _then;

/// Create a copy of BlockedSlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? date = freezed,Object? endDate = freezed,Object? daysOfWeek = null,Object? startTime = freezed,Object? endTime = freezed,}) {
  return _then(_self.copyWith(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,daysOfWeek: null == daysOfWeek ? _self.daysOfWeek : daysOfWeek // ignore: cast_nullable_to_non_nullable
as List<int>,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BlockedSlot].
extension BlockedSlotPatterns on BlockedSlot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BlockedSlot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BlockedSlot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BlockedSlot value)  $default,){
final _that = this;
switch (_that) {
case _BlockedSlot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BlockedSlot value)?  $default,){
final _that = this;
switch (_that) {
case _BlockedSlot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeIfNull: false)  String? name, @JsonKey(includeIfNull: false)  String? date, @JsonKey(includeIfNull: false)  String? endDate,  List<int> daysOfWeek, @JsonKey(includeIfNull: false)  String? startTime, @JsonKey(includeIfNull: false)  String? endTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BlockedSlot() when $default != null:
return $default(_that.name,_that.date,_that.endDate,_that.daysOfWeek,_that.startTime,_that.endTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeIfNull: false)  String? name, @JsonKey(includeIfNull: false)  String? date, @JsonKey(includeIfNull: false)  String? endDate,  List<int> daysOfWeek, @JsonKey(includeIfNull: false)  String? startTime, @JsonKey(includeIfNull: false)  String? endTime)  $default,) {final _that = this;
switch (_that) {
case _BlockedSlot():
return $default(_that.name,_that.date,_that.endDate,_that.daysOfWeek,_that.startTime,_that.endTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeIfNull: false)  String? name, @JsonKey(includeIfNull: false)  String? date, @JsonKey(includeIfNull: false)  String? endDate,  List<int> daysOfWeek, @JsonKey(includeIfNull: false)  String? startTime, @JsonKey(includeIfNull: false)  String? endTime)?  $default,) {final _that = this;
switch (_that) {
case _BlockedSlot() when $default != null:
return $default(_that.name,_that.date,_that.endDate,_that.daysOfWeek,_that.startTime,_that.endTime);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BlockedSlot implements BlockedSlot {
  const _BlockedSlot({@JsonKey(includeIfNull: false) this.name, @JsonKey(includeIfNull: false) this.date, @JsonKey(includeIfNull: false) this.endDate, final  List<int> daysOfWeek = const [], @JsonKey(includeIfNull: false) this.startTime, @JsonKey(includeIfNull: false) this.endTime}): _daysOfWeek = daysOfWeek;
  factory _BlockedSlot.fromJson(Map<String, dynamic> json) => _$BlockedSlotFromJson(json);

// Optional display name (e.g. "Kurban Bayramı")
@override@JsonKey(includeIfNull: false) final  String? name;
// Start date "dd.MM.yyyy". Null for weekly recurring.
@override@JsonKey(includeIfNull: false) final  String? date;
// End date for date-range blocks. When set, covers date..endDate inclusive.
@override@JsonKey(includeIfNull: false) final  String? endDate;
// Weekly recurring days: 1=Mon, 7=Sun. Empty for date-specific.
 final  List<int> _daysOfWeek;
// Weekly recurring days: 1=Mon, 7=Sun. Empty for date-specific.
@override@JsonKey() List<int> get daysOfWeek {
  if (_daysOfWeek is EqualUnmodifiableListView) return _daysOfWeek;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_daysOfWeek);
}

// Null = entire day blocked. Non-null = partial time range (HH:mm).
@override@JsonKey(includeIfNull: false) final  String? startTime;
@override@JsonKey(includeIfNull: false) final  String? endTime;

/// Create a copy of BlockedSlot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BlockedSlotCopyWith<_BlockedSlot> get copyWith => __$BlockedSlotCopyWithImpl<_BlockedSlot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BlockedSlotToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BlockedSlot&&(identical(other.name, name) || other.name == name)&&(identical(other.date, date) || other.date == date)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&const DeepCollectionEquality().equals(other._daysOfWeek, _daysOfWeek)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,date,endDate,const DeepCollectionEquality().hash(_daysOfWeek),startTime,endTime);

@override
String toString() {
  return 'BlockedSlot(name: $name, date: $date, endDate: $endDate, daysOfWeek: $daysOfWeek, startTime: $startTime, endTime: $endTime)';
}


}

/// @nodoc
abstract mixin class _$BlockedSlotCopyWith<$Res> implements $BlockedSlotCopyWith<$Res> {
  factory _$BlockedSlotCopyWith(_BlockedSlot value, $Res Function(_BlockedSlot) _then) = __$BlockedSlotCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeIfNull: false) String? name,@JsonKey(includeIfNull: false) String? date,@JsonKey(includeIfNull: false) String? endDate, List<int> daysOfWeek,@JsonKey(includeIfNull: false) String? startTime,@JsonKey(includeIfNull: false) String? endTime
});




}
/// @nodoc
class __$BlockedSlotCopyWithImpl<$Res>
    implements _$BlockedSlotCopyWith<$Res> {
  __$BlockedSlotCopyWithImpl(this._self, this._then);

  final _BlockedSlot _self;
  final $Res Function(_BlockedSlot) _then;

/// Create a copy of BlockedSlot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? date = freezed,Object? endDate = freezed,Object? daysOfWeek = null,Object? startTime = freezed,Object? endTime = freezed,}) {
  return _then(_BlockedSlot(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String?,daysOfWeek: null == daysOfWeek ? _self._daysOfWeek : daysOfWeek // ignore: cast_nullable_to_non_nullable
as List<int>,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$WorkingHours {

 String get start; String get end;
/// Create a copy of WorkingHours
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkingHoursCopyWith<WorkingHours> get copyWith => _$WorkingHoursCopyWithImpl<WorkingHours>(this as WorkingHours, _$identity);

  /// Serializes this WorkingHours to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkingHours&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,start,end);

@override
String toString() {
  return 'WorkingHours(start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class $WorkingHoursCopyWith<$Res>  {
  factory $WorkingHoursCopyWith(WorkingHours value, $Res Function(WorkingHours) _then) = _$WorkingHoursCopyWithImpl;
@useResult
$Res call({
 String start, String end
});




}
/// @nodoc
class _$WorkingHoursCopyWithImpl<$Res>
    implements $WorkingHoursCopyWith<$Res> {
  _$WorkingHoursCopyWithImpl(this._self, this._then);

  final WorkingHours _self;
  final $Res Function(WorkingHours) _then;

/// Create a copy of WorkingHours
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? end = null,}) {
  return _then(_self.copyWith(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkingHours].
extension WorkingHoursPatterns on WorkingHours {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkingHours value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkingHours() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkingHours value)  $default,){
final _that = this;
switch (_that) {
case _WorkingHours():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkingHours value)?  $default,){
final _that = this;
switch (_that) {
case _WorkingHours() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String start,  String end)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkingHours() when $default != null:
return $default(_that.start,_that.end);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String start,  String end)  $default,) {final _that = this;
switch (_that) {
case _WorkingHours():
return $default(_that.start,_that.end);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String start,  String end)?  $default,) {final _that = this;
switch (_that) {
case _WorkingHours() when $default != null:
return $default(_that.start,_that.end);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkingHours implements WorkingHours {
  const _WorkingHours({this.start = '09:00', this.end = '17:00'});
  factory _WorkingHours.fromJson(Map<String, dynamic> json) => _$WorkingHoursFromJson(json);

@override@JsonKey() final  String start;
@override@JsonKey() final  String end;

/// Create a copy of WorkingHours
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkingHoursCopyWith<_WorkingHours> get copyWith => __$WorkingHoursCopyWithImpl<_WorkingHours>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkingHoursToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkingHours&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,start,end);

@override
String toString() {
  return 'WorkingHours(start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class _$WorkingHoursCopyWith<$Res> implements $WorkingHoursCopyWith<$Res> {
  factory _$WorkingHoursCopyWith(_WorkingHours value, $Res Function(_WorkingHours) _then) = __$WorkingHoursCopyWithImpl;
@override @useResult
$Res call({
 String start, String end
});




}
/// @nodoc
class __$WorkingHoursCopyWithImpl<$Res>
    implements _$WorkingHoursCopyWith<$Res> {
  __$WorkingHoursCopyWithImpl(this._self, this._then);

  final _WorkingHours _self;
  final $Res Function(_WorkingHours) _then;

/// Create a copy of WorkingHours
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? end = null,}) {
  return _then(_WorkingHours(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$InstructorModel {

 String get uid; String get title; String? get departmentId; List<WeeklySlot> get weeklySlots; List<String> get blockedDates; List<BlockedSlot> get blockedSlots; WorkingHours get workingHours;
/// Create a copy of InstructorModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstructorModelCopyWith<InstructorModel> get copyWith => _$InstructorModelCopyWithImpl<InstructorModel>(this as InstructorModel, _$identity);

  /// Serializes this InstructorModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InstructorModel&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.title, title) || other.title == title)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&const DeepCollectionEquality().equals(other.weeklySlots, weeklySlots)&&const DeepCollectionEquality().equals(other.blockedDates, blockedDates)&&const DeepCollectionEquality().equals(other.blockedSlots, blockedSlots)&&(identical(other.workingHours, workingHours) || other.workingHours == workingHours));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,uid,title,departmentId,const DeepCollectionEquality().hash(weeklySlots),const DeepCollectionEquality().hash(blockedDates),const DeepCollectionEquality().hash(blockedSlots),workingHours);

@override
String toString() {
  return 'InstructorModel(uid: $uid, title: $title, departmentId: $departmentId, weeklySlots: $weeklySlots, blockedDates: $blockedDates, blockedSlots: $blockedSlots, workingHours: $workingHours)';
}


}

/// @nodoc
abstract mixin class $InstructorModelCopyWith<$Res>  {
  factory $InstructorModelCopyWith(InstructorModel value, $Res Function(InstructorModel) _then) = _$InstructorModelCopyWithImpl;
@useResult
$Res call({
 String uid, String title, String? departmentId, List<WeeklySlot> weeklySlots, List<String> blockedDates, List<BlockedSlot> blockedSlots, WorkingHours workingHours
});


$WorkingHoursCopyWith<$Res> get workingHours;

}
/// @nodoc
class _$InstructorModelCopyWithImpl<$Res>
    implements $InstructorModelCopyWith<$Res> {
  _$InstructorModelCopyWithImpl(this._self, this._then);

  final InstructorModel _self;
  final $Res Function(InstructorModel) _then;

/// Create a copy of InstructorModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? title = null,Object? departmentId = freezed,Object? weeklySlots = null,Object? blockedDates = null,Object? blockedSlots = null,Object? workingHours = null,}) {
  return _then(_self.copyWith(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,departmentId: freezed == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as String?,weeklySlots: null == weeklySlots ? _self.weeklySlots : weeklySlots // ignore: cast_nullable_to_non_nullable
as List<WeeklySlot>,blockedDates: null == blockedDates ? _self.blockedDates : blockedDates // ignore: cast_nullable_to_non_nullable
as List<String>,blockedSlots: null == blockedSlots ? _self.blockedSlots : blockedSlots // ignore: cast_nullable_to_non_nullable
as List<BlockedSlot>,workingHours: null == workingHours ? _self.workingHours : workingHours // ignore: cast_nullable_to_non_nullable
as WorkingHours,
  ));
}
/// Create a copy of InstructorModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkingHoursCopyWith<$Res> get workingHours {
  
  return $WorkingHoursCopyWith<$Res>(_self.workingHours, (value) {
    return _then(_self.copyWith(workingHours: value));
  });
}
}


/// Adds pattern-matching-related methods to [InstructorModel].
extension InstructorModelPatterns on InstructorModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InstructorModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InstructorModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InstructorModel value)  $default,){
final _that = this;
switch (_that) {
case _InstructorModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InstructorModel value)?  $default,){
final _that = this;
switch (_that) {
case _InstructorModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String title,  String? departmentId,  List<WeeklySlot> weeklySlots,  List<String> blockedDates,  List<BlockedSlot> blockedSlots,  WorkingHours workingHours)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InstructorModel() when $default != null:
return $default(_that.uid,_that.title,_that.departmentId,_that.weeklySlots,_that.blockedDates,_that.blockedSlots,_that.workingHours);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String title,  String? departmentId,  List<WeeklySlot> weeklySlots,  List<String> blockedDates,  List<BlockedSlot> blockedSlots,  WorkingHours workingHours)  $default,) {final _that = this;
switch (_that) {
case _InstructorModel():
return $default(_that.uid,_that.title,_that.departmentId,_that.weeklySlots,_that.blockedDates,_that.blockedSlots,_that.workingHours);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String title,  String? departmentId,  List<WeeklySlot> weeklySlots,  List<String> blockedDates,  List<BlockedSlot> blockedSlots,  WorkingHours workingHours)?  $default,) {final _that = this;
switch (_that) {
case _InstructorModel() when $default != null:
return $default(_that.uid,_that.title,_that.departmentId,_that.weeklySlots,_that.blockedDates,_that.blockedSlots,_that.workingHours);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InstructorModel extends InstructorModel {
  const _InstructorModel({required this.uid, required this.title, this.departmentId, final  List<WeeklySlot> weeklySlots = const [], final  List<String> blockedDates = const [], final  List<BlockedSlot> blockedSlots = const [], this.workingHours = const WorkingHours()}): _weeklySlots = weeklySlots,_blockedDates = blockedDates,_blockedSlots = blockedSlots,super._();
  factory _InstructorModel.fromJson(Map<String, dynamic> json) => _$InstructorModelFromJson(json);

@override final  String uid;
@override final  String title;
@override final  String? departmentId;
 final  List<WeeklySlot> _weeklySlots;
@override@JsonKey() List<WeeklySlot> get weeklySlots {
  if (_weeklySlots is EqualUnmodifiableListView) return _weeklySlots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weeklySlots);
}

 final  List<String> _blockedDates;
@override@JsonKey() List<String> get blockedDates {
  if (_blockedDates is EqualUnmodifiableListView) return _blockedDates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blockedDates);
}

 final  List<BlockedSlot> _blockedSlots;
@override@JsonKey() List<BlockedSlot> get blockedSlots {
  if (_blockedSlots is EqualUnmodifiableListView) return _blockedSlots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blockedSlots);
}

@override@JsonKey() final  WorkingHours workingHours;

/// Create a copy of InstructorModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InstructorModelCopyWith<_InstructorModel> get copyWith => __$InstructorModelCopyWithImpl<_InstructorModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InstructorModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _InstructorModel&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.title, title) || other.title == title)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&const DeepCollectionEquality().equals(other._weeklySlots, _weeklySlots)&&const DeepCollectionEquality().equals(other._blockedDates, _blockedDates)&&const DeepCollectionEquality().equals(other._blockedSlots, _blockedSlots)&&(identical(other.workingHours, workingHours) || other.workingHours == workingHours));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,uid,title,departmentId,const DeepCollectionEquality().hash(_weeklySlots),const DeepCollectionEquality().hash(_blockedDates),const DeepCollectionEquality().hash(_blockedSlots),workingHours);

@override
String toString() {
  return 'InstructorModel(uid: $uid, title: $title, departmentId: $departmentId, weeklySlots: $weeklySlots, blockedDates: $blockedDates, blockedSlots: $blockedSlots, workingHours: $workingHours)';
}


}

/// @nodoc
abstract mixin class _$InstructorModelCopyWith<$Res> implements $InstructorModelCopyWith<$Res> {
  factory _$InstructorModelCopyWith(_InstructorModel value, $Res Function(_InstructorModel) _then) = __$InstructorModelCopyWithImpl;
@override @useResult
$Res call({
 String uid, String title, String? departmentId, List<WeeklySlot> weeklySlots, List<String> blockedDates, List<BlockedSlot> blockedSlots, WorkingHours workingHours
});


@override $WorkingHoursCopyWith<$Res> get workingHours;

}
/// @nodoc
class __$InstructorModelCopyWithImpl<$Res>
    implements _$InstructorModelCopyWith<$Res> {
  __$InstructorModelCopyWithImpl(this._self, this._then);

  final _InstructorModel _self;
  final $Res Function(_InstructorModel) _then;

/// Create a copy of InstructorModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? title = null,Object? departmentId = freezed,Object? weeklySlots = null,Object? blockedDates = null,Object? blockedSlots = null,Object? workingHours = null,}) {
  return _then(_InstructorModel(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,departmentId: freezed == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as String?,weeklySlots: null == weeklySlots ? _self._weeklySlots : weeklySlots // ignore: cast_nullable_to_non_nullable
as List<WeeklySlot>,blockedDates: null == blockedDates ? _self._blockedDates : blockedDates // ignore: cast_nullable_to_non_nullable
as List<String>,blockedSlots: null == blockedSlots ? _self._blockedSlots : blockedSlots // ignore: cast_nullable_to_non_nullable
as List<BlockedSlot>,workingHours: null == workingHours ? _self.workingHours : workingHours // ignore: cast_nullable_to_non_nullable
as WorkingHours,
  ));
}

/// Create a copy of InstructorModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkingHoursCopyWith<$Res> get workingHours {
  
  return $WorkingHoursCopyWith<$Res>(_self.workingHours, (value) {
    return _then(_self.copyWith(workingHours: value));
  });
}
}

// dart format on
