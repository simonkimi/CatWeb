// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'runtime.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ParserEnvironmentPatch {

 Map<String, ParserScalar> get global; Map<String, ParserScalar> get local;
/// Create a copy of ParserEnvironmentPatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserEnvironmentPatchCopyWith<ParserEnvironmentPatch> get copyWith => _$ParserEnvironmentPatchCopyWithImpl<ParserEnvironmentPatch>(this as ParserEnvironmentPatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParserEnvironmentPatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserEnvironmentPatch&&const DeepCollectionEquality().equals(other.global, _this.global)&&const DeepCollectionEquality().equals(other.local, _this.local));
}


@override
int get hashCode {
  final _this = this as ParserEnvironmentPatch;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.global),const DeepCollectionEquality().hash(_this.local));
}

@override
String toString() {
  final _this = this as ParserEnvironmentPatch;
  return 'ParserEnvironmentPatch(global: ${_this.global}, local: ${_this.local})';
}


}

/// @nodoc
abstract mixin class $ParserEnvironmentPatchCopyWith<$Res>  {
  factory $ParserEnvironmentPatchCopyWith(ParserEnvironmentPatch value, $Res Function(ParserEnvironmentPatch) _then) = _$ParserEnvironmentPatchCopyWithImpl;
@useResult
$Res call({
 Map<String, ParserScalar> global, Map<String, ParserScalar> local
});




}
/// @nodoc
class _$ParserEnvironmentPatchCopyWithImpl<$Res>
    implements $ParserEnvironmentPatchCopyWith<$Res> {
  _$ParserEnvironmentPatchCopyWithImpl(this._self, this._then);

  final ParserEnvironmentPatch _self;
  final $Res Function(ParserEnvironmentPatch) _then;

/// Create a copy of ParserEnvironmentPatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? global = null,Object? local = null,}) {
  return _then(ParserEnvironmentPatch(
global: null == global ? _self.global : global // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,local: null == local ? _self.local : local // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,
  ));
}

}


/// Adds pattern-matching-related methods to [ParserEnvironmentPatch].
extension ParserEnvironmentPatchPatterns on ParserEnvironmentPatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParserEnvironmentPatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParserEnvironmentPatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParserEnvironmentPatch value)  $default,){
final _that = this;
switch (_that) {
case _ParserEnvironmentPatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParserEnvironmentPatch value)?  $default,){
final _that = this;
switch (_that) {
case _ParserEnvironmentPatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, ParserScalar> global,  Map<String, ParserScalar> local)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParserEnvironmentPatch() when $default != null:
return $default(_that.global,_that.local);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, ParserScalar> global,  Map<String, ParserScalar> local)  $default,) {final _that = this;
switch (_that) {
case _ParserEnvironmentPatch():
return $default(_that.global,_that.local);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, ParserScalar> global,  Map<String, ParserScalar> local)?  $default,) {final _that = this;
switch (_that) {
case _ParserEnvironmentPatch() when $default != null:
return $default(_that.global,_that.local);case _:
  return null;

}
}

}

/// @nodoc


class _ParserEnvironmentPatch implements ParserEnvironmentPatch {
  const _ParserEnvironmentPatch({required  Map<String, ParserScalar> global, required  Map<String, ParserScalar> local}): _global = global,_local = local;
  

 final  Map<String, ParserScalar> _global;
@override Map<String, ParserScalar> get global {
  if (_global is EqualUnmodifiableMapView) return _global;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_global);
}

 final  Map<String, ParserScalar> _local;
@override Map<String, ParserScalar> get local {
  if (_local is EqualUnmodifiableMapView) return _local;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_local);
}


/// Create a copy of ParserEnvironmentPatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParserEnvironmentPatchCopyWith<_ParserEnvironmentPatch> get copyWith => __$ParserEnvironmentPatchCopyWithImpl<_ParserEnvironmentPatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParserEnvironmentPatch&&const DeepCollectionEquality().equals(other.global, _global)&&const DeepCollectionEquality().equals(other.local, _local));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_global),const DeepCollectionEquality().hash(_local));
}

@override
String toString() {
    return 'ParserEnvironmentPatch(global: $global, local: $local)';
}


}

/// @nodoc
abstract mixin class _$ParserEnvironmentPatchCopyWith<$Res> implements $ParserEnvironmentPatchCopyWith<$Res> {
  factory _$ParserEnvironmentPatchCopyWith(_ParserEnvironmentPatch value, $Res Function(_ParserEnvironmentPatch) _then) = __$ParserEnvironmentPatchCopyWithImpl;
@override @useResult
$Res call({
 Map<String, ParserScalar> global, Map<String, ParserScalar> local
});




}
/// @nodoc
class __$ParserEnvironmentPatchCopyWithImpl<$Res>
    implements _$ParserEnvironmentPatchCopyWith<$Res> {
  __$ParserEnvironmentPatchCopyWithImpl(this._self, this._then);

  final _ParserEnvironmentPatch _self;
  final $Res Function(_ParserEnvironmentPatch) _then;

/// Create a copy of ParserEnvironmentPatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? global = null,Object? local = null,}) {
  return _then(_ParserEnvironmentPatch(
global: null == global ? _self._global : global // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,local: null == local ? _self._local : local // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,
  ));
}


}

/// @nodoc
mixin _$ParserRuntimeContext {

 Map<String, ParserScalar> get global; Map<String, ParserScalar> get local; Map<String, ParserScalar> get overrides;
/// Create a copy of ParserRuntimeContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserRuntimeContextCopyWith<ParserRuntimeContext> get copyWith => _$ParserRuntimeContextCopyWithImpl<ParserRuntimeContext>(this as ParserRuntimeContext, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParserRuntimeContext;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserRuntimeContext&&const DeepCollectionEquality().equals(other.global, _this.global)&&const DeepCollectionEquality().equals(other.local, _this.local)&&const DeepCollectionEquality().equals(other.overrides, _this.overrides));
}


@override
int get hashCode {
  final _this = this as ParserRuntimeContext;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.global),const DeepCollectionEquality().hash(_this.local),const DeepCollectionEquality().hash(_this.overrides));
}

@override
String toString() {
  final _this = this as ParserRuntimeContext;
  return 'ParserRuntimeContext(global: ${_this.global}, local: ${_this.local}, overrides: ${_this.overrides})';
}


}

/// @nodoc
abstract mixin class $ParserRuntimeContextCopyWith<$Res>  {
  factory $ParserRuntimeContextCopyWith(ParserRuntimeContext value, $Res Function(ParserRuntimeContext) _then) = _$ParserRuntimeContextCopyWithImpl;
@useResult
$Res call({
 Map<String, ParserScalar> global, Map<String, ParserScalar> local, Map<String, ParserScalar> overrides
});




}
/// @nodoc
class _$ParserRuntimeContextCopyWithImpl<$Res>
    implements $ParserRuntimeContextCopyWith<$Res> {
  _$ParserRuntimeContextCopyWithImpl(this._self, this._then);

  final ParserRuntimeContext _self;
  final $Res Function(ParserRuntimeContext) _then;

/// Create a copy of ParserRuntimeContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? global = null,Object? local = null,Object? overrides = null,}) {
  return _then(ParserRuntimeContext(
global: null == global ? _self.global : global // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,local: null == local ? _self.local : local // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,overrides: null == overrides ? _self.overrides : overrides // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,
  ));
}

}


/// Adds pattern-matching-related methods to [ParserRuntimeContext].
extension ParserRuntimeContextPatterns on ParserRuntimeContext {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParserRuntimeContext value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParserRuntimeContext() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParserRuntimeContext value)  $default,){
final _that = this;
switch (_that) {
case _ParserRuntimeContext():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParserRuntimeContext value)?  $default,){
final _that = this;
switch (_that) {
case _ParserRuntimeContext() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, ParserScalar> global,  Map<String, ParserScalar> local,  Map<String, ParserScalar> overrides)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParserRuntimeContext() when $default != null:
return $default(_that.global,_that.local,_that.overrides);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, ParserScalar> global,  Map<String, ParserScalar> local,  Map<String, ParserScalar> overrides)  $default,) {final _that = this;
switch (_that) {
case _ParserRuntimeContext():
return $default(_that.global,_that.local,_that.overrides);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, ParserScalar> global,  Map<String, ParserScalar> local,  Map<String, ParserScalar> overrides)?  $default,) {final _that = this;
switch (_that) {
case _ParserRuntimeContext() when $default != null:
return $default(_that.global,_that.local,_that.overrides);case _:
  return null;

}
}

}

/// @nodoc


class _ParserRuntimeContext implements ParserRuntimeContext {
  const _ParserRuntimeContext({required  Map<String, ParserScalar> global, required  Map<String, ParserScalar> local, required  Map<String, ParserScalar> overrides}): _global = global,_local = local,_overrides = overrides;
  

 final  Map<String, ParserScalar> _global;
@override Map<String, ParserScalar> get global {
  if (_global is EqualUnmodifiableMapView) return _global;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_global);
}

 final  Map<String, ParserScalar> _local;
@override Map<String, ParserScalar> get local {
  if (_local is EqualUnmodifiableMapView) return _local;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_local);
}

 final  Map<String, ParserScalar> _overrides;
@override Map<String, ParserScalar> get overrides {
  if (_overrides is EqualUnmodifiableMapView) return _overrides;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_overrides);
}


/// Create a copy of ParserRuntimeContext
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParserRuntimeContextCopyWith<_ParserRuntimeContext> get copyWith => __$ParserRuntimeContextCopyWithImpl<_ParserRuntimeContext>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParserRuntimeContext&&const DeepCollectionEquality().equals(other.global, _global)&&const DeepCollectionEquality().equals(other.local, _local)&&const DeepCollectionEquality().equals(other.overrides, _overrides));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_global),const DeepCollectionEquality().hash(_local),const DeepCollectionEquality().hash(_overrides));
}

@override
String toString() {
    return 'ParserRuntimeContext(global: $global, local: $local, overrides: $overrides)';
}


}

/// @nodoc
abstract mixin class _$ParserRuntimeContextCopyWith<$Res> implements $ParserRuntimeContextCopyWith<$Res> {
  factory _$ParserRuntimeContextCopyWith(_ParserRuntimeContext value, $Res Function(_ParserRuntimeContext) _then) = __$ParserRuntimeContextCopyWithImpl;
@override @useResult
$Res call({
 Map<String, ParserScalar> global, Map<String, ParserScalar> local, Map<String, ParserScalar> overrides
});




}
/// @nodoc
class __$ParserRuntimeContextCopyWithImpl<$Res>
    implements _$ParserRuntimeContextCopyWith<$Res> {
  __$ParserRuntimeContextCopyWithImpl(this._self, this._then);

  final _ParserRuntimeContext _self;
  final $Res Function(_ParserRuntimeContext) _then;

/// Create a copy of ParserRuntimeContext
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? global = null,Object? local = null,Object? overrides = null,}) {
  return _then(_ParserRuntimeContext(
global: null == global ? _self._global : global // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,local: null == local ? _self._local : local // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,overrides: null == overrides ? _self._overrides : overrides // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,
  ));
}


}

/// @nodoc
mixin _$ParserScalar {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserScalar);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ParserScalar()';
}


}

/// @nodoc
class $ParserScalarCopyWith<$Res>  {
$ParserScalarCopyWith(ParserScalar _, $Res Function(ParserScalar) __);
}


/// Adds pattern-matching-related methods to [ParserScalar].
extension ParserScalarPatterns on ParserScalar {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ParserScalar_Null value)?  null_,TResult Function( ParserScalar_Boolean value)?  boolean,TResult Function( ParserScalar_Integer value)?  integer,TResult Function( ParserScalar_Number value)?  number,TResult Function( ParserScalar_String value)?  string,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ParserScalar_Null() when null_ != null:
return null_(_that);case ParserScalar_Boolean() when boolean != null:
return boolean(_that);case ParserScalar_Integer() when integer != null:
return integer(_that);case ParserScalar_Number() when number != null:
return number(_that);case ParserScalar_String() when string != null:
return string(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ParserScalar_Null value)  null_,required TResult Function( ParserScalar_Boolean value)  boolean,required TResult Function( ParserScalar_Integer value)  integer,required TResult Function( ParserScalar_Number value)  number,required TResult Function( ParserScalar_String value)  string,}){
final _that = this;
switch (_that) {
case ParserScalar_Null():
return null_(_that);case ParserScalar_Boolean():
return boolean(_that);case ParserScalar_Integer():
return integer(_that);case ParserScalar_Number():
return number(_that);case ParserScalar_String():
return string(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ParserScalar_Null value)?  null_,TResult? Function( ParserScalar_Boolean value)?  boolean,TResult? Function( ParserScalar_Integer value)?  integer,TResult? Function( ParserScalar_Number value)?  number,TResult? Function( ParserScalar_String value)?  string,}){
final _that = this;
switch (_that) {
case ParserScalar_Null() when null_ != null:
return null_(_that);case ParserScalar_Boolean() when boolean != null:
return boolean(_that);case ParserScalar_Integer() when integer != null:
return integer(_that);case ParserScalar_Number() when number != null:
return number(_that);case ParserScalar_String() when string != null:
return string(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  null_,TResult Function( bool field0)?  boolean,TResult Function( int field0)?  integer,TResult Function( double field0)?  number,TResult Function( String field0)?  string,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ParserScalar_Null() when null_ != null:
return null_();case ParserScalar_Boolean() when boolean != null:
return boolean(_that.field0);case ParserScalar_Integer() when integer != null:
return integer(_that.field0);case ParserScalar_Number() when number != null:
return number(_that.field0);case ParserScalar_String() when string != null:
return string(_that.field0);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  null_,required TResult Function( bool field0)  boolean,required TResult Function( int field0)  integer,required TResult Function( double field0)  number,required TResult Function( String field0)  string,}) {final _that = this;
switch (_that) {
case ParserScalar_Null():
return null_();case ParserScalar_Boolean():
return boolean(_that.field0);case ParserScalar_Integer():
return integer(_that.field0);case ParserScalar_Number():
return number(_that.field0);case ParserScalar_String():
return string(_that.field0);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  null_,TResult? Function( bool field0)?  boolean,TResult? Function( int field0)?  integer,TResult? Function( double field0)?  number,TResult? Function( String field0)?  string,}) {final _that = this;
switch (_that) {
case ParserScalar_Null() when null_ != null:
return null_();case ParserScalar_Boolean() when boolean != null:
return boolean(_that.field0);case ParserScalar_Integer() when integer != null:
return integer(_that.field0);case ParserScalar_Number() when number != null:
return number(_that.field0);case ParserScalar_String() when string != null:
return string(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class ParserScalar_Null extends ParserScalar {
  const ParserScalar_Null(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserScalar_Null);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ParserScalar.null_()';
}


}




/// @nodoc


class ParserScalar_Boolean extends ParserScalar {
  const ParserScalar_Boolean(this.field0): super._();
  

 final  bool field0;

/// Create a copy of ParserScalar
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserScalar_BooleanCopyWith<ParserScalar_Boolean> get copyWith => _$ParserScalar_BooleanCopyWithImpl<ParserScalar_Boolean>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserScalar_Boolean&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'ParserScalar.boolean(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $ParserScalar_BooleanCopyWith<$Res> implements $ParserScalarCopyWith<$Res> {
  factory $ParserScalar_BooleanCopyWith(ParserScalar_Boolean value, $Res Function(ParserScalar_Boolean) _then) = _$ParserScalar_BooleanCopyWithImpl;
@useResult
$Res call({
 bool field0
});




}
/// @nodoc
class _$ParserScalar_BooleanCopyWithImpl<$Res>
    implements $ParserScalar_BooleanCopyWith<$Res> {
  _$ParserScalar_BooleanCopyWithImpl(this._self, this._then);

  final ParserScalar_Boolean _self;
  final $Res Function(ParserScalar_Boolean) _then;

/// Create a copy of ParserScalar
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(ParserScalar_Boolean(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class ParserScalar_Integer extends ParserScalar {
  const ParserScalar_Integer(this.field0): super._();
  

 final  int field0;

/// Create a copy of ParserScalar
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserScalar_IntegerCopyWith<ParserScalar_Integer> get copyWith => _$ParserScalar_IntegerCopyWithImpl<ParserScalar_Integer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserScalar_Integer&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'ParserScalar.integer(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $ParserScalar_IntegerCopyWith<$Res> implements $ParserScalarCopyWith<$Res> {
  factory $ParserScalar_IntegerCopyWith(ParserScalar_Integer value, $Res Function(ParserScalar_Integer) _then) = _$ParserScalar_IntegerCopyWithImpl;
@useResult
$Res call({
 int field0
});




}
/// @nodoc
class _$ParserScalar_IntegerCopyWithImpl<$Res>
    implements $ParserScalar_IntegerCopyWith<$Res> {
  _$ParserScalar_IntegerCopyWithImpl(this._self, this._then);

  final ParserScalar_Integer _self;
  final $Res Function(ParserScalar_Integer) _then;

/// Create a copy of ParserScalar
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(ParserScalar_Integer(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class ParserScalar_Number extends ParserScalar {
  const ParserScalar_Number(this.field0): super._();
  

 final  double field0;

/// Create a copy of ParserScalar
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserScalar_NumberCopyWith<ParserScalar_Number> get copyWith => _$ParserScalar_NumberCopyWithImpl<ParserScalar_Number>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserScalar_Number&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'ParserScalar.number(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $ParserScalar_NumberCopyWith<$Res> implements $ParserScalarCopyWith<$Res> {
  factory $ParserScalar_NumberCopyWith(ParserScalar_Number value, $Res Function(ParserScalar_Number) _then) = _$ParserScalar_NumberCopyWithImpl;
@useResult
$Res call({
 double field0
});




}
/// @nodoc
class _$ParserScalar_NumberCopyWithImpl<$Res>
    implements $ParserScalar_NumberCopyWith<$Res> {
  _$ParserScalar_NumberCopyWithImpl(this._self, this._then);

  final ParserScalar_Number _self;
  final $Res Function(ParserScalar_Number) _then;

/// Create a copy of ParserScalar
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(ParserScalar_Number(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class ParserScalar_String extends ParserScalar {
  const ParserScalar_String(this.field0): super._();
  

 final  String field0;

/// Create a copy of ParserScalar
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserScalar_StringCopyWith<ParserScalar_String> get copyWith => _$ParserScalar_StringCopyWithImpl<ParserScalar_String>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserScalar_String&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'ParserScalar.string(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $ParserScalar_StringCopyWith<$Res> implements $ParserScalarCopyWith<$Res> {
  factory $ParserScalar_StringCopyWith(ParserScalar_String value, $Res Function(ParserScalar_String) _then) = _$ParserScalar_StringCopyWithImpl;
@useResult
$Res call({
 String field0
});




}
/// @nodoc
class _$ParserScalar_StringCopyWithImpl<$Res>
    implements $ParserScalar_StringCopyWith<$Res> {
  _$ParserScalar_StringCopyWithImpl(this._self, this._then);

  final ParserScalar_String _self;
  final $Res Function(ParserScalar_String) _then;

/// Create a copy of ParserScalar
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(ParserScalar_String(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
