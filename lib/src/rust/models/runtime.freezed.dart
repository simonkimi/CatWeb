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
mixin _$HeaderScriptOutput {

 Map<String, String> get headers; ParserEnvironmentPatch get environment;
/// Create a copy of HeaderScriptOutput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HeaderScriptOutputCopyWith<HeaderScriptOutput> get copyWith => _$HeaderScriptOutputCopyWithImpl<HeaderScriptOutput>(this as HeaderScriptOutput, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HeaderScriptOutput;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HeaderScriptOutput&&const DeepCollectionEquality().equals(other.headers, _this.headers)&&(identical(other.environment, _this.environment) || other.environment == _this.environment));
}


@override
int get hashCode {
  final _this = this as HeaderScriptOutput;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.headers),_this.environment);
}

@override
String toString() {
  final _this = this as HeaderScriptOutput;
  return 'HeaderScriptOutput(headers: ${_this.headers}, environment: ${_this.environment})';
}


}

/// @nodoc
abstract mixin class $HeaderScriptOutputCopyWith<$Res>  {
  factory $HeaderScriptOutputCopyWith(HeaderScriptOutput value, $Res Function(HeaderScriptOutput) _then) = _$HeaderScriptOutputCopyWithImpl;
@useResult
$Res call({
 Map<String, String> headers, ParserEnvironmentPatch environment
});


$ParserEnvironmentPatchCopyWith<$Res> get environment;

}
/// @nodoc
class _$HeaderScriptOutputCopyWithImpl<$Res>
    implements $HeaderScriptOutputCopyWith<$Res> {
  _$HeaderScriptOutputCopyWithImpl(this._self, this._then);

  final HeaderScriptOutput _self;
  final $Res Function(HeaderScriptOutput) _then;

/// Create a copy of HeaderScriptOutput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? headers = null,Object? environment = null,}) {
  return _then(HeaderScriptOutput(
headers: null == headers ? _self.headers : headers // ignore: cast_nullable_to_non_nullable
as Map<String, String>,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as ParserEnvironmentPatch,
  ));
}
/// Create a copy of HeaderScriptOutput
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParserEnvironmentPatchCopyWith<$Res> get environment {

  return $ParserEnvironmentPatchCopyWith<$Res>(_self.environment, (value) {
    return _then(_self.copyWith(environment: value));
  });
}
}


/// Adds pattern-matching-related methods to [HeaderScriptOutput].
extension HeaderScriptOutputPatterns on HeaderScriptOutput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HeaderScriptOutput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HeaderScriptOutput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HeaderScriptOutput value)  $default,){
final _that = this;
switch (_that) {
case _HeaderScriptOutput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HeaderScriptOutput value)?  $default,){
final _that = this;
switch (_that) {
case _HeaderScriptOutput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, String> headers,  ParserEnvironmentPatch environment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HeaderScriptOutput() when $default != null:
return $default(_that.headers,_that.environment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, String> headers,  ParserEnvironmentPatch environment)  $default,) {final _that = this;
switch (_that) {
case _HeaderScriptOutput():
return $default(_that.headers,_that.environment);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, String> headers,  ParserEnvironmentPatch environment)?  $default,) {final _that = this;
switch (_that) {
case _HeaderScriptOutput() when $default != null:
return $default(_that.headers,_that.environment);case _:
  return null;

}
}

}

/// @nodoc


class _HeaderScriptOutput implements HeaderScriptOutput {
  const _HeaderScriptOutput({required  Map<String, String> headers, required this.environment}): _headers = headers;


 final  Map<String, String> _headers;
@override Map<String, String> get headers {
  if (_headers is EqualUnmodifiableMapView) return _headers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_headers);
}

@override final  ParserEnvironmentPatch environment;

/// Create a copy of HeaderScriptOutput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HeaderScriptOutputCopyWith<_HeaderScriptOutput> get copyWith => __$HeaderScriptOutputCopyWithImpl<_HeaderScriptOutput>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HeaderScriptOutput&&const DeepCollectionEquality().equals(other.headers, _headers)&&(identical(other.environment, environment) || other.environment == environment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_headers),environment);
}

@override
String toString() {
    return 'HeaderScriptOutput(headers: $headers, environment: $environment)';
}


}

/// @nodoc
abstract mixin class _$HeaderScriptOutputCopyWith<$Res> implements $HeaderScriptOutputCopyWith<$Res> {
  factory _$HeaderScriptOutputCopyWith(_HeaderScriptOutput value, $Res Function(_HeaderScriptOutput) _then) = __$HeaderScriptOutputCopyWithImpl;
@override @useResult
$Res call({
 Map<String, String> headers, ParserEnvironmentPatch environment
});


@override $ParserEnvironmentPatchCopyWith<$Res> get environment;

}
/// @nodoc
class __$HeaderScriptOutputCopyWithImpl<$Res>
    implements _$HeaderScriptOutputCopyWith<$Res> {
  __$HeaderScriptOutputCopyWithImpl(this._self, this._then);

  final _HeaderScriptOutput _self;
  final $Res Function(_HeaderScriptOutput) _then;

/// Create a copy of HeaderScriptOutput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? headers = null,Object? environment = null,}) {
  return _then(_HeaderScriptOutput(
headers: null == headers ? _self._headers : headers // ignore: cast_nullable_to_non_nullable
as Map<String, String>,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as ParserEnvironmentPatch,
  ));
}

/// Create a copy of HeaderScriptOutput
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParserEnvironmentPatchCopyWith<$Res> get environment {

  return $ParserEnvironmentPatchCopyWith<$Res>(_self.environment, (value) {
    return _then(_self.copyWith(environment: value));
  });
}
}

/// @nodoc
mixin _$PageScriptOutput {

 String get json; ParserEnvironmentPatch get environment;
/// Create a copy of PageScriptOutput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PageScriptOutputCopyWith<PageScriptOutput> get copyWith => _$PageScriptOutputCopyWithImpl<PageScriptOutput>(this as PageScriptOutput, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PageScriptOutput;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PageScriptOutput&&(identical(other.json, _this.json) || other.json == _this.json)&&(identical(other.environment, _this.environment) || other.environment == _this.environment));
}


@override
int get hashCode {
  final _this = this as PageScriptOutput;
  return Object.hash(runtimeType,_this.json,_this.environment);
}

@override
String toString() {
  final _this = this as PageScriptOutput;
  return 'PageScriptOutput(json: ${_this.json}, environment: ${_this.environment})';
}


}

/// @nodoc
abstract mixin class $PageScriptOutputCopyWith<$Res>  {
  factory $PageScriptOutputCopyWith(PageScriptOutput value, $Res Function(PageScriptOutput) _then) = _$PageScriptOutputCopyWithImpl;
@useResult
$Res call({
 String json, ParserEnvironmentPatch environment
});


$ParserEnvironmentPatchCopyWith<$Res> get environment;

}
/// @nodoc
class _$PageScriptOutputCopyWithImpl<$Res>
    implements $PageScriptOutputCopyWith<$Res> {
  _$PageScriptOutputCopyWithImpl(this._self, this._then);

  final PageScriptOutput _self;
  final $Res Function(PageScriptOutput) _then;

/// Create a copy of PageScriptOutput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? json = null,Object? environment = null,}) {
  return _then(PageScriptOutput(
json: null == json ? _self.json : json // ignore: cast_nullable_to_non_nullable
as String,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as ParserEnvironmentPatch,
  ));
}
/// Create a copy of PageScriptOutput
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParserEnvironmentPatchCopyWith<$Res> get environment {
  
  return $ParserEnvironmentPatchCopyWith<$Res>(_self.environment, (value) {
    return _then(_self.copyWith(environment: value));
  });
}
}


/// Adds pattern-matching-related methods to [PageScriptOutput].
extension PageScriptOutputPatterns on PageScriptOutput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PageScriptOutput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PageScriptOutput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PageScriptOutput value)  $default,){
final _that = this;
switch (_that) {
case _PageScriptOutput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PageScriptOutput value)?  $default,){
final _that = this;
switch (_that) {
case _PageScriptOutput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String json,  ParserEnvironmentPatch environment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PageScriptOutput() when $default != null:
return $default(_that.json,_that.environment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String json,  ParserEnvironmentPatch environment)  $default,) {final _that = this;
switch (_that) {
case _PageScriptOutput():
return $default(_that.json,_that.environment);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String json,  ParserEnvironmentPatch environment)?  $default,) {final _that = this;
switch (_that) {
case _PageScriptOutput() when $default != null:
return $default(_that.json,_that.environment);case _:
  return null;

}
}

}

/// @nodoc


class _PageScriptOutput implements PageScriptOutput {
  const _PageScriptOutput({required this.json, required this.environment});
  

@override final  String json;
@override final  ParserEnvironmentPatch environment;

/// Create a copy of PageScriptOutput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PageScriptOutputCopyWith<_PageScriptOutput> get copyWith => __$PageScriptOutputCopyWithImpl<_PageScriptOutput>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PageScriptOutput&&(identical(other.json, json) || other.json == json)&&(identical(other.environment, environment) || other.environment == environment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,json,environment);
}

@override
String toString() {
    return 'PageScriptOutput(json: $json, environment: $environment)';
}


}

/// @nodoc
abstract mixin class _$PageScriptOutputCopyWith<$Res> implements $PageScriptOutputCopyWith<$Res> {
  factory _$PageScriptOutputCopyWith(_PageScriptOutput value, $Res Function(_PageScriptOutput) _then) = __$PageScriptOutputCopyWithImpl;
@override @useResult
$Res call({
 String json, ParserEnvironmentPatch environment
});


@override $ParserEnvironmentPatchCopyWith<$Res> get environment;

}
/// @nodoc
class __$PageScriptOutputCopyWithImpl<$Res>
    implements _$PageScriptOutputCopyWith<$Res> {
  __$PageScriptOutputCopyWithImpl(this._self, this._then);

  final _PageScriptOutput _self;
  final $Res Function(_PageScriptOutput) _then;

/// Create a copy of PageScriptOutput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? json = null,Object? environment = null,}) {
  return _then(_PageScriptOutput(
json: null == json ? _self.json : json // ignore: cast_nullable_to_non_nullable
as String,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as ParserEnvironmentPatch,
  ));
}

/// Create a copy of PageScriptOutput
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParserEnvironmentPatchCopyWith<$Res> get environment {
  
  return $ParserEnvironmentPatchCopyWith<$Res>(_self.environment, (value) {
    return _then(_self.copyWith(environment: value));
  });
}
}

/// @nodoc
mixin _$ParserCookie {

 String get name; String get value; String get domain; String get path; bool get secure; bool get hostOnly; bool get expired;
/// Create a copy of ParserCookie
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserCookieCopyWith<ParserCookie> get copyWith => _$ParserCookieCopyWithImpl<ParserCookie>(this as ParserCookie, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParserCookie;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserCookie&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.domain, _this.domain) || other.domain == _this.domain)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.secure, _this.secure) || other.secure == _this.secure)&&(identical(other.hostOnly, _this.hostOnly) || other.hostOnly == _this.hostOnly)&&(identical(other.expired, _this.expired) || other.expired == _this.expired));
}


@override
int get hashCode {
  final _this = this as ParserCookie;
  return Object.hash(runtimeType,_this.name,_this.value,_this.domain,_this.path,_this.secure,_this.hostOnly,_this.expired);
}

@override
String toString() {
  final _this = this as ParserCookie;
  return 'ParserCookie(name: ${_this.name}, value: ${_this.value}, domain: ${_this.domain}, path: ${_this.path}, secure: ${_this.secure}, hostOnly: ${_this.hostOnly}, expired: ${_this.expired})';
}


}

/// @nodoc
abstract mixin class $ParserCookieCopyWith<$Res>  {
  factory $ParserCookieCopyWith(ParserCookie value, $Res Function(ParserCookie) _then) = _$ParserCookieCopyWithImpl;
@useResult
$Res call({
 String name, String value, String domain, String path, bool secure, bool hostOnly, bool expired
});




}
/// @nodoc
class _$ParserCookieCopyWithImpl<$Res>
    implements $ParserCookieCopyWith<$Res> {
  _$ParserCookieCopyWithImpl(this._self, this._then);

  final ParserCookie _self;
  final $Res Function(ParserCookie) _then;

/// Create a copy of ParserCookie
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? value = null,Object? domain = null,Object? path = null,Object? secure = null,Object? hostOnly = null,Object? expired = null,}) {
  return _then(ParserCookie(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,secure: null == secure ? _self.secure : secure // ignore: cast_nullable_to_non_nullable
as bool,hostOnly: null == hostOnly ? _self.hostOnly : hostOnly // ignore: cast_nullable_to_non_nullable
as bool,expired: null == expired ? _self.expired : expired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ParserCookie].
extension ParserCookiePatterns on ParserCookie {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParserCookie value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParserCookie() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParserCookie value)  $default,){
final _that = this;
switch (_that) {
case _ParserCookie():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParserCookie value)?  $default,){
final _that = this;
switch (_that) {
case _ParserCookie() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String value,  String domain,  String path,  bool secure,  bool hostOnly,  bool expired)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParserCookie() when $default != null:
return $default(_that.name,_that.value,_that.domain,_that.path,_that.secure,_that.hostOnly,_that.expired);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String value,  String domain,  String path,  bool secure,  bool hostOnly,  bool expired)  $default,) {final _that = this;
switch (_that) {
case _ParserCookie():
return $default(_that.name,_that.value,_that.domain,_that.path,_that.secure,_that.hostOnly,_that.expired);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String value,  String domain,  String path,  bool secure,  bool hostOnly,  bool expired)?  $default,) {final _that = this;
switch (_that) {
case _ParserCookie() when $default != null:
return $default(_that.name,_that.value,_that.domain,_that.path,_that.secure,_that.hostOnly,_that.expired);case _:
  return null;

}
}

}

/// @nodoc


class _ParserCookie implements ParserCookie {
  const _ParserCookie({required this.name, required this.value, required this.domain, required this.path, required this.secure, required this.hostOnly, required this.expired});
  

@override final  String name;
@override final  String value;
@override final  String domain;
@override final  String path;
@override final  bool secure;
@override final  bool hostOnly;
@override final  bool expired;

/// Create a copy of ParserCookie
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParserCookieCopyWith<_ParserCookie> get copyWith => __$ParserCookieCopyWithImpl<_ParserCookie>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParserCookie&&(identical(other.name, name) || other.name == name)&&(identical(other.value, value) || other.value == value)&&(identical(other.domain, domain) || other.domain == domain)&&(identical(other.path, path) || other.path == path)&&(identical(other.secure, secure) || other.secure == secure)&&(identical(other.hostOnly, hostOnly) || other.hostOnly == hostOnly)&&(identical(other.expired, expired) || other.expired == expired));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,value,domain,path,secure,hostOnly,expired);
}

@override
String toString() {
    return 'ParserCookie(name: $name, value: $value, domain: $domain, path: $path, secure: $secure, hostOnly: $hostOnly, expired: $expired)';
}


}

/// @nodoc
abstract mixin class _$ParserCookieCopyWith<$Res> implements $ParserCookieCopyWith<$Res> {
  factory _$ParserCookieCopyWith(_ParserCookie value, $Res Function(_ParserCookie) _then) = __$ParserCookieCopyWithImpl;
@override @useResult
$Res call({
 String name, String value, String domain, String path, bool secure, bool hostOnly, bool expired
});




}
/// @nodoc
class __$ParserCookieCopyWithImpl<$Res>
    implements _$ParserCookieCopyWith<$Res> {
  __$ParserCookieCopyWithImpl(this._self, this._then);

  final _ParserCookie _self;
  final $Res Function(_ParserCookie) _then;

/// Create a copy of ParserCookie
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? value = null,Object? domain = null,Object? path = null,Object? secure = null,Object? hostOnly = null,Object? expired = null,}) {
  return _then(_ParserCookie(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,secure: null == secure ? _self.secure : secure // ignore: cast_nullable_to_non_nullable
as bool,hostOnly: null == hostOnly ? _self.hostOnly : hostOnly // ignore: cast_nullable_to_non_nullable
as bool,expired: null == expired ? _self.expired : expired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ParserEnvironmentPatch {

 Map<String, ParserScalar> get scope; Map<String, ParserScalar> get global; Map<String, ParserScalar> get local;
/// Create a copy of ParserEnvironmentPatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserEnvironmentPatchCopyWith<ParserEnvironmentPatch> get copyWith => _$ParserEnvironmentPatchCopyWithImpl<ParserEnvironmentPatch>(this as ParserEnvironmentPatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParserEnvironmentPatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserEnvironmentPatch&&const DeepCollectionEquality().equals(other.scope, _this.scope)&&const DeepCollectionEquality().equals(other.global, _this.global)&&const DeepCollectionEquality().equals(other.local, _this.local));
}


@override
int get hashCode {
  final _this = this as ParserEnvironmentPatch;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.scope),const DeepCollectionEquality().hash(_this.global),const DeepCollectionEquality().hash(_this.local));
}

@override
String toString() {
  final _this = this as ParserEnvironmentPatch;
  return 'ParserEnvironmentPatch(scope: ${_this.scope}, global: ${_this.global}, local: ${_this.local})';
}


}

/// @nodoc
abstract mixin class $ParserEnvironmentPatchCopyWith<$Res>  {
  factory $ParserEnvironmentPatchCopyWith(ParserEnvironmentPatch value, $Res Function(ParserEnvironmentPatch) _then) = _$ParserEnvironmentPatchCopyWithImpl;
@useResult
$Res call({
 Map<String, ParserScalar> scope, Map<String, ParserScalar> global, Map<String, ParserScalar> local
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
@pragma('vm:prefer-inline') @override $Res call({Object? scope = null,Object? global = null,Object? local = null,}) {
  return _then(ParserEnvironmentPatch(
scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,global: null == global ? _self.global : global // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, ParserScalar> scope,  Map<String, ParserScalar> global,  Map<String, ParserScalar> local)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParserEnvironmentPatch() when $default != null:
return $default(_that.scope,_that.global,_that.local);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, ParserScalar> scope,  Map<String, ParserScalar> global,  Map<String, ParserScalar> local)  $default,) {final _that = this;
switch (_that) {
case _ParserEnvironmentPatch():
return $default(_that.scope,_that.global,_that.local);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, ParserScalar> scope,  Map<String, ParserScalar> global,  Map<String, ParserScalar> local)?  $default,) {final _that = this;
switch (_that) {
case _ParserEnvironmentPatch() when $default != null:
return $default(_that.scope,_that.global,_that.local);case _:
  return null;

}
}

}

/// @nodoc


class _ParserEnvironmentPatch implements ParserEnvironmentPatch {
  const _ParserEnvironmentPatch({required  Map<String, ParserScalar> scope, required  Map<String, ParserScalar> global, required  Map<String, ParserScalar> local}): _scope = scope,_global = global,_local = local;
  

 final  Map<String, ParserScalar> _scope;
@override Map<String, ParserScalar> get scope {
  if (_scope is EqualUnmodifiableMapView) return _scope;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_scope);
}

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParserEnvironmentPatch&&const DeepCollectionEquality().equals(other.scope, _scope)&&const DeepCollectionEquality().equals(other.global, _global)&&const DeepCollectionEquality().equals(other.local, _local));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_scope),const DeepCollectionEquality().hash(_global),const DeepCollectionEquality().hash(_local));
}

@override
String toString() {
    return 'ParserEnvironmentPatch(scope: $scope, global: $global, local: $local)';
}


}

/// @nodoc
abstract mixin class _$ParserEnvironmentPatchCopyWith<$Res> implements $ParserEnvironmentPatchCopyWith<$Res> {
  factory _$ParserEnvironmentPatchCopyWith(_ParserEnvironmentPatch value, $Res Function(_ParserEnvironmentPatch) _then) = __$ParserEnvironmentPatchCopyWithImpl;
@override @useResult
$Res call({
 Map<String, ParserScalar> scope, Map<String, ParserScalar> global, Map<String, ParserScalar> local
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
@override @pragma('vm:prefer-inline') $Res call({Object? scope = null,Object? global = null,Object? local = null,}) {
  return _then(_ParserEnvironmentPatch(
scope: null == scope ? _self._scope : scope // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,global: null == global ? _self._global : global // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,local: null == local ? _self._local : local // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,
  ));
}


}

/// @nodoc
mixin _$ParserFetchContext {

 String get pageUrl; String get allowedDomain; List<ParserCookie> get cookies;
/// Create a copy of ParserFetchContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserFetchContextCopyWith<ParserFetchContext> get copyWith => _$ParserFetchContextCopyWithImpl<ParserFetchContext>(this as ParserFetchContext, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParserFetchContext;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserFetchContext&&(identical(other.pageUrl, _this.pageUrl) || other.pageUrl == _this.pageUrl)&&(identical(other.allowedDomain, _this.allowedDomain) || other.allowedDomain == _this.allowedDomain)&&const DeepCollectionEquality().equals(other.cookies, _this.cookies));
}


@override
int get hashCode {
  final _this = this as ParserFetchContext;
  return Object.hash(runtimeType,_this.pageUrl,_this.allowedDomain,const DeepCollectionEquality().hash(_this.cookies));
}

@override
String toString() {
  final _this = this as ParserFetchContext;
  return 'ParserFetchContext(pageUrl: ${_this.pageUrl}, allowedDomain: ${_this.allowedDomain}, cookies: ${_this.cookies})';
}


}

/// @nodoc
abstract mixin class $ParserFetchContextCopyWith<$Res>  {
  factory $ParserFetchContextCopyWith(ParserFetchContext value, $Res Function(ParserFetchContext) _then) = _$ParserFetchContextCopyWithImpl;
@useResult
$Res call({
 String pageUrl, String allowedDomain, List<ParserCookie> cookies
});




}
/// @nodoc
class _$ParserFetchContextCopyWithImpl<$Res>
    implements $ParserFetchContextCopyWith<$Res> {
  _$ParserFetchContextCopyWithImpl(this._self, this._then);

  final ParserFetchContext _self;
  final $Res Function(ParserFetchContext) _then;

/// Create a copy of ParserFetchContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pageUrl = null,Object? allowedDomain = null,Object? cookies = null,}) {
  return _then(ParserFetchContext(
pageUrl: null == pageUrl ? _self.pageUrl : pageUrl // ignore: cast_nullable_to_non_nullable
as String,allowedDomain: null == allowedDomain ? _self.allowedDomain : allowedDomain // ignore: cast_nullable_to_non_nullable
as String,cookies: null == cookies ? _self.cookies : cookies // ignore: cast_nullable_to_non_nullable
as List<ParserCookie>,
  ));
}

}


/// Adds pattern-matching-related methods to [ParserFetchContext].
extension ParserFetchContextPatterns on ParserFetchContext {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParserFetchContext value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParserFetchContext() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParserFetchContext value)  $default,){
final _that = this;
switch (_that) {
case _ParserFetchContext():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParserFetchContext value)?  $default,){
final _that = this;
switch (_that) {
case _ParserFetchContext() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String pageUrl,  String allowedDomain,  List<ParserCookie> cookies)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParserFetchContext() when $default != null:
return $default(_that.pageUrl,_that.allowedDomain,_that.cookies);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String pageUrl,  String allowedDomain,  List<ParserCookie> cookies)  $default,) {final _that = this;
switch (_that) {
case _ParserFetchContext():
return $default(_that.pageUrl,_that.allowedDomain,_that.cookies);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String pageUrl,  String allowedDomain,  List<ParserCookie> cookies)?  $default,) {final _that = this;
switch (_that) {
case _ParserFetchContext() when $default != null:
return $default(_that.pageUrl,_that.allowedDomain,_that.cookies);case _:
  return null;

}
}

}

/// @nodoc


class _ParserFetchContext implements ParserFetchContext {
  const _ParserFetchContext({required this.pageUrl, required this.allowedDomain, required  List<ParserCookie> cookies}): _cookies = cookies;
  

@override final  String pageUrl;
@override final  String allowedDomain;
 final  List<ParserCookie> _cookies;
@override List<ParserCookie> get cookies {
  if (_cookies is EqualUnmodifiableListView) return _cookies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cookies);
}


/// Create a copy of ParserFetchContext
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParserFetchContextCopyWith<_ParserFetchContext> get copyWith => __$ParserFetchContextCopyWithImpl<_ParserFetchContext>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParserFetchContext&&(identical(other.pageUrl, pageUrl) || other.pageUrl == pageUrl)&&(identical(other.allowedDomain, allowedDomain) || other.allowedDomain == allowedDomain)&&const DeepCollectionEquality().equals(other.cookies, _cookies));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pageUrl,allowedDomain,const DeepCollectionEquality().hash(_cookies));
}

@override
String toString() {
    return 'ParserFetchContext(pageUrl: $pageUrl, allowedDomain: $allowedDomain, cookies: $cookies)';
}


}

/// @nodoc
abstract mixin class _$ParserFetchContextCopyWith<$Res> implements $ParserFetchContextCopyWith<$Res> {
  factory _$ParserFetchContextCopyWith(_ParserFetchContext value, $Res Function(_ParserFetchContext) _then) = __$ParserFetchContextCopyWithImpl;
@override @useResult
$Res call({
 String pageUrl, String allowedDomain, List<ParserCookie> cookies
});




}
/// @nodoc
class __$ParserFetchContextCopyWithImpl<$Res>
    implements _$ParserFetchContextCopyWith<$Res> {
  __$ParserFetchContextCopyWithImpl(this._self, this._then);

  final _ParserFetchContext _self;
  final $Res Function(_ParserFetchContext) _then;

/// Create a copy of ParserFetchContext
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pageUrl = null,Object? allowedDomain = null,Object? cookies = null,}) {
  return _then(_ParserFetchContext(
pageUrl: null == pageUrl ? _self.pageUrl : pageUrl // ignore: cast_nullable_to_non_nullable
as String,allowedDomain: null == allowedDomain ? _self.allowedDomain : allowedDomain // ignore: cast_nullable_to_non_nullable
as String,cookies: null == cookies ? _self._cookies : cookies // ignore: cast_nullable_to_non_nullable
as List<ParserCookie>,
  ));
}


}

/// @nodoc
mixin _$ParserRuntimeContext {

 bool get isFragment; bool get dark; String get parentJson; Map<String, ParserScalar> get scope; Map<String, ParserScalar> get global; Map<String, ParserScalar> get local; Map<String, ParserScalar> get overrides;
/// Create a copy of ParserRuntimeContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserRuntimeContextCopyWith<ParserRuntimeContext> get copyWith => _$ParserRuntimeContextCopyWithImpl<ParserRuntimeContext>(this as ParserRuntimeContext, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParserRuntimeContext;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserRuntimeContext&&(identical(other.isFragment, _this.isFragment) || other.isFragment == _this.isFragment)&&(identical(other.dark, _this.dark) || other.dark == _this.dark)&&(identical(other.parentJson, _this.parentJson) || other.parentJson == _this.parentJson)&&const DeepCollectionEquality().equals(other.scope, _this.scope)&&const DeepCollectionEquality().equals(other.global, _this.global)&&const DeepCollectionEquality().equals(other.local, _this.local)&&const DeepCollectionEquality().equals(other.overrides, _this.overrides));
}


@override
int get hashCode {
  final _this = this as ParserRuntimeContext;
  return Object.hash(runtimeType,_this.isFragment,_this.dark,_this.parentJson,const DeepCollectionEquality().hash(_this.scope),const DeepCollectionEquality().hash(_this.global),const DeepCollectionEquality().hash(_this.local),const DeepCollectionEquality().hash(_this.overrides));
}

@override
String toString() {
  final _this = this as ParserRuntimeContext;
  return 'ParserRuntimeContext(isFragment: ${_this.isFragment}, dark: ${_this.dark}, parentJson: ${_this.parentJson}, scope: ${_this.scope}, global: ${_this.global}, local: ${_this.local}, overrides: ${_this.overrides})';
}


}

/// @nodoc
abstract mixin class $ParserRuntimeContextCopyWith<$Res>  {
  factory $ParserRuntimeContextCopyWith(ParserRuntimeContext value, $Res Function(ParserRuntimeContext) _then) = _$ParserRuntimeContextCopyWithImpl;
@useResult
$Res call({
 bool isFragment, bool dark, String parentJson, Map<String, ParserScalar> scope, Map<String, ParserScalar> global, Map<String, ParserScalar> local, Map<String, ParserScalar> overrides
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
@pragma('vm:prefer-inline') @override $Res call({Object? isFragment = null,Object? dark = null,Object? parentJson = null,Object? scope = null,Object? global = null,Object? local = null,Object? overrides = null,}) {
  return _then(ParserRuntimeContext(
isFragment: null == isFragment ? _self.isFragment : isFragment // ignore: cast_nullable_to_non_nullable
as bool,dark: null == dark ? _self.dark : dark // ignore: cast_nullable_to_non_nullable
as bool,parentJson: null == parentJson ? _self.parentJson : parentJson // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,global: null == global ? _self.global : global // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isFragment,  bool dark,  String parentJson,  Map<String, ParserScalar> scope,  Map<String, ParserScalar> global,  Map<String, ParserScalar> local,  Map<String, ParserScalar> overrides)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParserRuntimeContext() when $default != null:
return $default(_that.isFragment,_that.dark,_that.parentJson,_that.scope,_that.global,_that.local,_that.overrides);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isFragment,  bool dark,  String parentJson,  Map<String, ParserScalar> scope,  Map<String, ParserScalar> global,  Map<String, ParserScalar> local,  Map<String, ParserScalar> overrides)  $default,) {final _that = this;
switch (_that) {
case _ParserRuntimeContext():
return $default(_that.isFragment,_that.dark,_that.parentJson,_that.scope,_that.global,_that.local,_that.overrides);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isFragment,  bool dark,  String parentJson,  Map<String, ParserScalar> scope,  Map<String, ParserScalar> global,  Map<String, ParserScalar> local,  Map<String, ParserScalar> overrides)?  $default,) {final _that = this;
switch (_that) {
case _ParserRuntimeContext() when $default != null:
return $default(_that.isFragment,_that.dark,_that.parentJson,_that.scope,_that.global,_that.local,_that.overrides);case _:
  return null;

}
}

}

/// @nodoc


class _ParserRuntimeContext implements ParserRuntimeContext {
  const _ParserRuntimeContext({required this.isFragment, required this.dark, required this.parentJson, required  Map<String, ParserScalar> scope, required  Map<String, ParserScalar> global, required  Map<String, ParserScalar> local, required  Map<String, ParserScalar> overrides}): _scope = scope,_global = global,_local = local,_overrides = overrides;
  

@override final  bool isFragment;
@override final  bool dark;
@override final  String parentJson;
 final  Map<String, ParserScalar> _scope;
@override Map<String, ParserScalar> get scope {
  if (_scope is EqualUnmodifiableMapView) return _scope;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_scope);
}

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParserRuntimeContext&&(identical(other.isFragment, isFragment) || other.isFragment == isFragment)&&(identical(other.dark, dark) || other.dark == dark)&&(identical(other.parentJson, parentJson) || other.parentJson == parentJson)&&const DeepCollectionEquality().equals(other.scope, _scope)&&const DeepCollectionEquality().equals(other.global, _global)&&const DeepCollectionEquality().equals(other.local, _local)&&const DeepCollectionEquality().equals(other.overrides, _overrides));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isFragment,dark,parentJson,const DeepCollectionEquality().hash(_scope),const DeepCollectionEquality().hash(_global),const DeepCollectionEquality().hash(_local),const DeepCollectionEquality().hash(_overrides));
}

@override
String toString() {
    return 'ParserRuntimeContext(isFragment: $isFragment, dark: $dark, parentJson: $parentJson, scope: $scope, global: $global, local: $local, overrides: $overrides)';
}


}

/// @nodoc
abstract mixin class _$ParserRuntimeContextCopyWith<$Res> implements $ParserRuntimeContextCopyWith<$Res> {
  factory _$ParserRuntimeContextCopyWith(_ParserRuntimeContext value, $Res Function(_ParserRuntimeContext) _then) = __$ParserRuntimeContextCopyWithImpl;
@override @useResult
$Res call({
 bool isFragment, bool dark, String parentJson, Map<String, ParserScalar> scope, Map<String, ParserScalar> global, Map<String, ParserScalar> local, Map<String, ParserScalar> overrides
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
@override @pragma('vm:prefer-inline') $Res call({Object? isFragment = null,Object? dark = null,Object? parentJson = null,Object? scope = null,Object? global = null,Object? local = null,Object? overrides = null,}) {
  return _then(_ParserRuntimeContext(
isFragment: null == isFragment ? _self.isFragment : isFragment // ignore: cast_nullable_to_non_nullable
as bool,dark: null == dark ? _self.dark : dark // ignore: cast_nullable_to_non_nullable
as bool,parentJson: null == parentJson ? _self.parentJson : parentJson // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self._scope : scope // ignore: cast_nullable_to_non_nullable
as Map<String, ParserScalar>,global: null == global ? _self._global : global // ignore: cast_nullable_to_non_nullable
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
