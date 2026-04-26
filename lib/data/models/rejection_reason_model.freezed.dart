// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rejection_reason_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RejectionReasonModel {

 String get id; LocalizedString get label; RejectionReasonType get type; String get createdBy;
/// Create a copy of RejectionReasonModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RejectionReasonModelCopyWith<RejectionReasonModel> get copyWith => _$RejectionReasonModelCopyWithImpl<RejectionReasonModel>(this as RejectionReasonModel, _$identity);

  /// Serializes this RejectionReasonModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RejectionReasonModel&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.type, type) || other.type == type)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,label,type,createdBy);

@override
String toString() {
  return 'RejectionReasonModel(id: $id, label: $label, type: $type, createdBy: $createdBy)';
}


}

/// @nodoc
abstract mixin class $RejectionReasonModelCopyWith<$Res>  {
  factory $RejectionReasonModelCopyWith(RejectionReasonModel value, $Res Function(RejectionReasonModel) _then) = _$RejectionReasonModelCopyWithImpl;
@useResult
$Res call({
 String id, LocalizedString label, RejectionReasonType type, String createdBy
});


$LocalizedStringCopyWith<$Res> get label;

}
/// @nodoc
class _$RejectionReasonModelCopyWithImpl<$Res>
    implements $RejectionReasonModelCopyWith<$Res> {
  _$RejectionReasonModelCopyWithImpl(this._self, this._then);

  final RejectionReasonModel _self;
  final $Res Function(RejectionReasonModel) _then;

/// Create a copy of RejectionReasonModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,Object? type = null,Object? createdBy = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as LocalizedString,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as RejectionReasonType,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of RejectionReasonModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedStringCopyWith<$Res> get label {
  
  return $LocalizedStringCopyWith<$Res>(_self.label, (value) {
    return _then(_self.copyWith(label: value));
  });
}
}


/// Adds pattern-matching-related methods to [RejectionReasonModel].
extension RejectionReasonModelPatterns on RejectionReasonModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RejectionReasonModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RejectionReasonModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RejectionReasonModel value)  $default,){
final _that = this;
switch (_that) {
case _RejectionReasonModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RejectionReasonModel value)?  $default,){
final _that = this;
switch (_that) {
case _RejectionReasonModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  LocalizedString label,  RejectionReasonType type,  String createdBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RejectionReasonModel() when $default != null:
return $default(_that.id,_that.label,_that.type,_that.createdBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  LocalizedString label,  RejectionReasonType type,  String createdBy)  $default,) {final _that = this;
switch (_that) {
case _RejectionReasonModel():
return $default(_that.id,_that.label,_that.type,_that.createdBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  LocalizedString label,  RejectionReasonType type,  String createdBy)?  $default,) {final _that = this;
switch (_that) {
case _RejectionReasonModel() when $default != null:
return $default(_that.id,_that.label,_that.type,_that.createdBy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RejectionReasonModel extends RejectionReasonModel {
  const _RejectionReasonModel({required this.id, required this.label, required this.type, required this.createdBy}): super._();
  factory _RejectionReasonModel.fromJson(Map<String, dynamic> json) => _$RejectionReasonModelFromJson(json);

@override final  String id;
@override final  LocalizedString label;
@override final  RejectionReasonType type;
@override final  String createdBy;

/// Create a copy of RejectionReasonModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RejectionReasonModelCopyWith<_RejectionReasonModel> get copyWith => __$RejectionReasonModelCopyWithImpl<_RejectionReasonModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RejectionReasonModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RejectionReasonModel&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.type, type) || other.type == type)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,label,type,createdBy);

@override
String toString() {
  return 'RejectionReasonModel(id: $id, label: $label, type: $type, createdBy: $createdBy)';
}


}

/// @nodoc
abstract mixin class _$RejectionReasonModelCopyWith<$Res> implements $RejectionReasonModelCopyWith<$Res> {
  factory _$RejectionReasonModelCopyWith(_RejectionReasonModel value, $Res Function(_RejectionReasonModel) _then) = __$RejectionReasonModelCopyWithImpl;
@override @useResult
$Res call({
 String id, LocalizedString label, RejectionReasonType type, String createdBy
});


@override $LocalizedStringCopyWith<$Res> get label;

}
/// @nodoc
class __$RejectionReasonModelCopyWithImpl<$Res>
    implements _$RejectionReasonModelCopyWith<$Res> {
  __$RejectionReasonModelCopyWithImpl(this._self, this._then);

  final _RejectionReasonModel _self;
  final $Res Function(_RejectionReasonModel) _then;

/// Create a copy of RejectionReasonModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,Object? type = null,Object? createdBy = null,}) {
  return _then(_RejectionReasonModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as LocalizedString,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as RejectionReasonType,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of RejectionReasonModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedStringCopyWith<$Res> get label {
  
  return $LocalizedStringCopyWith<$Res>(_self.label, (value) {
    return _then(_self.copyWith(label: value));
  });
}
}

// dart format on
