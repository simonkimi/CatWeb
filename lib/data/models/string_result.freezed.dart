// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'string_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StringResult implements DiagnosticableTreeMixin {

 String get rawValue; String? get displayValue;
/// Create a copy of StringResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StringResultCopyWith<StringResult> get copyWith => _$StringResultCopyWithImpl<StringResult>(this as StringResult, _$identity);

  /// Serializes this StringResult to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as StringResult;
  properties
    ..add(DiagnosticsProperty('type', 'StringResult'))
    ..add(DiagnosticsProperty('rawValue', _this.rawValue))..add(DiagnosticsProperty('displayValue', _this.displayValue));
}

@override
bool operator ==(Object other) {
  final _this = this as StringResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StringResult&&(identical(other.rawValue, _this.rawValue) || other.rawValue == _this.rawValue)&&(identical(other.displayValue, _this.displayValue) || other.displayValue == _this.displayValue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StringResult;
  return Object.hash(runtimeType,_this.rawValue,_this.displayValue);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as StringResult;
  return 'StringResult(rawValue: ${_this.rawValue}, displayValue: ${_this.displayValue})';
}


}

/// @nodoc
abstract mixin class $StringResultCopyWith<$Res>  {
  factory $StringResultCopyWith(StringResult value, $Res Function(StringResult) _then) = _$StringResultCopyWithImpl;
@useResult
$Res call({
 String rawValue, String? displayValue
});




}
/// @nodoc
class _$StringResultCopyWithImpl<$Res>
    implements $StringResultCopyWith<$Res> {
  _$StringResultCopyWithImpl(this._self, this._then);

  final StringResult _self;
  final $Res Function(StringResult) _then;

/// Create a copy of StringResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rawValue = null,Object? displayValue = freezed,}) {
  return _then(StringResult(
rawValue: null == rawValue ? _self.rawValue : rawValue // ignore: cast_nullable_to_non_nullable
as String,displayValue: freezed == displayValue ? _self.displayValue : displayValue // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StringResult].
extension StringResultPatterns on StringResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StringResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StringResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StringResult value)  $default,){
final _that = this;
switch (_that) {
case _StringResult():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StringResult value)?  $default,){
final _that = this;
switch (_that) {
case _StringResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String rawValue,  String? displayValue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StringResult() when $default != null:
return $default(_that.rawValue,_that.displayValue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String rawValue,  String? displayValue)  $default,) {final _that = this;
switch (_that) {
case _StringResult():
return $default(_that.rawValue,_that.displayValue);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String rawValue,  String? displayValue)?  $default,) {final _that = this;
switch (_that) {
case _StringResult() when $default != null:
return $default(_that.rawValue,_that.displayValue);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StringResult extends StringResult with DiagnosticableTreeMixin {
  const _StringResult({required this.rawValue, this.displayValue}): super._();
  factory _StringResult.fromJson(Map<String, dynamic> json) => _$StringResultFromJson(json);

@override final  String rawValue;
@override final  String? displayValue;

/// Create a copy of StringResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StringResultCopyWith<_StringResult> get copyWith => __$StringResultCopyWithImpl<_StringResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StringResultToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'StringResult'))
    ..add(DiagnosticsProperty('rawValue', rawValue))..add(DiagnosticsProperty('displayValue', displayValue));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StringResult&&(identical(other.rawValue, rawValue) || other.rawValue == rawValue)&&(identical(other.displayValue, displayValue) || other.displayValue == displayValue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,rawValue,displayValue);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'StringResult(rawValue: $rawValue, displayValue: $displayValue)';
}


}

/// @nodoc
abstract mixin class _$StringResultCopyWith<$Res> implements $StringResultCopyWith<$Res> {
  factory _$StringResultCopyWith(_StringResult value, $Res Function(_StringResult) _then) = __$StringResultCopyWithImpl;
@override @useResult
$Res call({
 String rawValue, String? displayValue
});




}
/// @nodoc
class __$StringResultCopyWithImpl<$Res>
    implements _$StringResultCopyWith<$Res> {
  __$StringResultCopyWithImpl(this._self, this._then);

  final _StringResult _self;
  final $Res Function(_StringResult) _then;

/// Create a copy of StringResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rawValue = null,Object? displayValue = freezed,}) {
  return _then(_StringResult(
rawValue: null == rawValue ? _self.rawValue : rawValue // ignore: cast_nullable_to_non_nullable
as String,displayValue: freezed == displayValue ? _self.displayValue : displayValue // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
