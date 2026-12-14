// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'base.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ImageResult implements DiagnosticableTreeMixin {

 String? get url; String? get cacheKey; String? get transformerId; Map<String, Object?> get processingContext; double? get width; double? get height; double? get x; double? get y;
/// Create a copy of ImageResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageResultCopyWith<ImageResult> get copyWith => _$ImageResultCopyWithImpl<ImageResult>(this as ImageResult, _$identity);

  /// Serializes this ImageResult to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as ImageResult;
  properties
    ..add(DiagnosticsProperty('type', 'ImageResult'))
    ..add(DiagnosticsProperty('url', _this.url))..add(DiagnosticsProperty('cacheKey', _this.cacheKey))..add(DiagnosticsProperty('transformerId', _this.transformerId))..add(DiagnosticsProperty('processingContext', _this.processingContext))..add(DiagnosticsProperty('width', _this.width))..add(DiagnosticsProperty('height', _this.height))..add(DiagnosticsProperty('x', _this.x))..add(DiagnosticsProperty('y', _this.y));
}

@override
bool operator ==(Object other) {
  final _this = this as ImageResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageResult&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.cacheKey, _this.cacheKey) || other.cacheKey == _this.cacheKey)&&(identical(other.transformerId, _this.transformerId) || other.transformerId == _this.transformerId)&&const DeepCollectionEquality().equals(other.processingContext, _this.processingContext)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ImageResult;
  return Object.hash(runtimeType,_this.url,_this.cacheKey,_this.transformerId,const DeepCollectionEquality().hash(_this.processingContext),_this.width,_this.height,_this.x,_this.y);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as ImageResult;
  return 'ImageResult(url: ${_this.url}, cacheKey: ${_this.cacheKey}, transformerId: ${_this.transformerId}, processingContext: ${_this.processingContext}, width: ${_this.width}, height: ${_this.height}, x: ${_this.x}, y: ${_this.y})';
}


}

/// @nodoc
abstract mixin class $ImageResultCopyWith<$Res>  {
  factory $ImageResultCopyWith(ImageResult value, $Res Function(ImageResult) _then) = _$ImageResultCopyWithImpl;
@useResult
$Res call({
 String? url, String? cacheKey, String? transformerId, Map<String, Object?> processingContext, double? width, double? height, double? x, double? y
});




}
/// @nodoc
class _$ImageResultCopyWithImpl<$Res>
    implements $ImageResultCopyWith<$Res> {
  _$ImageResultCopyWithImpl(this._self, this._then);

  final ImageResult _self;
  final $Res Function(ImageResult) _then;

/// Create a copy of ImageResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = freezed,Object? cacheKey = freezed,Object? transformerId = freezed,Object? processingContext = null,Object? width = freezed,Object? height = freezed,Object? x = freezed,Object? y = freezed,}) {
  return _then(ImageResult(
url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,cacheKey: freezed == cacheKey ? _self.cacheKey : cacheKey // ignore: cast_nullable_to_non_nullable
as String?,transformerId: freezed == transformerId ? _self.transformerId : transformerId // ignore: cast_nullable_to_non_nullable
as String?,processingContext: null == processingContext ? _self.processingContext : processingContext // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double?,x: freezed == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double?,y: freezed == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ImageResult].
extension ImageResultPatterns on ImageResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageResult value)  $default,){
final _that = this;
switch (_that) {
case _ImageResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageResult value)?  $default,){
final _that = this;
switch (_that) {
case _ImageResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? url,  String? cacheKey,  String? transformerId,  Map<String, Object?> processingContext,  double? width,  double? height,  double? x,  double? y)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageResult() when $default != null:
return $default(_that.url,_that.cacheKey,_that.transformerId,_that.processingContext,_that.width,_that.height,_that.x,_that.y);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? url,  String? cacheKey,  String? transformerId,  Map<String, Object?> processingContext,  double? width,  double? height,  double? x,  double? y)  $default,) {final _that = this;
switch (_that) {
case _ImageResult():
return $default(_that.url,_that.cacheKey,_that.transformerId,_that.processingContext,_that.width,_that.height,_that.x,_that.y);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? url,  String? cacheKey,  String? transformerId,  Map<String, Object?> processingContext,  double? width,  double? height,  double? x,  double? y)?  $default,) {final _that = this;
switch (_that) {
case _ImageResult() when $default != null:
return $default(_that.url,_that.cacheKey,_that.transformerId,_that.processingContext,_that.width,_that.height,_that.x,_that.y);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ImageResult with DiagnosticableTreeMixin implements ImageResult {
  const _ImageResult({this.url, this.cacheKey, this.transformerId,  Map<String, Object?> processingContext = const <String, Object?>{}, this.width, this.height, this.x, this.y}): _processingContext = processingContext;
  factory _ImageResult.fromJson(Map<String, dynamic> json) => _$ImageResultFromJson(json);

@override final  String? url;
@override final  String? cacheKey;
@override final  String? transformerId;
 final  Map<String, Object?> _processingContext;
@override@JsonKey() Map<String, Object?> get processingContext {
  if (_processingContext is EqualUnmodifiableMapView) return _processingContext;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_processingContext);
}

@override final  double? width;
@override final  double? height;
@override final  double? x;
@override final  double? y;

/// Create a copy of ImageResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageResultCopyWith<_ImageResult> get copyWith => __$ImageResultCopyWithImpl<_ImageResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ImageResultToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImageResult'))
    ..add(DiagnosticsProperty('url', url))..add(DiagnosticsProperty('cacheKey', cacheKey))..add(DiagnosticsProperty('transformerId', transformerId))..add(DiagnosticsProperty('processingContext', processingContext))..add(DiagnosticsProperty('width', width))..add(DiagnosticsProperty('height', height))..add(DiagnosticsProperty('x', x))..add(DiagnosticsProperty('y', y));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageResult&&(identical(other.url, url) || other.url == url)&&(identical(other.cacheKey, cacheKey) || other.cacheKey == cacheKey)&&(identical(other.transformerId, transformerId) || other.transformerId == transformerId)&&const DeepCollectionEquality().equals(other.processingContext, _processingContext)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,url,cacheKey,transformerId,const DeepCollectionEquality().hash(_processingContext),width,height,x,y);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImageResult(url: $url, cacheKey: $cacheKey, transformerId: $transformerId, processingContext: $processingContext, width: $width, height: $height, x: $x, y: $y)';
}


}

/// @nodoc
abstract mixin class _$ImageResultCopyWith<$Res> implements $ImageResultCopyWith<$Res> {
  factory _$ImageResultCopyWith(_ImageResult value, $Res Function(_ImageResult) _then) = __$ImageResultCopyWithImpl;
@override @useResult
$Res call({
 String? url, String? cacheKey, String? transformerId, Map<String, Object?> processingContext, double? width, double? height, double? x, double? y
});




}
/// @nodoc
class __$ImageResultCopyWithImpl<$Res>
    implements _$ImageResultCopyWith<$Res> {
  __$ImageResultCopyWithImpl(this._self, this._then);

  final _ImageResult _self;
  final $Res Function(_ImageResult) _then;

/// Create a copy of ImageResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = freezed,Object? cacheKey = freezed,Object? transformerId = freezed,Object? processingContext = null,Object? width = freezed,Object? height = freezed,Object? x = freezed,Object? y = freezed,}) {
  return _then(_ImageResult(
url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,cacheKey: freezed == cacheKey ? _self.cacheKey : cacheKey // ignore: cast_nullable_to_non_nullable
as String?,transformerId: freezed == transformerId ? _self.transformerId : transformerId // ignore: cast_nullable_to_non_nullable
as String?,processingContext: null == processingContext ? _self._processingContext : processingContext // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double?,x: freezed == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double?,y: freezed == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$CommentResult implements DiagnosticableTreeMixin {

 StringResult? get username; StringResult? get content; StringResult? get time; StringResult? get score; ImageResult? get avatar;
/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommentResultCopyWith<CommentResult> get copyWith => _$CommentResultCopyWithImpl<CommentResult>(this as CommentResult, _$identity);

  /// Serializes this CommentResult to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as CommentResult;
  properties
    ..add(DiagnosticsProperty('type', 'CommentResult'))
    ..add(DiagnosticsProperty('username', _this.username))..add(DiagnosticsProperty('content', _this.content))..add(DiagnosticsProperty('time', _this.time))..add(DiagnosticsProperty('score', _this.score))..add(DiagnosticsProperty('avatar', _this.avatar));
}

@override
bool operator ==(Object other) {
  final _this = this as CommentResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommentResult&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CommentResult;
  return Object.hash(runtimeType,_this.username,_this.content,_this.time,_this.score,_this.avatar);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as CommentResult;
  return 'CommentResult(username: ${_this.username}, content: ${_this.content}, time: ${_this.time}, score: ${_this.score}, avatar: ${_this.avatar})';
}


}

/// @nodoc
abstract mixin class $CommentResultCopyWith<$Res>  {
  factory $CommentResultCopyWith(CommentResult value, $Res Function(CommentResult) _then) = _$CommentResultCopyWithImpl;
@useResult
$Res call({
 StringResult? username, StringResult? content, StringResult? time, StringResult? score, ImageResult? avatar
});


$StringResultCopyWith<$Res>? get username;$StringResultCopyWith<$Res>? get content;$StringResultCopyWith<$Res>? get time;$StringResultCopyWith<$Res>? get score;$ImageResultCopyWith<$Res>? get avatar;

}
/// @nodoc
class _$CommentResultCopyWithImpl<$Res>
    implements $CommentResultCopyWith<$Res> {
  _$CommentResultCopyWithImpl(this._self, this._then);

  final CommentResult _self;
  final $Res Function(CommentResult) _then;

/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? username = freezed,Object? content = freezed,Object? time = freezed,Object? score = freezed,Object? avatar = freezed,}) {
  return _then(CommentResult(
username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as StringResult?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as StringResult?,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as StringResult?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as StringResult?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as ImageResult?,
  ));
}
/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get username {
    if (_self.username == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.username!, (value) {
    return _then(_self.copyWith(username: value));
  });
}/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get content {
    if (_self.content == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.content!, (value) {
    return _then(_self.copyWith(content: value));
  });
}/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get time {
    if (_self.time == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.time!, (value) {
    return _then(_self.copyWith(time: value));
  });
}/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get score {
    if (_self.score == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.score!, (value) {
    return _then(_self.copyWith(score: value));
  });
}/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get avatar {
    if (_self.avatar == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.avatar!, (value) {
    return _then(_self.copyWith(avatar: value));
  });
}
}


/// Adds pattern-matching-related methods to [CommentResult].
extension CommentResultPatterns on CommentResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommentResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommentResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommentResult value)  $default,){
final _that = this;
switch (_that) {
case _CommentResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommentResult value)?  $default,){
final _that = this;
switch (_that) {
case _CommentResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StringResult? username,  StringResult? content,  StringResult? time,  StringResult? score,  ImageResult? avatar)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommentResult() when $default != null:
return $default(_that.username,_that.content,_that.time,_that.score,_that.avatar);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StringResult? username,  StringResult? content,  StringResult? time,  StringResult? score,  ImageResult? avatar)  $default,) {final _that = this;
switch (_that) {
case _CommentResult():
return $default(_that.username,_that.content,_that.time,_that.score,_that.avatar);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StringResult? username,  StringResult? content,  StringResult? time,  StringResult? score,  ImageResult? avatar)?  $default,) {final _that = this;
switch (_that) {
case _CommentResult() when $default != null:
return $default(_that.username,_that.content,_that.time,_that.score,_that.avatar);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _CommentResult with DiagnosticableTreeMixin implements CommentResult {
  const _CommentResult({this.username, this.content, this.time, this.score, this.avatar});
  factory _CommentResult.fromJson(Map<String, dynamic> json) => _$CommentResultFromJson(json);

@override final  StringResult? username;
@override final  StringResult? content;
@override final  StringResult? time;
@override final  StringResult? score;
@override final  ImageResult? avatar;

/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommentResultCopyWith<_CommentResult> get copyWith => __$CommentResultCopyWithImpl<_CommentResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CommentResultToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'CommentResult'))
    ..add(DiagnosticsProperty('username', username))..add(DiagnosticsProperty('content', content))..add(DiagnosticsProperty('time', time))..add(DiagnosticsProperty('score', score))..add(DiagnosticsProperty('avatar', avatar));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommentResult&&(identical(other.username, username) || other.username == username)&&(identical(other.content, content) || other.content == content)&&(identical(other.time, time) || other.time == time)&&(identical(other.score, score) || other.score == score)&&(identical(other.avatar, avatar) || other.avatar == avatar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,username,content,time,score,avatar);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'CommentResult(username: $username, content: $content, time: $time, score: $score, avatar: $avatar)';
}


}

/// @nodoc
abstract mixin class _$CommentResultCopyWith<$Res> implements $CommentResultCopyWith<$Res> {
  factory _$CommentResultCopyWith(_CommentResult value, $Res Function(_CommentResult) _then) = __$CommentResultCopyWithImpl;
@override @useResult
$Res call({
 StringResult? username, StringResult? content, StringResult? time, StringResult? score, ImageResult? avatar
});


@override $StringResultCopyWith<$Res>? get username;@override $StringResultCopyWith<$Res>? get content;@override $StringResultCopyWith<$Res>? get time;@override $StringResultCopyWith<$Res>? get score;@override $ImageResultCopyWith<$Res>? get avatar;

}
/// @nodoc
class __$CommentResultCopyWithImpl<$Res>
    implements _$CommentResultCopyWith<$Res> {
  __$CommentResultCopyWithImpl(this._self, this._then);

  final _CommentResult _self;
  final $Res Function(_CommentResult) _then;

/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? username = freezed,Object? content = freezed,Object? time = freezed,Object? score = freezed,Object? avatar = freezed,}) {
  return _then(_CommentResult(
username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as StringResult?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as StringResult?,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as StringResult?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as StringResult?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as ImageResult?,
  ));
}

/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get username {
    if (_self.username == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.username!, (value) {
    return _then(_self.copyWith(username: value));
  });
}/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get content {
    if (_self.content == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.content!, (value) {
    return _then(_self.copyWith(content: value));
  });
}/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get time {
    if (_self.time == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.time!, (value) {
    return _then(_self.copyWith(time: value));
  });
}/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get score {
    if (_self.score == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.score!, (value) {
    return _then(_self.copyWith(score: value));
  });
}/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get avatar {
    if (_self.avatar == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.avatar!, (value) {
    return _then(_self.copyWith(avatar: value));
  });
}
}


/// @nodoc
mixin _$TagResult implements DiagnosticableTreeMixin {

 StringResult? get text; String? get color; StringResult? get category;
/// Create a copy of TagResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TagResultCopyWith<TagResult> get copyWith => _$TagResultCopyWithImpl<TagResult>(this as TagResult, _$identity);

  /// Serializes this TagResult to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as TagResult;
  properties
    ..add(DiagnosticsProperty('type', 'TagResult'))
    ..add(DiagnosticsProperty('text', _this.text))..add(DiagnosticsProperty('color', _this.color))..add(DiagnosticsProperty('category', _this.category));
}

@override
bool operator ==(Object other) {
  final _this = this as TagResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TagResult&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.category, _this.category) || other.category == _this.category));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TagResult;
  return Object.hash(runtimeType,_this.text,_this.color,_this.category);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as TagResult;
  return 'TagResult(text: ${_this.text}, color: ${_this.color}, category: ${_this.category})';
}


}

/// @nodoc
abstract mixin class $TagResultCopyWith<$Res>  {
  factory $TagResultCopyWith(TagResult value, $Res Function(TagResult) _then) = _$TagResultCopyWithImpl;
@useResult
$Res call({
 StringResult? text, String? color, StringResult? category
});


$StringResultCopyWith<$Res>? get text;$StringResultCopyWith<$Res>? get category;

}
/// @nodoc
class _$TagResultCopyWithImpl<$Res>
    implements $TagResultCopyWith<$Res> {
  _$TagResultCopyWithImpl(this._self, this._then);

  final TagResult _self;
  final $Res Function(TagResult) _then;

/// Create a copy of TagResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = freezed,Object? color = freezed,Object? category = freezed,}) {
  return _then(TagResult(
text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as StringResult?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as StringResult?,
  ));
}
/// Create a copy of TagResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get text {
    if (_self.text == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.text!, (value) {
    return _then(_self.copyWith(text: value));
  });
}/// Create a copy of TagResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}


/// Adds pattern-matching-related methods to [TagResult].
extension TagResultPatterns on TagResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TagResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TagResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TagResult value)  $default,){
final _that = this;
switch (_that) {
case _TagResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TagResult value)?  $default,){
final _that = this;
switch (_that) {
case _TagResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StringResult? text,  String? color,  StringResult? category)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TagResult() when $default != null:
return $default(_that.text,_that.color,_that.category);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StringResult? text,  String? color,  StringResult? category)  $default,) {final _that = this;
switch (_that) {
case _TagResult():
return $default(_that.text,_that.color,_that.category);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StringResult? text,  String? color,  StringResult? category)?  $default,) {final _that = this;
switch (_that) {
case _TagResult() when $default != null:
return $default(_that.text,_that.color,_that.category);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _TagResult with DiagnosticableTreeMixin implements TagResult {
  const _TagResult({this.text, this.color, this.category});
  factory _TagResult.fromJson(Map<String, dynamic> json) => _$TagResultFromJson(json);

@override final  StringResult? text;
@override final  String? color;
@override final  StringResult? category;

/// Create a copy of TagResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TagResultCopyWith<_TagResult> get copyWith => __$TagResultCopyWithImpl<_TagResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TagResultToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'TagResult'))
    ..add(DiagnosticsProperty('text', text))..add(DiagnosticsProperty('color', color))..add(DiagnosticsProperty('category', category));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TagResult&&(identical(other.text, text) || other.text == text)&&(identical(other.color, color) || other.color == color)&&(identical(other.category, category) || other.category == category));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,text,color,category);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'TagResult(text: $text, color: $color, category: $category)';
}


}

/// @nodoc
abstract mixin class _$TagResultCopyWith<$Res> implements $TagResultCopyWith<$Res> {
  factory _$TagResultCopyWith(_TagResult value, $Res Function(_TagResult) _then) = __$TagResultCopyWithImpl;
@override @useResult
$Res call({
 StringResult? text, String? color, StringResult? category
});


@override $StringResultCopyWith<$Res>? get text;@override $StringResultCopyWith<$Res>? get category;

}
/// @nodoc
class __$TagResultCopyWithImpl<$Res>
    implements _$TagResultCopyWith<$Res> {
  __$TagResultCopyWithImpl(this._self, this._then);

  final _TagResult _self;
  final $Res Function(_TagResult) _then;

/// Create a copy of TagResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = freezed,Object? color = freezed,Object? category = freezed,}) {
  return _then(_TagResult(
text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as StringResult?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as StringResult?,
  ));
}

/// Create a copy of TagResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get text {
    if (_self.text == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.text!, (value) {
    return _then(_self.copyWith(text: value));
  });
}/// Create a copy of TagResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}


/// @nodoc
mixin _$EnvResult implements DiagnosticableTreeMixin {

 String? get id; VariableLifetime? get lifetime; String? get value;
/// Create a copy of EnvResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EnvResultCopyWith<EnvResult> get copyWith => _$EnvResultCopyWithImpl<EnvResult>(this as EnvResult, _$identity);

  /// Serializes this EnvResult to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as EnvResult;
  properties
    ..add(DiagnosticsProperty('type', 'EnvResult'))
    ..add(DiagnosticsProperty('id', _this.id))..add(DiagnosticsProperty('lifetime', _this.lifetime))..add(DiagnosticsProperty('value', _this.value));
}

@override
bool operator ==(Object other) {
  final _this = this as EnvResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EnvResult&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.lifetime, _this.lifetime) || other.lifetime == _this.lifetime)&&(identical(other.value, _this.value) || other.value == _this.value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EnvResult;
  return Object.hash(runtimeType,_this.id,_this.lifetime,_this.value);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as EnvResult;
  return 'EnvResult(id: ${_this.id}, lifetime: ${_this.lifetime}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $EnvResultCopyWith<$Res>  {
  factory $EnvResultCopyWith(EnvResult value, $Res Function(EnvResult) _then) = _$EnvResultCopyWithImpl;
@useResult
$Res call({
 String? id, VariableLifetime? lifetime, String? value
});




}
/// @nodoc
class _$EnvResultCopyWithImpl<$Res>
    implements $EnvResultCopyWith<$Res> {
  _$EnvResultCopyWithImpl(this._self, this._then);

  final EnvResult _self;
  final $Res Function(EnvResult) _then;

/// Create a copy of EnvResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? lifetime = freezed,Object? value = freezed,}) {
  return _then(EnvResult(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,lifetime: freezed == lifetime ? _self.lifetime : lifetime // ignore: cast_nullable_to_non_nullable
as VariableLifetime?,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [EnvResult].
extension EnvResultPatterns on EnvResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EnvResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EnvResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EnvResult value)  $default,){
final _that = this;
switch (_that) {
case _EnvResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EnvResult value)?  $default,){
final _that = this;
switch (_that) {
case _EnvResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  VariableLifetime? lifetime,  String? value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EnvResult() when $default != null:
return $default(_that.id,_that.lifetime,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  VariableLifetime? lifetime,  String? value)  $default,) {final _that = this;
switch (_that) {
case _EnvResult():
return $default(_that.id,_that.lifetime,_that.value);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  VariableLifetime? lifetime,  String? value)?  $default,) {final _that = this;
switch (_that) {
case _EnvResult() when $default != null:
return $default(_that.id,_that.lifetime,_that.value);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _EnvResult with DiagnosticableTreeMixin implements EnvResult {
  const _EnvResult({this.id, this.lifetime, this.value});
  factory _EnvResult.fromJson(Map<String, dynamic> json) => _$EnvResultFromJson(json);

@override final  String? id;
@override final  VariableLifetime? lifetime;
@override final  String? value;

/// Create a copy of EnvResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EnvResultCopyWith<_EnvResult> get copyWith => __$EnvResultCopyWithImpl<_EnvResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EnvResultToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'EnvResult'))
    ..add(DiagnosticsProperty('id', id))..add(DiagnosticsProperty('lifetime', lifetime))..add(DiagnosticsProperty('value', value));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EnvResult&&(identical(other.id, id) || other.id == id)&&(identical(other.lifetime, lifetime) || other.lifetime == lifetime)&&(identical(other.value, value) || other.value == value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,lifetime,value);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'EnvResult(id: $id, lifetime: $lifetime, value: $value)';
}


}

/// @nodoc
abstract mixin class _$EnvResultCopyWith<$Res> implements $EnvResultCopyWith<$Res> {
  factory _$EnvResultCopyWith(_EnvResult value, $Res Function(_EnvResult) _then) = __$EnvResultCopyWithImpl;
@override @useResult
$Res call({
 String? id, VariableLifetime? lifetime, String? value
});




}
/// @nodoc
class __$EnvResultCopyWithImpl<$Res>
    implements _$EnvResultCopyWith<$Res> {
  __$EnvResultCopyWithImpl(this._self, this._then);

  final _EnvResult _self;
  final $Res Function(_EnvResult) _then;

/// Create a copy of EnvResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? lifetime = freezed,Object? value = freezed,}) {
  return _then(_EnvResult(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,lifetime: freezed == lifetime ? _self.lifetime : lifetime // ignore: cast_nullable_to_non_nullable
as VariableLifetime?,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ParserError implements DiagnosticableTreeMixin {

 int get code; String get message;
/// Create a copy of ParserError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserErrorCopyWith<ParserError> get copyWith => _$ParserErrorCopyWithImpl<ParserError>(this as ParserError, _$identity);

  /// Serializes this ParserError to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as ParserError;
  properties
    ..add(DiagnosticsProperty('type', 'ParserError'))
    ..add(DiagnosticsProperty('code', _this.code))..add(DiagnosticsProperty('message', _this.message));
}

@override
bool operator ==(Object other) {
  final _this = this as ParserError;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserError&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ParserError;
  return Object.hash(runtimeType,_this.code,_this.message);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as ParserError;
  return 'ParserError(code: ${_this.code}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $ParserErrorCopyWith<$Res>  {
  factory $ParserErrorCopyWith(ParserError value, $Res Function(ParserError) _then) = _$ParserErrorCopyWithImpl;
@useResult
$Res call({
 int code, String message
});




}
/// @nodoc
class _$ParserErrorCopyWithImpl<$Res>
    implements $ParserErrorCopyWith<$Res> {
  _$ParserErrorCopyWithImpl(this._self, this._then);

  final ParserError _self;
  final $Res Function(ParserError) _then;

/// Create a copy of ParserError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? message = null,}) {
  return _then(ParserError(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ParserError].
extension ParserErrorPatterns on ParserError {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParserError value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParserError() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParserError value)  $default,){
final _that = this;
switch (_that) {
case _ParserError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParserError value)?  $default,){
final _that = this;
switch (_that) {
case _ParserError() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int code,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParserError() when $default != null:
return $default(_that.code,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int code,  String message)  $default,) {final _that = this;
switch (_that) {
case _ParserError():
return $default(_that.code,_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int code,  String message)?  $default,) {final _that = this;
switch (_that) {
case _ParserError() when $default != null:
return $default(_that.code,_that.message);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ParserError with DiagnosticableTreeMixin implements ParserError {
  const _ParserError({required this.code, required this.message});
  factory _ParserError.fromJson(Map<String, dynamic> json) => _$ParserErrorFromJson(json);

@override final  int code;
@override final  String message;

/// Create a copy of ParserError
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParserErrorCopyWith<_ParserError> get copyWith => __$ParserErrorCopyWithImpl<_ParserError>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ParserErrorToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ParserError'))
    ..add(DiagnosticsProperty('code', code))..add(DiagnosticsProperty('message', message));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParserError&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,message);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ParserError(code: $code, message: $message)';
}


}

/// @nodoc
abstract mixin class _$ParserErrorCopyWith<$Res> implements $ParserErrorCopyWith<$Res> {
  factory _$ParserErrorCopyWith(_ParserError value, $Res Function(_ParserError) _then) = __$ParserErrorCopyWithImpl;
@override @useResult
$Res call({
 int code, String message
});




}
/// @nodoc
class __$ParserErrorCopyWithImpl<$Res>
    implements _$ParserErrorCopyWith<$Res> {
  __$ParserErrorCopyWithImpl(this._self, this._then);

  final _ParserError _self;
  final $Res Function(_ParserError) _then;

/// Create a copy of ParserError
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? message = null,}) {
  return _then(_ParserError(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
