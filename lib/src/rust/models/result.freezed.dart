// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AutoCompleteResult {

 List<AutoCompleteResultItem> get items; bool? get isSuccess; StringResult? get failMessage; List<EnvResult> get envs; ParserEnvironmentPatch get environment; List<ParseError> get errors;
/// Create a copy of AutoCompleteResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutoCompleteResultCopyWith<AutoCompleteResult> get copyWith => _$AutoCompleteResultCopyWithImpl<AutoCompleteResult>(this as AutoCompleteResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AutoCompleteResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutoCompleteResult&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.isSuccess, _this.isSuccess) || other.isSuccess == _this.isSuccess)&&(identical(other.failMessage, _this.failMessage) || other.failMessage == _this.failMessage)&&const DeepCollectionEquality().equals(other.envs, _this.envs)&&(identical(other.environment, _this.environment) || other.environment == _this.environment)&&const DeepCollectionEquality().equals(other.errors, _this.errors));
}


@override
int get hashCode {
  final _this = this as AutoCompleteResult;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.isSuccess,_this.failMessage,const DeepCollectionEquality().hash(_this.envs),_this.environment,const DeepCollectionEquality().hash(_this.errors));
}

@override
String toString() {
  final _this = this as AutoCompleteResult;
  return 'AutoCompleteResult(items: ${_this.items}, isSuccess: ${_this.isSuccess}, failMessage: ${_this.failMessage}, envs: ${_this.envs}, environment: ${_this.environment}, errors: ${_this.errors})';
}


}

/// @nodoc
abstract mixin class $AutoCompleteResultCopyWith<$Res>  {
  factory $AutoCompleteResultCopyWith(AutoCompleteResult value, $Res Function(AutoCompleteResult) _then) = _$AutoCompleteResultCopyWithImpl;
@useResult
$Res call({
 List<AutoCompleteResultItem> items, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, ParserEnvironmentPatch environment, List<ParseError> errors
});


$StringResultCopyWith<$Res>? get failMessage;$ParserEnvironmentPatchCopyWith<$Res> get environment;

}
/// @nodoc
class _$AutoCompleteResultCopyWithImpl<$Res>
    implements $AutoCompleteResultCopyWith<$Res> {
  _$AutoCompleteResultCopyWithImpl(this._self, this._then);

  final AutoCompleteResult _self;
  final $Res Function(AutoCompleteResult) _then;

/// Create a copy of AutoCompleteResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? environment = null,Object? errors = null,}) {
  return _then(AutoCompleteResult(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<AutoCompleteResultItem>,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self.envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as ParserEnvironmentPatch,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParseError>,
  ));
}
/// Create a copy of AutoCompleteResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get failMessage {
    if (_self.failMessage == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.failMessage!, (value) {
    return _then(_self.copyWith(failMessage: value));
  });
}/// Create a copy of AutoCompleteResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParserEnvironmentPatchCopyWith<$Res> get environment {
  
  return $ParserEnvironmentPatchCopyWith<$Res>(_self.environment, (value) {
    return _then(_self.copyWith(environment: value));
  });
}
}


/// Adds pattern-matching-related methods to [AutoCompleteResult].
extension AutoCompleteResultPatterns on AutoCompleteResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AutoCompleteResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AutoCompleteResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AutoCompleteResult value)  $default,){
final _that = this;
switch (_that) {
case _AutoCompleteResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AutoCompleteResult value)?  $default,){
final _that = this;
switch (_that) {
case _AutoCompleteResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AutoCompleteResultItem> items,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  ParserEnvironmentPatch environment,  List<ParseError> errors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AutoCompleteResult() when $default != null:
return $default(_that.items,_that.isSuccess,_that.failMessage,_that.envs,_that.environment,_that.errors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AutoCompleteResultItem> items,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  ParserEnvironmentPatch environment,  List<ParseError> errors)  $default,) {final _that = this;
switch (_that) {
case _AutoCompleteResult():
return $default(_that.items,_that.isSuccess,_that.failMessage,_that.envs,_that.environment,_that.errors);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AutoCompleteResultItem> items,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  ParserEnvironmentPatch environment,  List<ParseError> errors)?  $default,) {final _that = this;
switch (_that) {
case _AutoCompleteResult() when $default != null:
return $default(_that.items,_that.isSuccess,_that.failMessage,_that.envs,_that.environment,_that.errors);case _:
  return null;

}
}

}

/// @nodoc


class _AutoCompleteResult implements AutoCompleteResult {
  const _AutoCompleteResult({required  List<AutoCompleteResultItem> items, this.isSuccess, this.failMessage, required  List<EnvResult> envs, required this.environment, required  List<ParseError> errors}): _items = items,_envs = envs,_errors = errors;
  

 final  List<AutoCompleteResultItem> _items;
@override List<AutoCompleteResultItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  bool? isSuccess;
@override final  StringResult? failMessage;
 final  List<EnvResult> _envs;
@override List<EnvResult> get envs {
  if (_envs is EqualUnmodifiableListView) return _envs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_envs);
}

@override final  ParserEnvironmentPatch environment;
 final  List<ParseError> _errors;
@override List<ParseError> get errors {
  if (_errors is EqualUnmodifiableListView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_errors);
}


/// Create a copy of AutoCompleteResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutoCompleteResultCopyWith<_AutoCompleteResult> get copyWith => __$AutoCompleteResultCopyWithImpl<_AutoCompleteResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutoCompleteResult&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.isSuccess, isSuccess) || other.isSuccess == isSuccess)&&(identical(other.failMessage, failMessage) || other.failMessage == failMessage)&&const DeepCollectionEquality().equals(other.envs, _envs)&&(identical(other.environment, environment) || other.environment == environment)&&const DeepCollectionEquality().equals(other.errors, _errors));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),isSuccess,failMessage,const DeepCollectionEquality().hash(_envs),environment,const DeepCollectionEquality().hash(_errors));
}

@override
String toString() {
    return 'AutoCompleteResult(items: $items, isSuccess: $isSuccess, failMessage: $failMessage, envs: $envs, environment: $environment, errors: $errors)';
}


}

/// @nodoc
abstract mixin class _$AutoCompleteResultCopyWith<$Res> implements $AutoCompleteResultCopyWith<$Res> {
  factory _$AutoCompleteResultCopyWith(_AutoCompleteResult value, $Res Function(_AutoCompleteResult) _then) = __$AutoCompleteResultCopyWithImpl;
@override @useResult
$Res call({
 List<AutoCompleteResultItem> items, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, ParserEnvironmentPatch environment, List<ParseError> errors
});


@override $StringResultCopyWith<$Res>? get failMessage;@override $ParserEnvironmentPatchCopyWith<$Res> get environment;

}
/// @nodoc
class __$AutoCompleteResultCopyWithImpl<$Res>
    implements _$AutoCompleteResultCopyWith<$Res> {
  __$AutoCompleteResultCopyWithImpl(this._self, this._then);

  final _AutoCompleteResult _self;
  final $Res Function(_AutoCompleteResult) _then;

/// Create a copy of AutoCompleteResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? environment = null,Object? errors = null,}) {
  return _then(_AutoCompleteResult(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<AutoCompleteResultItem>,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self._envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as ParserEnvironmentPatch,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParseError>,
  ));
}

/// Create a copy of AutoCompleteResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get failMessage {
    if (_self.failMessage == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.failMessage!, (value) {
    return _then(_self.copyWith(failMessage: value));
  });
}/// Create a copy of AutoCompleteResult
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
mixin _$AutoCompleteResultItem {

 String? get title; String? get subtitle; String? get complete;
/// Create a copy of AutoCompleteResultItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutoCompleteResultItemCopyWith<AutoCompleteResultItem> get copyWith => _$AutoCompleteResultItemCopyWithImpl<AutoCompleteResultItem>(this as AutoCompleteResultItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AutoCompleteResultItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutoCompleteResultItem&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.complete, _this.complete) || other.complete == _this.complete));
}


@override
int get hashCode {
  final _this = this as AutoCompleteResultItem;
  return Object.hash(runtimeType,_this.title,_this.subtitle,_this.complete);
}

@override
String toString() {
  final _this = this as AutoCompleteResultItem;
  return 'AutoCompleteResultItem(title: ${_this.title}, subtitle: ${_this.subtitle}, complete: ${_this.complete})';
}


}

/// @nodoc
abstract mixin class $AutoCompleteResultItemCopyWith<$Res>  {
  factory $AutoCompleteResultItemCopyWith(AutoCompleteResultItem value, $Res Function(AutoCompleteResultItem) _then) = _$AutoCompleteResultItemCopyWithImpl;
@useResult
$Res call({
 String? title, String? subtitle, String? complete
});




}
/// @nodoc
class _$AutoCompleteResultItemCopyWithImpl<$Res>
    implements $AutoCompleteResultItemCopyWith<$Res> {
  _$AutoCompleteResultItemCopyWithImpl(this._self, this._then);

  final AutoCompleteResultItem _self;
  final $Res Function(AutoCompleteResultItem) _then;

/// Create a copy of AutoCompleteResultItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? subtitle = freezed,Object? complete = freezed,}) {
  return _then(AutoCompleteResultItem(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,complete: freezed == complete ? _self.complete : complete // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AutoCompleteResultItem].
extension AutoCompleteResultItemPatterns on AutoCompleteResultItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AutoCompleteResultItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AutoCompleteResultItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AutoCompleteResultItem value)  $default,){
final _that = this;
switch (_that) {
case _AutoCompleteResultItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AutoCompleteResultItem value)?  $default,){
final _that = this;
switch (_that) {
case _AutoCompleteResultItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? title,  String? subtitle,  String? complete)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AutoCompleteResultItem() when $default != null:
return $default(_that.title,_that.subtitle,_that.complete);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? title,  String? subtitle,  String? complete)  $default,) {final _that = this;
switch (_that) {
case _AutoCompleteResultItem():
return $default(_that.title,_that.subtitle,_that.complete);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? title,  String? subtitle,  String? complete)?  $default,) {final _that = this;
switch (_that) {
case _AutoCompleteResultItem() when $default != null:
return $default(_that.title,_that.subtitle,_that.complete);case _:
  return null;

}
}

}

/// @nodoc


class _AutoCompleteResultItem implements AutoCompleteResultItem {
  const _AutoCompleteResultItem({this.title, this.subtitle, this.complete});
  

@override final  String? title;
@override final  String? subtitle;
@override final  String? complete;

/// Create a copy of AutoCompleteResultItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutoCompleteResultItemCopyWith<_AutoCompleteResultItem> get copyWith => __$AutoCompleteResultItemCopyWithImpl<_AutoCompleteResultItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutoCompleteResultItem&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.complete, complete) || other.complete == complete));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,subtitle,complete);
}

@override
String toString() {
    return 'AutoCompleteResultItem(title: $title, subtitle: $subtitle, complete: $complete)';
}


}

/// @nodoc
abstract mixin class _$AutoCompleteResultItemCopyWith<$Res> implements $AutoCompleteResultItemCopyWith<$Res> {
  factory _$AutoCompleteResultItemCopyWith(_AutoCompleteResultItem value, $Res Function(_AutoCompleteResultItem) _then) = __$AutoCompleteResultItemCopyWithImpl;
@override @useResult
$Res call({
 String? title, String? subtitle, String? complete
});




}
/// @nodoc
class __$AutoCompleteResultItemCopyWithImpl<$Res>
    implements _$AutoCompleteResultItemCopyWith<$Res> {
  __$AutoCompleteResultItemCopyWithImpl(this._self, this._then);

  final _AutoCompleteResultItem _self;
  final $Res Function(_AutoCompleteResultItem) _then;

/// Create a copy of AutoCompleteResultItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? subtitle = freezed,Object? complete = freezed,}) {
  return _then(_AutoCompleteResultItem(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,complete: freezed == complete ? _self.complete : complete // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$CommentResult {

 StringResult? get username; StringResult? get content; StringResult? get time; StringResult? get score; ImageResult? get avatar;
/// Create a copy of CommentResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommentResultCopyWith<CommentResult> get copyWith => _$CommentResultCopyWithImpl<CommentResult>(this as CommentResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CommentResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommentResult&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar));
}


@override
int get hashCode {
  final _this = this as CommentResult;
  return Object.hash(runtimeType,_this.username,_this.content,_this.time,_this.score,_this.avatar);
}

@override
String toString() {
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


class _CommentResult implements CommentResult {
  const _CommentResult({this.username, this.content, this.time, this.score, this.avatar});
  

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
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommentResult&&(identical(other.username, username) || other.username == username)&&(identical(other.content, content) || other.content == content)&&(identical(other.time, time) || other.time == time)&&(identical(other.score, score) || other.score == score)&&(identical(other.avatar, avatar) || other.avatar == avatar));
}


@override
int get hashCode {
    return Object.hash(runtimeType,username,content,time,score,avatar);
}

@override
String toString() {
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
mixin _$EnvResult {

 String get id; VariableLifetime get lifetime; String? get value;
/// Create a copy of EnvResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EnvResultCopyWith<EnvResult> get copyWith => _$EnvResultCopyWithImpl<EnvResult>(this as EnvResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EnvResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EnvResult&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.lifetime, _this.lifetime) || other.lifetime == _this.lifetime)&&(identical(other.value, _this.value) || other.value == _this.value));
}


@override
int get hashCode {
  final _this = this as EnvResult;
  return Object.hash(runtimeType,_this.id,_this.lifetime,_this.value);
}

@override
String toString() {
  final _this = this as EnvResult;
  return 'EnvResult(id: ${_this.id}, lifetime: ${_this.lifetime}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $EnvResultCopyWith<$Res>  {
  factory $EnvResultCopyWith(EnvResult value, $Res Function(EnvResult) _then) = _$EnvResultCopyWithImpl;
@useResult
$Res call({
 String id, VariableLifetime lifetime, String? value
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? lifetime = null,Object? value = freezed,}) {
  return _then(EnvResult(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,lifetime: null == lifetime ? _self.lifetime : lifetime // ignore: cast_nullable_to_non_nullable
as VariableLifetime,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  VariableLifetime lifetime,  String? value)?  $default,{required TResult orElse(),}) {final _that = this;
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  VariableLifetime lifetime,  String? value)  $default,) {final _that = this;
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  VariableLifetime lifetime,  String? value)?  $default,) {final _that = this;
switch (_that) {
case _EnvResult() when $default != null:
return $default(_that.id,_that.lifetime,_that.value);case _:
  return null;

}
}

}

/// @nodoc


class _EnvResult implements EnvResult {
  const _EnvResult({required this.id, required this.lifetime, this.value});
  

@override final  String id;
@override final  VariableLifetime lifetime;
@override final  String? value;

/// Create a copy of EnvResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EnvResultCopyWith<_EnvResult> get copyWith => __$EnvResultCopyWithImpl<_EnvResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EnvResult&&(identical(other.id, id) || other.id == id)&&(identical(other.lifetime, lifetime) || other.lifetime == lifetime)&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,lifetime,value);
}

@override
String toString() {
    return 'EnvResult(id: $id, lifetime: $lifetime, value: $value)';
}


}

/// @nodoc
abstract mixin class _$EnvResultCopyWith<$Res> implements $EnvResultCopyWith<$Res> {
  factory _$EnvResultCopyWith(_EnvResult value, $Res Function(_EnvResult) _then) = __$EnvResultCopyWithImpl;
@override @useResult
$Res call({
 String id, VariableLifetime lifetime, String? value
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? lifetime = null,Object? value = freezed,}) {
  return _then(_EnvResult(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,lifetime: null == lifetime ? _self.lifetime : lifetime // ignore: cast_nullable_to_non_nullable
as VariableLifetime,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$GalleryGroupItem {

 DocumentFragment? get parentData; StringResult? get title; int? get imageCount; ImageResult? get previewImage; String? get target;
/// Create a copy of GalleryGroupItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GalleryGroupItemCopyWith<GalleryGroupItem> get copyWith => _$GalleryGroupItemCopyWithImpl<GalleryGroupItem>(this as GalleryGroupItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GalleryGroupItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GalleryGroupItem&&(identical(other.parentData, _this.parentData) || other.parentData == _this.parentData)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.previewImage, _this.previewImage) || other.previewImage == _this.previewImage)&&(identical(other.target, _this.target) || other.target == _this.target));
}


@override
int get hashCode {
  final _this = this as GalleryGroupItem;
  return Object.hash(runtimeType,_this.parentData,_this.title,_this.imageCount,_this.previewImage,_this.target);
}

@override
String toString() {
  final _this = this as GalleryGroupItem;
  return 'GalleryGroupItem(parentData: ${_this.parentData}, title: ${_this.title}, imageCount: ${_this.imageCount}, previewImage: ${_this.previewImage}, target: ${_this.target})';
}


}

/// @nodoc
abstract mixin class $GalleryGroupItemCopyWith<$Res>  {
  factory $GalleryGroupItemCopyWith(GalleryGroupItem value, $Res Function(GalleryGroupItem) _then) = _$GalleryGroupItemCopyWithImpl;
@useResult
$Res call({
 DocumentFragment? parentData, StringResult? title, int? imageCount, ImageResult? previewImage, String? target
});


$DocumentFragmentCopyWith<$Res>? get parentData;$StringResultCopyWith<$Res>? get title;$ImageResultCopyWith<$Res>? get previewImage;

}
/// @nodoc
class _$GalleryGroupItemCopyWithImpl<$Res>
    implements $GalleryGroupItemCopyWith<$Res> {
  _$GalleryGroupItemCopyWithImpl(this._self, this._then);

  final GalleryGroupItem _self;
  final $Res Function(GalleryGroupItem) _then;

/// Create a copy of GalleryGroupItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? parentData = freezed,Object? title = freezed,Object? imageCount = freezed,Object? previewImage = freezed,Object? target = freezed,}) {
  return _then(GalleryGroupItem(
parentData: freezed == parentData ? _self.parentData : parentData // ignore: cast_nullable_to_non_nullable
as DocumentFragment?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringResult?,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,previewImage: freezed == previewImage ? _self.previewImage : previewImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of GalleryGroupItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DocumentFragmentCopyWith<$Res>? get parentData {
    if (_self.parentData == null) {
    return null;
  }

  return $DocumentFragmentCopyWith<$Res>(_self.parentData!, (value) {
    return _then(_self.copyWith(parentData: value));
  });
}/// Create a copy of GalleryGroupItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get title {
    if (_self.title == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.title!, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of GalleryGroupItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get previewImage {
    if (_self.previewImage == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.previewImage!, (value) {
    return _then(_self.copyWith(previewImage: value));
  });
}
}


/// Adds pattern-matching-related methods to [GalleryGroupItem].
extension GalleryGroupItemPatterns on GalleryGroupItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GalleryGroupItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GalleryGroupItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GalleryGroupItem value)  $default,){
final _that = this;
switch (_that) {
case _GalleryGroupItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GalleryGroupItem value)?  $default,){
final _that = this;
switch (_that) {
case _GalleryGroupItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentFragment? parentData,  StringResult? title,  int? imageCount,  ImageResult? previewImage,  String? target)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GalleryGroupItem() when $default != null:
return $default(_that.parentData,_that.title,_that.imageCount,_that.previewImage,_that.target);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentFragment? parentData,  StringResult? title,  int? imageCount,  ImageResult? previewImage,  String? target)  $default,) {final _that = this;
switch (_that) {
case _GalleryGroupItem():
return $default(_that.parentData,_that.title,_that.imageCount,_that.previewImage,_that.target);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentFragment? parentData,  StringResult? title,  int? imageCount,  ImageResult? previewImage,  String? target)?  $default,) {final _that = this;
switch (_that) {
case _GalleryGroupItem() when $default != null:
return $default(_that.parentData,_that.title,_that.imageCount,_that.previewImage,_that.target);case _:
  return null;

}
}

}

/// @nodoc


class _GalleryGroupItem implements GalleryGroupItem {
  const _GalleryGroupItem({this.parentData, this.title, this.imageCount, this.previewImage, this.target});
  

@override final  DocumentFragment? parentData;
@override final  StringResult? title;
@override final  int? imageCount;
@override final  ImageResult? previewImage;
@override final  String? target;

/// Create a copy of GalleryGroupItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GalleryGroupItemCopyWith<_GalleryGroupItem> get copyWith => __$GalleryGroupItemCopyWithImpl<_GalleryGroupItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GalleryGroupItem&&(identical(other.parentData, parentData) || other.parentData == parentData)&&(identical(other.title, title) || other.title == title)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.previewImage, previewImage) || other.previewImage == previewImage)&&(identical(other.target, target) || other.target == target));
}


@override
int get hashCode {
    return Object.hash(runtimeType,parentData,title,imageCount,previewImage,target);
}

@override
String toString() {
    return 'GalleryGroupItem(parentData: $parentData, title: $title, imageCount: $imageCount, previewImage: $previewImage, target: $target)';
}


}

/// @nodoc
abstract mixin class _$GalleryGroupItemCopyWith<$Res> implements $GalleryGroupItemCopyWith<$Res> {
  factory _$GalleryGroupItemCopyWith(_GalleryGroupItem value, $Res Function(_GalleryGroupItem) _then) = __$GalleryGroupItemCopyWithImpl;
@override @useResult
$Res call({
 DocumentFragment? parentData, StringResult? title, int? imageCount, ImageResult? previewImage, String? target
});


@override $DocumentFragmentCopyWith<$Res>? get parentData;@override $StringResultCopyWith<$Res>? get title;@override $ImageResultCopyWith<$Res>? get previewImage;

}
/// @nodoc
class __$GalleryGroupItemCopyWithImpl<$Res>
    implements _$GalleryGroupItemCopyWith<$Res> {
  __$GalleryGroupItemCopyWithImpl(this._self, this._then);

  final _GalleryGroupItem _self;
  final $Res Function(_GalleryGroupItem) _then;

/// Create a copy of GalleryGroupItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? parentData = freezed,Object? title = freezed,Object? imageCount = freezed,Object? previewImage = freezed,Object? target = freezed,}) {
  return _then(_GalleryGroupItem(
parentData: freezed == parentData ? _self.parentData : parentData // ignore: cast_nullable_to_non_nullable
as DocumentFragment?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringResult?,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,previewImage: freezed == previewImage ? _self.previewImage : previewImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of GalleryGroupItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DocumentFragmentCopyWith<$Res>? get parentData {
    if (_self.parentData == null) {
    return null;
  }

  return $DocumentFragmentCopyWith<$Res>(_self.parentData!, (value) {
    return _then(_self.copyWith(parentData: value));
  });
}/// Create a copy of GalleryGroupItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get title {
    if (_self.title == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.title!, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of GalleryGroupItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get previewImage {
    if (_self.previewImage == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.previewImage!, (value) {
    return _then(_self.copyWith(previewImage: value));
  });
}
}

/// @nodoc
mixin _$GalleryParserResult {

 StringResult? get title; StringResult? get subtitle; StringResult? get language; StringResult? get uploadTime; StringResult? get description; double? get star; int? get imageCount; int? get pageCount; int? get countPerPage; ImageResult? get coverImage; List<GalleryPreviewItem> get previews; List<GalleryGroupItem> get groups; List<TagResult> get tags; List<TagResult> get badges; List<CommentResult> get comments; String? get nextPage; bool? get isSuccess; StringResult? get failMessage; List<EnvResult> get envs; ParserEnvironmentPatch get environment; List<ParseError> get errors;
/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GalleryParserResultCopyWith<GalleryParserResult> get copyWith => _$GalleryParserResultCopyWithImpl<GalleryParserResult>(this as GalleryParserResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GalleryParserResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GalleryParserResult&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.uploadTime, _this.uploadTime) || other.uploadTime == _this.uploadTime)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.star, _this.star) || other.star == _this.star)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.pageCount, _this.pageCount) || other.pageCount == _this.pageCount)&&(identical(other.countPerPage, _this.countPerPage) || other.countPerPage == _this.countPerPage)&&(identical(other.coverImage, _this.coverImage) || other.coverImage == _this.coverImage)&&const DeepCollectionEquality().equals(other.previews, _this.previews)&&const DeepCollectionEquality().equals(other.groups, _this.groups)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&const DeepCollectionEquality().equals(other.badges, _this.badges)&&const DeepCollectionEquality().equals(other.comments, _this.comments)&&(identical(other.nextPage, _this.nextPage) || other.nextPage == _this.nextPage)&&(identical(other.isSuccess, _this.isSuccess) || other.isSuccess == _this.isSuccess)&&(identical(other.failMessage, _this.failMessage) || other.failMessage == _this.failMessage)&&const DeepCollectionEquality().equals(other.envs, _this.envs)&&(identical(other.environment, _this.environment) || other.environment == _this.environment)&&const DeepCollectionEquality().equals(other.errors, _this.errors));
}


@override
int get hashCode {
  final _this = this as GalleryParserResult;
  return Object.hashAll([runtimeType,_this.title,_this.subtitle,_this.language,_this.uploadTime,_this.description,_this.star,_this.imageCount,_this.pageCount,_this.countPerPage,_this.coverImage,const DeepCollectionEquality().hash(_this.previews),const DeepCollectionEquality().hash(_this.groups),const DeepCollectionEquality().hash(_this.tags),const DeepCollectionEquality().hash(_this.badges),const DeepCollectionEquality().hash(_this.comments),_this.nextPage,_this.isSuccess,_this.failMessage,const DeepCollectionEquality().hash(_this.envs),_this.environment,const DeepCollectionEquality().hash(_this.errors)]);
}

@override
String toString() {
  final _this = this as GalleryParserResult;
  return 'GalleryParserResult(title: ${_this.title}, subtitle: ${_this.subtitle}, language: ${_this.language}, uploadTime: ${_this.uploadTime}, description: ${_this.description}, star: ${_this.star}, imageCount: ${_this.imageCount}, pageCount: ${_this.pageCount}, countPerPage: ${_this.countPerPage}, coverImage: ${_this.coverImage}, previews: ${_this.previews}, groups: ${_this.groups}, tags: ${_this.tags}, badges: ${_this.badges}, comments: ${_this.comments}, nextPage: ${_this.nextPage}, isSuccess: ${_this.isSuccess}, failMessage: ${_this.failMessage}, envs: ${_this.envs}, environment: ${_this.environment}, errors: ${_this.errors})';
}


}

/// @nodoc
abstract mixin class $GalleryParserResultCopyWith<$Res>  {
  factory $GalleryParserResultCopyWith(GalleryParserResult value, $Res Function(GalleryParserResult) _then) = _$GalleryParserResultCopyWithImpl;
@useResult
$Res call({
 StringResult? title, StringResult? subtitle, StringResult? language, StringResult? uploadTime, StringResult? description, double? star, int? imageCount, int? pageCount, int? countPerPage, ImageResult? coverImage, List<GalleryPreviewItem> previews, List<GalleryGroupItem> groups, List<TagResult> tags, List<TagResult> badges, List<CommentResult> comments, String? nextPage, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, ParserEnvironmentPatch environment, List<ParseError> errors
});


$StringResultCopyWith<$Res>? get title;$StringResultCopyWith<$Res>? get subtitle;$StringResultCopyWith<$Res>? get language;$StringResultCopyWith<$Res>? get uploadTime;$StringResultCopyWith<$Res>? get description;$ImageResultCopyWith<$Res>? get coverImage;$StringResultCopyWith<$Res>? get failMessage;$ParserEnvironmentPatchCopyWith<$Res> get environment;

}
/// @nodoc
class _$GalleryParserResultCopyWithImpl<$Res>
    implements $GalleryParserResultCopyWith<$Res> {
  _$GalleryParserResultCopyWithImpl(this._self, this._then);

  final GalleryParserResult _self;
  final $Res Function(GalleryParserResult) _then;

/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? subtitle = freezed,Object? language = freezed,Object? uploadTime = freezed,Object? description = freezed,Object? star = freezed,Object? imageCount = freezed,Object? pageCount = freezed,Object? countPerPage = freezed,Object? coverImage = freezed,Object? previews = null,Object? groups = null,Object? tags = null,Object? badges = null,Object? comments = null,Object? nextPage = freezed,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? environment = null,Object? errors = null,}) {
  return _then(GalleryParserResult(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringResult?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as StringResult?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as StringResult?,uploadTime: freezed == uploadTime ? _self.uploadTime : uploadTime // ignore: cast_nullable_to_non_nullable
as StringResult?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as StringResult?,star: freezed == star ? _self.star : star // ignore: cast_nullable_to_non_nullable
as double?,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,countPerPage: freezed == countPerPage ? _self.countPerPage : countPerPage // ignore: cast_nullable_to_non_nullable
as int?,coverImage: freezed == coverImage ? _self.coverImage : coverImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,previews: null == previews ? _self.previews : previews // ignore: cast_nullable_to_non_nullable
as List<GalleryPreviewItem>,groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<GalleryGroupItem>,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<TagResult>,badges: null == badges ? _self.badges : badges // ignore: cast_nullable_to_non_nullable
as List<TagResult>,comments: null == comments ? _self.comments : comments // ignore: cast_nullable_to_non_nullable
as List<CommentResult>,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as String?,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self.envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as ParserEnvironmentPatch,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParseError>,
  ));
}
/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get title {
    if (_self.title == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.title!, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get subtitle {
    if (_self.subtitle == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.subtitle!, (value) {
    return _then(_self.copyWith(subtitle: value));
  });
}/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get language {
    if (_self.language == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.language!, (value) {
    return _then(_self.copyWith(language: value));
  });
}/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get uploadTime {
    if (_self.uploadTime == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.uploadTime!, (value) {
    return _then(_self.copyWith(uploadTime: value));
  });
}/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get description {
    if (_self.description == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.description!, (value) {
    return _then(_self.copyWith(description: value));
  });
}/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get coverImage {
    if (_self.coverImage == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.coverImage!, (value) {
    return _then(_self.copyWith(coverImage: value));
  });
}/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get failMessage {
    if (_self.failMessage == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.failMessage!, (value) {
    return _then(_self.copyWith(failMessage: value));
  });
}/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParserEnvironmentPatchCopyWith<$Res> get environment {
  
  return $ParserEnvironmentPatchCopyWith<$Res>(_self.environment, (value) {
    return _then(_self.copyWith(environment: value));
  });
}
}


/// Adds pattern-matching-related methods to [GalleryParserResult].
extension GalleryParserResultPatterns on GalleryParserResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GalleryParserResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GalleryParserResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GalleryParserResult value)  $default,){
final _that = this;
switch (_that) {
case _GalleryParserResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GalleryParserResult value)?  $default,){
final _that = this;
switch (_that) {
case _GalleryParserResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StringResult? title,  StringResult? subtitle,  StringResult? language,  StringResult? uploadTime,  StringResult? description,  double? star,  int? imageCount,  int? pageCount,  int? countPerPage,  ImageResult? coverImage,  List<GalleryPreviewItem> previews,  List<GalleryGroupItem> groups,  List<TagResult> tags,  List<TagResult> badges,  List<CommentResult> comments,  String? nextPage,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  ParserEnvironmentPatch environment,  List<ParseError> errors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GalleryParserResult() when $default != null:
return $default(_that.title,_that.subtitle,_that.language,_that.uploadTime,_that.description,_that.star,_that.imageCount,_that.pageCount,_that.countPerPage,_that.coverImage,_that.previews,_that.groups,_that.tags,_that.badges,_that.comments,_that.nextPage,_that.isSuccess,_that.failMessage,_that.envs,_that.environment,_that.errors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StringResult? title,  StringResult? subtitle,  StringResult? language,  StringResult? uploadTime,  StringResult? description,  double? star,  int? imageCount,  int? pageCount,  int? countPerPage,  ImageResult? coverImage,  List<GalleryPreviewItem> previews,  List<GalleryGroupItem> groups,  List<TagResult> tags,  List<TagResult> badges,  List<CommentResult> comments,  String? nextPage,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  ParserEnvironmentPatch environment,  List<ParseError> errors)  $default,) {final _that = this;
switch (_that) {
case _GalleryParserResult():
return $default(_that.title,_that.subtitle,_that.language,_that.uploadTime,_that.description,_that.star,_that.imageCount,_that.pageCount,_that.countPerPage,_that.coverImage,_that.previews,_that.groups,_that.tags,_that.badges,_that.comments,_that.nextPage,_that.isSuccess,_that.failMessage,_that.envs,_that.environment,_that.errors);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StringResult? title,  StringResult? subtitle,  StringResult? language,  StringResult? uploadTime,  StringResult? description,  double? star,  int? imageCount,  int? pageCount,  int? countPerPage,  ImageResult? coverImage,  List<GalleryPreviewItem> previews,  List<GalleryGroupItem> groups,  List<TagResult> tags,  List<TagResult> badges,  List<CommentResult> comments,  String? nextPage,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  ParserEnvironmentPatch environment,  List<ParseError> errors)?  $default,) {final _that = this;
switch (_that) {
case _GalleryParserResult() when $default != null:
return $default(_that.title,_that.subtitle,_that.language,_that.uploadTime,_that.description,_that.star,_that.imageCount,_that.pageCount,_that.countPerPage,_that.coverImage,_that.previews,_that.groups,_that.tags,_that.badges,_that.comments,_that.nextPage,_that.isSuccess,_that.failMessage,_that.envs,_that.environment,_that.errors);case _:
  return null;

}
}

}

/// @nodoc


class _GalleryParserResult implements GalleryParserResult {
  const _GalleryParserResult({this.title, this.subtitle, this.language, this.uploadTime, this.description, this.star, this.imageCount, this.pageCount, this.countPerPage, this.coverImage, required  List<GalleryPreviewItem> previews, required  List<GalleryGroupItem> groups, required  List<TagResult> tags, required  List<TagResult> badges, required  List<CommentResult> comments, this.nextPage, this.isSuccess, this.failMessage, required  List<EnvResult> envs, required this.environment, required  List<ParseError> errors}): _previews = previews,_groups = groups,_tags = tags,_badges = badges,_comments = comments,_envs = envs,_errors = errors;
  

@override final  StringResult? title;
@override final  StringResult? subtitle;
@override final  StringResult? language;
@override final  StringResult? uploadTime;
@override final  StringResult? description;
@override final  double? star;
@override final  int? imageCount;
@override final  int? pageCount;
@override final  int? countPerPage;
@override final  ImageResult? coverImage;
 final  List<GalleryPreviewItem> _previews;
@override List<GalleryPreviewItem> get previews {
  if (_previews is EqualUnmodifiableListView) return _previews;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_previews);
}

 final  List<GalleryGroupItem> _groups;
@override List<GalleryGroupItem> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}

 final  List<TagResult> _tags;
@override List<TagResult> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

 final  List<TagResult> _badges;
@override List<TagResult> get badges {
  if (_badges is EqualUnmodifiableListView) return _badges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_badges);
}

 final  List<CommentResult> _comments;
@override List<CommentResult> get comments {
  if (_comments is EqualUnmodifiableListView) return _comments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_comments);
}

@override final  String? nextPage;
@override final  bool? isSuccess;
@override final  StringResult? failMessage;
 final  List<EnvResult> _envs;
@override List<EnvResult> get envs {
  if (_envs is EqualUnmodifiableListView) return _envs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_envs);
}

@override final  ParserEnvironmentPatch environment;
 final  List<ParseError> _errors;
@override List<ParseError> get errors {
  if (_errors is EqualUnmodifiableListView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_errors);
}


/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GalleryParserResultCopyWith<_GalleryParserResult> get copyWith => __$GalleryParserResultCopyWithImpl<_GalleryParserResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GalleryParserResult&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.language, language) || other.language == language)&&(identical(other.uploadTime, uploadTime) || other.uploadTime == uploadTime)&&(identical(other.description, description) || other.description == description)&&(identical(other.star, star) || other.star == star)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount)&&(identical(other.countPerPage, countPerPage) || other.countPerPage == countPerPage)&&(identical(other.coverImage, coverImage) || other.coverImage == coverImage)&&const DeepCollectionEquality().equals(other.previews, _previews)&&const DeepCollectionEquality().equals(other.groups, _groups)&&const DeepCollectionEquality().equals(other.tags, _tags)&&const DeepCollectionEquality().equals(other.badges, _badges)&&const DeepCollectionEquality().equals(other.comments, _comments)&&(identical(other.nextPage, nextPage) || other.nextPage == nextPage)&&(identical(other.isSuccess, isSuccess) || other.isSuccess == isSuccess)&&(identical(other.failMessage, failMessage) || other.failMessage == failMessage)&&const DeepCollectionEquality().equals(other.envs, _envs)&&(identical(other.environment, environment) || other.environment == environment)&&const DeepCollectionEquality().equals(other.errors, _errors));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,title,subtitle,language,uploadTime,description,star,imageCount,pageCount,countPerPage,coverImage,const DeepCollectionEquality().hash(_previews),const DeepCollectionEquality().hash(_groups),const DeepCollectionEquality().hash(_tags),const DeepCollectionEquality().hash(_badges),const DeepCollectionEquality().hash(_comments),nextPage,isSuccess,failMessage,const DeepCollectionEquality().hash(_envs),environment,const DeepCollectionEquality().hash(_errors)]);
}

@override
String toString() {
    return 'GalleryParserResult(title: $title, subtitle: $subtitle, language: $language, uploadTime: $uploadTime, description: $description, star: $star, imageCount: $imageCount, pageCount: $pageCount, countPerPage: $countPerPage, coverImage: $coverImage, previews: $previews, groups: $groups, tags: $tags, badges: $badges, comments: $comments, nextPage: $nextPage, isSuccess: $isSuccess, failMessage: $failMessage, envs: $envs, environment: $environment, errors: $errors)';
}


}

/// @nodoc
abstract mixin class _$GalleryParserResultCopyWith<$Res> implements $GalleryParserResultCopyWith<$Res> {
  factory _$GalleryParserResultCopyWith(_GalleryParserResult value, $Res Function(_GalleryParserResult) _then) = __$GalleryParserResultCopyWithImpl;
@override @useResult
$Res call({
 StringResult? title, StringResult? subtitle, StringResult? language, StringResult? uploadTime, StringResult? description, double? star, int? imageCount, int? pageCount, int? countPerPage, ImageResult? coverImage, List<GalleryPreviewItem> previews, List<GalleryGroupItem> groups, List<TagResult> tags, List<TagResult> badges, List<CommentResult> comments, String? nextPage, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, ParserEnvironmentPatch environment, List<ParseError> errors
});


@override $StringResultCopyWith<$Res>? get title;@override $StringResultCopyWith<$Res>? get subtitle;@override $StringResultCopyWith<$Res>? get language;@override $StringResultCopyWith<$Res>? get uploadTime;@override $StringResultCopyWith<$Res>? get description;@override $ImageResultCopyWith<$Res>? get coverImage;@override $StringResultCopyWith<$Res>? get failMessage;@override $ParserEnvironmentPatchCopyWith<$Res> get environment;

}
/// @nodoc
class __$GalleryParserResultCopyWithImpl<$Res>
    implements _$GalleryParserResultCopyWith<$Res> {
  __$GalleryParserResultCopyWithImpl(this._self, this._then);

  final _GalleryParserResult _self;
  final $Res Function(_GalleryParserResult) _then;

/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? subtitle = freezed,Object? language = freezed,Object? uploadTime = freezed,Object? description = freezed,Object? star = freezed,Object? imageCount = freezed,Object? pageCount = freezed,Object? countPerPage = freezed,Object? coverImage = freezed,Object? previews = null,Object? groups = null,Object? tags = null,Object? badges = null,Object? comments = null,Object? nextPage = freezed,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? environment = null,Object? errors = null,}) {
  return _then(_GalleryParserResult(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringResult?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as StringResult?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as StringResult?,uploadTime: freezed == uploadTime ? _self.uploadTime : uploadTime // ignore: cast_nullable_to_non_nullable
as StringResult?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as StringResult?,star: freezed == star ? _self.star : star // ignore: cast_nullable_to_non_nullable
as double?,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,countPerPage: freezed == countPerPage ? _self.countPerPage : countPerPage // ignore: cast_nullable_to_non_nullable
as int?,coverImage: freezed == coverImage ? _self.coverImage : coverImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,previews: null == previews ? _self._previews : previews // ignore: cast_nullable_to_non_nullable
as List<GalleryPreviewItem>,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<GalleryGroupItem>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<TagResult>,badges: null == badges ? _self._badges : badges // ignore: cast_nullable_to_non_nullable
as List<TagResult>,comments: null == comments ? _self._comments : comments // ignore: cast_nullable_to_non_nullable
as List<CommentResult>,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as String?,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self._envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as ParserEnvironmentPatch,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParseError>,
  ));
}

/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get title {
    if (_self.title == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.title!, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get subtitle {
    if (_self.subtitle == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.subtitle!, (value) {
    return _then(_self.copyWith(subtitle: value));
  });
}/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get language {
    if (_self.language == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.language!, (value) {
    return _then(_self.copyWith(language: value));
  });
}/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get uploadTime {
    if (_self.uploadTime == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.uploadTime!, (value) {
    return _then(_self.copyWith(uploadTime: value));
  });
}/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get description {
    if (_self.description == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.description!, (value) {
    return _then(_self.copyWith(description: value));
  });
}/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get coverImage {
    if (_self.coverImage == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.coverImage!, (value) {
    return _then(_self.copyWith(coverImage: value));
  });
}/// Create a copy of GalleryParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get failMessage {
    if (_self.failMessage == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.failMessage!, (value) {
    return _then(_self.copyWith(failMessage: value));
  });
}/// Create a copy of GalleryParserResult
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
mixin _$GalleryPreviewItem {

 DocumentFragment? get parentData; ImageResult? get previewImage; String? get target;
/// Create a copy of GalleryPreviewItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GalleryPreviewItemCopyWith<GalleryPreviewItem> get copyWith => _$GalleryPreviewItemCopyWithImpl<GalleryPreviewItem>(this as GalleryPreviewItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GalleryPreviewItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GalleryPreviewItem&&(identical(other.parentData, _this.parentData) || other.parentData == _this.parentData)&&(identical(other.previewImage, _this.previewImage) || other.previewImage == _this.previewImage)&&(identical(other.target, _this.target) || other.target == _this.target));
}


@override
int get hashCode {
  final _this = this as GalleryPreviewItem;
  return Object.hash(runtimeType,_this.parentData,_this.previewImage,_this.target);
}

@override
String toString() {
  final _this = this as GalleryPreviewItem;
  return 'GalleryPreviewItem(parentData: ${_this.parentData}, previewImage: ${_this.previewImage}, target: ${_this.target})';
}


}

/// @nodoc
abstract mixin class $GalleryPreviewItemCopyWith<$Res>  {
  factory $GalleryPreviewItemCopyWith(GalleryPreviewItem value, $Res Function(GalleryPreviewItem) _then) = _$GalleryPreviewItemCopyWithImpl;
@useResult
$Res call({
 DocumentFragment? parentData, ImageResult? previewImage, String? target
});


$DocumentFragmentCopyWith<$Res>? get parentData;$ImageResultCopyWith<$Res>? get previewImage;

}
/// @nodoc
class _$GalleryPreviewItemCopyWithImpl<$Res>
    implements $GalleryPreviewItemCopyWith<$Res> {
  _$GalleryPreviewItemCopyWithImpl(this._self, this._then);

  final GalleryPreviewItem _self;
  final $Res Function(GalleryPreviewItem) _then;

/// Create a copy of GalleryPreviewItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? parentData = freezed,Object? previewImage = freezed,Object? target = freezed,}) {
  return _then(GalleryPreviewItem(
parentData: freezed == parentData ? _self.parentData : parentData // ignore: cast_nullable_to_non_nullable
as DocumentFragment?,previewImage: freezed == previewImage ? _self.previewImage : previewImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of GalleryPreviewItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DocumentFragmentCopyWith<$Res>? get parentData {
    if (_self.parentData == null) {
    return null;
  }

  return $DocumentFragmentCopyWith<$Res>(_self.parentData!, (value) {
    return _then(_self.copyWith(parentData: value));
  });
}/// Create a copy of GalleryPreviewItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get previewImage {
    if (_self.previewImage == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.previewImage!, (value) {
    return _then(_self.copyWith(previewImage: value));
  });
}
}


/// Adds pattern-matching-related methods to [GalleryPreviewItem].
extension GalleryPreviewItemPatterns on GalleryPreviewItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GalleryPreviewItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GalleryPreviewItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GalleryPreviewItem value)  $default,){
final _that = this;
switch (_that) {
case _GalleryPreviewItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GalleryPreviewItem value)?  $default,){
final _that = this;
switch (_that) {
case _GalleryPreviewItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentFragment? parentData,  ImageResult? previewImage,  String? target)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GalleryPreviewItem() when $default != null:
return $default(_that.parentData,_that.previewImage,_that.target);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentFragment? parentData,  ImageResult? previewImage,  String? target)  $default,) {final _that = this;
switch (_that) {
case _GalleryPreviewItem():
return $default(_that.parentData,_that.previewImage,_that.target);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentFragment? parentData,  ImageResult? previewImage,  String? target)?  $default,) {final _that = this;
switch (_that) {
case _GalleryPreviewItem() when $default != null:
return $default(_that.parentData,_that.previewImage,_that.target);case _:
  return null;

}
}

}

/// @nodoc


class _GalleryPreviewItem implements GalleryPreviewItem {
  const _GalleryPreviewItem({this.parentData, this.previewImage, this.target});
  

@override final  DocumentFragment? parentData;
@override final  ImageResult? previewImage;
@override final  String? target;

/// Create a copy of GalleryPreviewItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GalleryPreviewItemCopyWith<_GalleryPreviewItem> get copyWith => __$GalleryPreviewItemCopyWithImpl<_GalleryPreviewItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GalleryPreviewItem&&(identical(other.parentData, parentData) || other.parentData == parentData)&&(identical(other.previewImage, previewImage) || other.previewImage == previewImage)&&(identical(other.target, target) || other.target == target));
}


@override
int get hashCode {
    return Object.hash(runtimeType,parentData,previewImage,target);
}

@override
String toString() {
    return 'GalleryPreviewItem(parentData: $parentData, previewImage: $previewImage, target: $target)';
}


}

/// @nodoc
abstract mixin class _$GalleryPreviewItemCopyWith<$Res> implements $GalleryPreviewItemCopyWith<$Res> {
  factory _$GalleryPreviewItemCopyWith(_GalleryPreviewItem value, $Res Function(_GalleryPreviewItem) _then) = __$GalleryPreviewItemCopyWithImpl;
@override @useResult
$Res call({
 DocumentFragment? parentData, ImageResult? previewImage, String? target
});


@override $DocumentFragmentCopyWith<$Res>? get parentData;@override $ImageResultCopyWith<$Res>? get previewImage;

}
/// @nodoc
class __$GalleryPreviewItemCopyWithImpl<$Res>
    implements _$GalleryPreviewItemCopyWith<$Res> {
  __$GalleryPreviewItemCopyWithImpl(this._self, this._then);

  final _GalleryPreviewItem _self;
  final $Res Function(_GalleryPreviewItem) _then;

/// Create a copy of GalleryPreviewItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? parentData = freezed,Object? previewImage = freezed,Object? target = freezed,}) {
  return _then(_GalleryPreviewItem(
parentData: freezed == parentData ? _self.parentData : parentData // ignore: cast_nullable_to_non_nullable
as DocumentFragment?,previewImage: freezed == previewImage ? _self.previewImage : previewImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of GalleryPreviewItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DocumentFragmentCopyWith<$Res>? get parentData {
    if (_self.parentData == null) {
    return null;
  }

  return $DocumentFragmentCopyWith<$Res>(_self.parentData!, (value) {
    return _then(_self.copyWith(parentData: value));
  });
}/// Create a copy of GalleryPreviewItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get previewImage {
    if (_self.previewImage == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.previewImage!, (value) {
    return _then(_self.copyWith(previewImage: value));
  });
}
}

/// @nodoc
mixin _$ImageReaderResult {

 ImageResult? get image; ImageResult? get largerImage; ImageResult? get rawImage; StringResult? get uploadTime; StringResult? get source; StringResult? get rating; double? get score; List<TagResult> get badges; List<TagResult> get tags; List<CommentResult> get comments; bool? get isSuccess; StringResult? get failMessage; List<EnvResult> get envs; ParserEnvironmentPatch get environment; List<ParseError> get errors;
/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageReaderResultCopyWith<ImageReaderResult> get copyWith => _$ImageReaderResultCopyWithImpl<ImageReaderResult>(this as ImageReaderResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImageReaderResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageReaderResult&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.largerImage, _this.largerImage) || other.largerImage == _this.largerImage)&&(identical(other.rawImage, _this.rawImage) || other.rawImage == _this.rawImage)&&(identical(other.uploadTime, _this.uploadTime) || other.uploadTime == _this.uploadTime)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.score, _this.score) || other.score == _this.score)&&const DeepCollectionEquality().equals(other.badges, _this.badges)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&const DeepCollectionEquality().equals(other.comments, _this.comments)&&(identical(other.isSuccess, _this.isSuccess) || other.isSuccess == _this.isSuccess)&&(identical(other.failMessage, _this.failMessage) || other.failMessage == _this.failMessage)&&const DeepCollectionEquality().equals(other.envs, _this.envs)&&(identical(other.environment, _this.environment) || other.environment == _this.environment)&&const DeepCollectionEquality().equals(other.errors, _this.errors));
}


@override
int get hashCode {
  final _this = this as ImageReaderResult;
  return Object.hash(runtimeType,_this.image,_this.largerImage,_this.rawImage,_this.uploadTime,_this.source,_this.rating,_this.score,const DeepCollectionEquality().hash(_this.badges),const DeepCollectionEquality().hash(_this.tags),const DeepCollectionEquality().hash(_this.comments),_this.isSuccess,_this.failMessage,const DeepCollectionEquality().hash(_this.envs),_this.environment,const DeepCollectionEquality().hash(_this.errors));
}

@override
String toString() {
  final _this = this as ImageReaderResult;
  return 'ImageReaderResult(image: ${_this.image}, largerImage: ${_this.largerImage}, rawImage: ${_this.rawImage}, uploadTime: ${_this.uploadTime}, source: ${_this.source}, rating: ${_this.rating}, score: ${_this.score}, badges: ${_this.badges}, tags: ${_this.tags}, comments: ${_this.comments}, isSuccess: ${_this.isSuccess}, failMessage: ${_this.failMessage}, envs: ${_this.envs}, environment: ${_this.environment}, errors: ${_this.errors})';
}


}

/// @nodoc
abstract mixin class $ImageReaderResultCopyWith<$Res>  {
  factory $ImageReaderResultCopyWith(ImageReaderResult value, $Res Function(ImageReaderResult) _then) = _$ImageReaderResultCopyWithImpl;
@useResult
$Res call({
 ImageResult? image, ImageResult? largerImage, ImageResult? rawImage, StringResult? uploadTime, StringResult? source, StringResult? rating, double? score, List<TagResult> badges, List<TagResult> tags, List<CommentResult> comments, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, ParserEnvironmentPatch environment, List<ParseError> errors
});


$ImageResultCopyWith<$Res>? get image;$ImageResultCopyWith<$Res>? get largerImage;$ImageResultCopyWith<$Res>? get rawImage;$StringResultCopyWith<$Res>? get uploadTime;$StringResultCopyWith<$Res>? get source;$StringResultCopyWith<$Res>? get rating;$StringResultCopyWith<$Res>? get failMessage;$ParserEnvironmentPatchCopyWith<$Res> get environment;

}
/// @nodoc
class _$ImageReaderResultCopyWithImpl<$Res>
    implements $ImageReaderResultCopyWith<$Res> {
  _$ImageReaderResultCopyWithImpl(this._self, this._then);

  final ImageReaderResult _self;
  final $Res Function(ImageReaderResult) _then;

/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? image = freezed,Object? largerImage = freezed,Object? rawImage = freezed,Object? uploadTime = freezed,Object? source = freezed,Object? rating = freezed,Object? score = freezed,Object? badges = null,Object? tags = null,Object? comments = null,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? environment = null,Object? errors = null,}) {
  return _then(ImageReaderResult(
image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as ImageResult?,largerImage: freezed == largerImage ? _self.largerImage : largerImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,rawImage: freezed == rawImage ? _self.rawImage : rawImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,uploadTime: freezed == uploadTime ? _self.uploadTime : uploadTime // ignore: cast_nullable_to_non_nullable
as StringResult?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as StringResult?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as StringResult?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double?,badges: null == badges ? _self.badges : badges // ignore: cast_nullable_to_non_nullable
as List<TagResult>,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<TagResult>,comments: null == comments ? _self.comments : comments // ignore: cast_nullable_to_non_nullable
as List<CommentResult>,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self.envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as ParserEnvironmentPatch,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParseError>,
  ));
}
/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get image {
    if (_self.image == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.image!, (value) {
    return _then(_self.copyWith(image: value));
  });
}/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get largerImage {
    if (_self.largerImage == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.largerImage!, (value) {
    return _then(_self.copyWith(largerImage: value));
  });
}/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get rawImage {
    if (_self.rawImage == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.rawImage!, (value) {
    return _then(_self.copyWith(rawImage: value));
  });
}/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get uploadTime {
    if (_self.uploadTime == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.uploadTime!, (value) {
    return _then(_self.copyWith(uploadTime: value));
  });
}/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get rating {
    if (_self.rating == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.rating!, (value) {
    return _then(_self.copyWith(rating: value));
  });
}/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get failMessage {
    if (_self.failMessage == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.failMessage!, (value) {
    return _then(_self.copyWith(failMessage: value));
  });
}/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParserEnvironmentPatchCopyWith<$Res> get environment {
  
  return $ParserEnvironmentPatchCopyWith<$Res>(_self.environment, (value) {
    return _then(_self.copyWith(environment: value));
  });
}
}


/// Adds pattern-matching-related methods to [ImageReaderResult].
extension ImageReaderResultPatterns on ImageReaderResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageReaderResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageReaderResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageReaderResult value)  $default,){
final _that = this;
switch (_that) {
case _ImageReaderResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageReaderResult value)?  $default,){
final _that = this;
switch (_that) {
case _ImageReaderResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ImageResult? image,  ImageResult? largerImage,  ImageResult? rawImage,  StringResult? uploadTime,  StringResult? source,  StringResult? rating,  double? score,  List<TagResult> badges,  List<TagResult> tags,  List<CommentResult> comments,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  ParserEnvironmentPatch environment,  List<ParseError> errors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageReaderResult() when $default != null:
return $default(_that.image,_that.largerImage,_that.rawImage,_that.uploadTime,_that.source,_that.rating,_that.score,_that.badges,_that.tags,_that.comments,_that.isSuccess,_that.failMessage,_that.envs,_that.environment,_that.errors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ImageResult? image,  ImageResult? largerImage,  ImageResult? rawImage,  StringResult? uploadTime,  StringResult? source,  StringResult? rating,  double? score,  List<TagResult> badges,  List<TagResult> tags,  List<CommentResult> comments,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  ParserEnvironmentPatch environment,  List<ParseError> errors)  $default,) {final _that = this;
switch (_that) {
case _ImageReaderResult():
return $default(_that.image,_that.largerImage,_that.rawImage,_that.uploadTime,_that.source,_that.rating,_that.score,_that.badges,_that.tags,_that.comments,_that.isSuccess,_that.failMessage,_that.envs,_that.environment,_that.errors);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ImageResult? image,  ImageResult? largerImage,  ImageResult? rawImage,  StringResult? uploadTime,  StringResult? source,  StringResult? rating,  double? score,  List<TagResult> badges,  List<TagResult> tags,  List<CommentResult> comments,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  ParserEnvironmentPatch environment,  List<ParseError> errors)?  $default,) {final _that = this;
switch (_that) {
case _ImageReaderResult() when $default != null:
return $default(_that.image,_that.largerImage,_that.rawImage,_that.uploadTime,_that.source,_that.rating,_that.score,_that.badges,_that.tags,_that.comments,_that.isSuccess,_that.failMessage,_that.envs,_that.environment,_that.errors);case _:
  return null;

}
}

}

/// @nodoc


class _ImageReaderResult implements ImageReaderResult {
  const _ImageReaderResult({this.image, this.largerImage, this.rawImage, this.uploadTime, this.source, this.rating, this.score, required  List<TagResult> badges, required  List<TagResult> tags, required  List<CommentResult> comments, this.isSuccess, this.failMessage, required  List<EnvResult> envs, required this.environment, required  List<ParseError> errors}): _badges = badges,_tags = tags,_comments = comments,_envs = envs,_errors = errors;
  

@override final  ImageResult? image;
@override final  ImageResult? largerImage;
@override final  ImageResult? rawImage;
@override final  StringResult? uploadTime;
@override final  StringResult? source;
@override final  StringResult? rating;
@override final  double? score;
 final  List<TagResult> _badges;
@override List<TagResult> get badges {
  if (_badges is EqualUnmodifiableListView) return _badges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_badges);
}

 final  List<TagResult> _tags;
@override List<TagResult> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

 final  List<CommentResult> _comments;
@override List<CommentResult> get comments {
  if (_comments is EqualUnmodifiableListView) return _comments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_comments);
}

@override final  bool? isSuccess;
@override final  StringResult? failMessage;
 final  List<EnvResult> _envs;
@override List<EnvResult> get envs {
  if (_envs is EqualUnmodifiableListView) return _envs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_envs);
}

@override final  ParserEnvironmentPatch environment;
 final  List<ParseError> _errors;
@override List<ParseError> get errors {
  if (_errors is EqualUnmodifiableListView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_errors);
}


/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageReaderResultCopyWith<_ImageReaderResult> get copyWith => __$ImageReaderResultCopyWithImpl<_ImageReaderResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageReaderResult&&(identical(other.image, image) || other.image == image)&&(identical(other.largerImage, largerImage) || other.largerImage == largerImage)&&(identical(other.rawImage, rawImage) || other.rawImage == rawImage)&&(identical(other.uploadTime, uploadTime) || other.uploadTime == uploadTime)&&(identical(other.source, source) || other.source == source)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.score, score) || other.score == score)&&const DeepCollectionEquality().equals(other.badges, _badges)&&const DeepCollectionEquality().equals(other.tags, _tags)&&const DeepCollectionEquality().equals(other.comments, _comments)&&(identical(other.isSuccess, isSuccess) || other.isSuccess == isSuccess)&&(identical(other.failMessage, failMessage) || other.failMessage == failMessage)&&const DeepCollectionEquality().equals(other.envs, _envs)&&(identical(other.environment, environment) || other.environment == environment)&&const DeepCollectionEquality().equals(other.errors, _errors));
}


@override
int get hashCode {
    return Object.hash(runtimeType,image,largerImage,rawImage,uploadTime,source,rating,score,const DeepCollectionEquality().hash(_badges),const DeepCollectionEquality().hash(_tags),const DeepCollectionEquality().hash(_comments),isSuccess,failMessage,const DeepCollectionEquality().hash(_envs),environment,const DeepCollectionEquality().hash(_errors));
}

@override
String toString() {
    return 'ImageReaderResult(image: $image, largerImage: $largerImage, rawImage: $rawImage, uploadTime: $uploadTime, source: $source, rating: $rating, score: $score, badges: $badges, tags: $tags, comments: $comments, isSuccess: $isSuccess, failMessage: $failMessage, envs: $envs, environment: $environment, errors: $errors)';
}


}

/// @nodoc
abstract mixin class _$ImageReaderResultCopyWith<$Res> implements $ImageReaderResultCopyWith<$Res> {
  factory _$ImageReaderResultCopyWith(_ImageReaderResult value, $Res Function(_ImageReaderResult) _then) = __$ImageReaderResultCopyWithImpl;
@override @useResult
$Res call({
 ImageResult? image, ImageResult? largerImage, ImageResult? rawImage, StringResult? uploadTime, StringResult? source, StringResult? rating, double? score, List<TagResult> badges, List<TagResult> tags, List<CommentResult> comments, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, ParserEnvironmentPatch environment, List<ParseError> errors
});


@override $ImageResultCopyWith<$Res>? get image;@override $ImageResultCopyWith<$Res>? get largerImage;@override $ImageResultCopyWith<$Res>? get rawImage;@override $StringResultCopyWith<$Res>? get uploadTime;@override $StringResultCopyWith<$Res>? get source;@override $StringResultCopyWith<$Res>? get rating;@override $StringResultCopyWith<$Res>? get failMessage;@override $ParserEnvironmentPatchCopyWith<$Res> get environment;

}
/// @nodoc
class __$ImageReaderResultCopyWithImpl<$Res>
    implements _$ImageReaderResultCopyWith<$Res> {
  __$ImageReaderResultCopyWithImpl(this._self, this._then);

  final _ImageReaderResult _self;
  final $Res Function(_ImageReaderResult) _then;

/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? image = freezed,Object? largerImage = freezed,Object? rawImage = freezed,Object? uploadTime = freezed,Object? source = freezed,Object? rating = freezed,Object? score = freezed,Object? badges = null,Object? tags = null,Object? comments = null,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? environment = null,Object? errors = null,}) {
  return _then(_ImageReaderResult(
image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as ImageResult?,largerImage: freezed == largerImage ? _self.largerImage : largerImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,rawImage: freezed == rawImage ? _self.rawImage : rawImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,uploadTime: freezed == uploadTime ? _self.uploadTime : uploadTime // ignore: cast_nullable_to_non_nullable
as StringResult?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as StringResult?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as StringResult?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double?,badges: null == badges ? _self._badges : badges // ignore: cast_nullable_to_non_nullable
as List<TagResult>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<TagResult>,comments: null == comments ? _self._comments : comments // ignore: cast_nullable_to_non_nullable
as List<CommentResult>,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self._envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as ParserEnvironmentPatch,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParseError>,
  ));
}

/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get image {
    if (_self.image == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.image!, (value) {
    return _then(_self.copyWith(image: value));
  });
}/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get largerImage {
    if (_self.largerImage == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.largerImage!, (value) {
    return _then(_self.copyWith(largerImage: value));
  });
}/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get rawImage {
    if (_self.rawImage == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.rawImage!, (value) {
    return _then(_self.copyWith(rawImage: value));
  });
}/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get uploadTime {
    if (_self.uploadTime == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.uploadTime!, (value) {
    return _then(_self.copyWith(uploadTime: value));
  });
}/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get rating {
    if (_self.rating == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.rating!, (value) {
    return _then(_self.copyWith(rating: value));
  });
}/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get failMessage {
    if (_self.failMessage == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.failMessage!, (value) {
    return _then(_self.copyWith(failMessage: value));
  });
}/// Create a copy of ImageReaderResult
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
mixin _$ImageResult {

 String? get url; String? get transformerId; String? get cacheKey; String? get processingContext; double? get width; double? get height; double? get x; double? get y;
/// Create a copy of ImageResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageResultCopyWith<ImageResult> get copyWith => _$ImageResultCopyWithImpl<ImageResult>(this as ImageResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImageResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageResult&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.transformerId, _this.transformerId) || other.transformerId == _this.transformerId)&&(identical(other.cacheKey, _this.cacheKey) || other.cacheKey == _this.cacheKey)&&(identical(other.processingContext, _this.processingContext) || other.processingContext == _this.processingContext)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y));
}


@override
int get hashCode {
  final _this = this as ImageResult;
  return Object.hash(runtimeType,_this.url,_this.transformerId,_this.cacheKey,_this.processingContext,_this.width,_this.height,_this.x,_this.y);
}

@override
String toString() {
  final _this = this as ImageResult;
  return 'ImageResult(url: ${_this.url}, transformerId: ${_this.transformerId}, cacheKey: ${_this.cacheKey}, processingContext: ${_this.processingContext}, width: ${_this.width}, height: ${_this.height}, x: ${_this.x}, y: ${_this.y})';
}


}

/// @nodoc
abstract mixin class $ImageResultCopyWith<$Res>  {
  factory $ImageResultCopyWith(ImageResult value, $Res Function(ImageResult) _then) = _$ImageResultCopyWithImpl;
@useResult
$Res call({
 String? url, String? transformerId, String? cacheKey, String? processingContext, double? width, double? height, double? x, double? y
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
@pragma('vm:prefer-inline') @override $Res call({Object? url = freezed,Object? transformerId = freezed,Object? cacheKey = freezed,Object? processingContext = freezed,Object? width = freezed,Object? height = freezed,Object? x = freezed,Object? y = freezed,}) {
  return _then(ImageResult(
url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,transformerId: freezed == transformerId ? _self.transformerId : transformerId // ignore: cast_nullable_to_non_nullable
as String?,cacheKey: freezed == cacheKey ? _self.cacheKey : cacheKey // ignore: cast_nullable_to_non_nullable
as String?,processingContext: freezed == processingContext ? _self.processingContext : processingContext // ignore: cast_nullable_to_non_nullable
as String?,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? url,  String? transformerId,  String? cacheKey,  String? processingContext,  double? width,  double? height,  double? x,  double? y)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageResult() when $default != null:
return $default(_that.url,_that.transformerId,_that.cacheKey,_that.processingContext,_that.width,_that.height,_that.x,_that.y);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? url,  String? transformerId,  String? cacheKey,  String? processingContext,  double? width,  double? height,  double? x,  double? y)  $default,) {final _that = this;
switch (_that) {
case _ImageResult():
return $default(_that.url,_that.transformerId,_that.cacheKey,_that.processingContext,_that.width,_that.height,_that.x,_that.y);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? url,  String? transformerId,  String? cacheKey,  String? processingContext,  double? width,  double? height,  double? x,  double? y)?  $default,) {final _that = this;
switch (_that) {
case _ImageResult() when $default != null:
return $default(_that.url,_that.transformerId,_that.cacheKey,_that.processingContext,_that.width,_that.height,_that.x,_that.y);case _:
  return null;

}
}

}

/// @nodoc


class _ImageResult implements ImageResult {
  const _ImageResult({this.url, this.transformerId, this.cacheKey, this.processingContext, this.width, this.height, this.x, this.y});
  

@override final  String? url;
@override final  String? transformerId;
@override final  String? cacheKey;
@override final  String? processingContext;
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
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageResult&&(identical(other.url, url) || other.url == url)&&(identical(other.transformerId, transformerId) || other.transformerId == transformerId)&&(identical(other.cacheKey, cacheKey) || other.cacheKey == cacheKey)&&(identical(other.processingContext, processingContext) || other.processingContext == processingContext)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y));
}


@override
int get hashCode {
    return Object.hash(runtimeType,url,transformerId,cacheKey,processingContext,width,height,x,y);
}

@override
String toString() {
    return 'ImageResult(url: $url, transformerId: $transformerId, cacheKey: $cacheKey, processingContext: $processingContext, width: $width, height: $height, x: $x, y: $y)';
}


}

/// @nodoc
abstract mixin class _$ImageResultCopyWith<$Res> implements $ImageResultCopyWith<$Res> {
  factory _$ImageResultCopyWith(_ImageResult value, $Res Function(_ImageResult) _then) = __$ImageResultCopyWithImpl;
@override @useResult
$Res call({
 String? url, String? transformerId, String? cacheKey, String? processingContext, double? width, double? height, double? x, double? y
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
@override @pragma('vm:prefer-inline') $Res call({Object? url = freezed,Object? transformerId = freezed,Object? cacheKey = freezed,Object? processingContext = freezed,Object? width = freezed,Object? height = freezed,Object? x = freezed,Object? y = freezed,}) {
  return _then(_ImageResult(
url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,transformerId: freezed == transformerId ? _self.transformerId : transformerId // ignore: cast_nullable_to_non_nullable
as String?,cacheKey: freezed == cacheKey ? _self.cacheKey : cacheKey // ignore: cast_nullable_to_non_nullable
as String?,processingContext: freezed == processingContext ? _self.processingContext : processingContext // ignore: cast_nullable_to_non_nullable
as String?,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double?,x: freezed == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double?,y: freezed == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$ListParserResult {

 List<ListParserResultItem> get items; String? get nextPage; bool? get isSuccess; StringResult? get failMessage; List<EnvResult> get envs; ParserEnvironmentPatch get environment; List<ParseError> get errors; int? get pageCount; int? get totalCount; int? get countPerPage;
/// Create a copy of ListParserResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListParserResultCopyWith<ListParserResult> get copyWith => _$ListParserResultCopyWithImpl<ListParserResult>(this as ListParserResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ListParserResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListParserResult&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextPage, _this.nextPage) || other.nextPage == _this.nextPage)&&(identical(other.isSuccess, _this.isSuccess) || other.isSuccess == _this.isSuccess)&&(identical(other.failMessage, _this.failMessage) || other.failMessage == _this.failMessage)&&const DeepCollectionEquality().equals(other.envs, _this.envs)&&(identical(other.environment, _this.environment) || other.environment == _this.environment)&&const DeepCollectionEquality().equals(other.errors, _this.errors)&&(identical(other.pageCount, _this.pageCount) || other.pageCount == _this.pageCount)&&(identical(other.totalCount, _this.totalCount) || other.totalCount == _this.totalCount)&&(identical(other.countPerPage, _this.countPerPage) || other.countPerPage == _this.countPerPage));
}


@override
int get hashCode {
  final _this = this as ListParserResult;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.nextPage,_this.isSuccess,_this.failMessage,const DeepCollectionEquality().hash(_this.envs),_this.environment,const DeepCollectionEquality().hash(_this.errors),_this.pageCount,_this.totalCount,_this.countPerPage);
}

@override
String toString() {
  final _this = this as ListParserResult;
  return 'ListParserResult(items: ${_this.items}, nextPage: ${_this.nextPage}, isSuccess: ${_this.isSuccess}, failMessage: ${_this.failMessage}, envs: ${_this.envs}, environment: ${_this.environment}, errors: ${_this.errors}, pageCount: ${_this.pageCount}, totalCount: ${_this.totalCount}, countPerPage: ${_this.countPerPage})';
}


}

/// @nodoc
abstract mixin class $ListParserResultCopyWith<$Res>  {
  factory $ListParserResultCopyWith(ListParserResult value, $Res Function(ListParserResult) _then) = _$ListParserResultCopyWithImpl;
@useResult
$Res call({
 List<ListParserResultItem> items, String? nextPage, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, ParserEnvironmentPatch environment, List<ParseError> errors, int? pageCount, int? totalCount, int? countPerPage
});


$StringResultCopyWith<$Res>? get failMessage;$ParserEnvironmentPatchCopyWith<$Res> get environment;

}
/// @nodoc
class _$ListParserResultCopyWithImpl<$Res>
    implements $ListParserResultCopyWith<$Res> {
  _$ListParserResultCopyWithImpl(this._self, this._then);

  final ListParserResult _self;
  final $Res Function(ListParserResult) _then;

/// Create a copy of ListParserResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextPage = freezed,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? environment = null,Object? errors = null,Object? pageCount = freezed,Object? totalCount = freezed,Object? countPerPage = freezed,}) {
  return _then(ListParserResult(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ListParserResultItem>,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as String?,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self.envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as ParserEnvironmentPatch,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParseError>,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,totalCount: freezed == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int?,countPerPage: freezed == countPerPage ? _self.countPerPage : countPerPage // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of ListParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get failMessage {
    if (_self.failMessage == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.failMessage!, (value) {
    return _then(_self.copyWith(failMessage: value));
  });
}/// Create a copy of ListParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParserEnvironmentPatchCopyWith<$Res> get environment {
  
  return $ParserEnvironmentPatchCopyWith<$Res>(_self.environment, (value) {
    return _then(_self.copyWith(environment: value));
  });
}
}


/// Adds pattern-matching-related methods to [ListParserResult].
extension ListParserResultPatterns on ListParserResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListParserResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListParserResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListParserResult value)  $default,){
final _that = this;
switch (_that) {
case _ListParserResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListParserResult value)?  $default,){
final _that = this;
switch (_that) {
case _ListParserResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ListParserResultItem> items,  String? nextPage,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  ParserEnvironmentPatch environment,  List<ParseError> errors,  int? pageCount,  int? totalCount,  int? countPerPage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListParserResult() when $default != null:
return $default(_that.items,_that.nextPage,_that.isSuccess,_that.failMessage,_that.envs,_that.environment,_that.errors,_that.pageCount,_that.totalCount,_that.countPerPage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ListParserResultItem> items,  String? nextPage,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  ParserEnvironmentPatch environment,  List<ParseError> errors,  int? pageCount,  int? totalCount,  int? countPerPage)  $default,) {final _that = this;
switch (_that) {
case _ListParserResult():
return $default(_that.items,_that.nextPage,_that.isSuccess,_that.failMessage,_that.envs,_that.environment,_that.errors,_that.pageCount,_that.totalCount,_that.countPerPage);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ListParserResultItem> items,  String? nextPage,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  ParserEnvironmentPatch environment,  List<ParseError> errors,  int? pageCount,  int? totalCount,  int? countPerPage)?  $default,) {final _that = this;
switch (_that) {
case _ListParserResult() when $default != null:
return $default(_that.items,_that.nextPage,_that.isSuccess,_that.failMessage,_that.envs,_that.environment,_that.errors,_that.pageCount,_that.totalCount,_that.countPerPage);case _:
  return null;

}
}

}

/// @nodoc


class _ListParserResult implements ListParserResult {
  const _ListParserResult({required  List<ListParserResultItem> items, this.nextPage, this.isSuccess, this.failMessage, required  List<EnvResult> envs, required this.environment, required  List<ParseError> errors, this.pageCount, this.totalCount, this.countPerPage}): _items = items,_envs = envs,_errors = errors;
  

 final  List<ListParserResultItem> _items;
@override List<ListParserResultItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String? nextPage;
@override final  bool? isSuccess;
@override final  StringResult? failMessage;
 final  List<EnvResult> _envs;
@override List<EnvResult> get envs {
  if (_envs is EqualUnmodifiableListView) return _envs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_envs);
}

@override final  ParserEnvironmentPatch environment;
 final  List<ParseError> _errors;
@override List<ParseError> get errors {
  if (_errors is EqualUnmodifiableListView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_errors);
}

@override final  int? pageCount;
@override final  int? totalCount;
@override final  int? countPerPage;

/// Create a copy of ListParserResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListParserResultCopyWith<_ListParserResult> get copyWith => __$ListParserResultCopyWithImpl<_ListParserResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListParserResult&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextPage, nextPage) || other.nextPage == nextPage)&&(identical(other.isSuccess, isSuccess) || other.isSuccess == isSuccess)&&(identical(other.failMessage, failMessage) || other.failMessage == failMessage)&&const DeepCollectionEquality().equals(other.envs, _envs)&&(identical(other.environment, environment) || other.environment == environment)&&const DeepCollectionEquality().equals(other.errors, _errors)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.countPerPage, countPerPage) || other.countPerPage == countPerPage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextPage,isSuccess,failMessage,const DeepCollectionEquality().hash(_envs),environment,const DeepCollectionEquality().hash(_errors),pageCount,totalCount,countPerPage);
}

@override
String toString() {
    return 'ListParserResult(items: $items, nextPage: $nextPage, isSuccess: $isSuccess, failMessage: $failMessage, envs: $envs, environment: $environment, errors: $errors, pageCount: $pageCount, totalCount: $totalCount, countPerPage: $countPerPage)';
}


}

/// @nodoc
abstract mixin class _$ListParserResultCopyWith<$Res> implements $ListParserResultCopyWith<$Res> {
  factory _$ListParserResultCopyWith(_ListParserResult value, $Res Function(_ListParserResult) _then) = __$ListParserResultCopyWithImpl;
@override @useResult
$Res call({
 List<ListParserResultItem> items, String? nextPage, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, ParserEnvironmentPatch environment, List<ParseError> errors, int? pageCount, int? totalCount, int? countPerPage
});


@override $StringResultCopyWith<$Res>? get failMessage;@override $ParserEnvironmentPatchCopyWith<$Res> get environment;

}
/// @nodoc
class __$ListParserResultCopyWithImpl<$Res>
    implements _$ListParserResultCopyWith<$Res> {
  __$ListParserResultCopyWithImpl(this._self, this._then);

  final _ListParserResult _self;
  final $Res Function(_ListParserResult) _then;

/// Create a copy of ListParserResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextPage = freezed,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? environment = null,Object? errors = null,Object? pageCount = freezed,Object? totalCount = freezed,Object? countPerPage = freezed,}) {
  return _then(_ListParserResult(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ListParserResultItem>,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as String?,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self._envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as ParserEnvironmentPatch,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParseError>,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,totalCount: freezed == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int?,countPerPage: freezed == countPerPage ? _self.countPerPage : countPerPage // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of ListParserResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get failMessage {
    if (_self.failMessage == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.failMessage!, (value) {
    return _then(_self.copyWith(failMessage: value));
  });
}/// Create a copy of ListParserResult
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
mixin _$ListParserResultItem {

 DocumentFragment? get parentData; StringResult? get title; StringResult? get subtitle; StringResult? get uploadTime; double? get star; int? get imageCount; ImageResult? get previewImage; List<TagResult> get badges; List<TagResult> get tags; StringResult? get language; String? get idCode; StringResult? get paper;
/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListParserResultItemCopyWith<ListParserResultItem> get copyWith => _$ListParserResultItemCopyWithImpl<ListParserResultItem>(this as ListParserResultItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ListParserResultItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListParserResultItem&&(identical(other.parentData, _this.parentData) || other.parentData == _this.parentData)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.uploadTime, _this.uploadTime) || other.uploadTime == _this.uploadTime)&&(identical(other.star, _this.star) || other.star == _this.star)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.previewImage, _this.previewImage) || other.previewImage == _this.previewImage)&&const DeepCollectionEquality().equals(other.badges, _this.badges)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.idCode, _this.idCode) || other.idCode == _this.idCode)&&(identical(other.paper, _this.paper) || other.paper == _this.paper));
}


@override
int get hashCode {
  final _this = this as ListParserResultItem;
  return Object.hash(runtimeType,_this.parentData,_this.title,_this.subtitle,_this.uploadTime,_this.star,_this.imageCount,_this.previewImage,const DeepCollectionEquality().hash(_this.badges),const DeepCollectionEquality().hash(_this.tags),_this.language,_this.idCode,_this.paper);
}

@override
String toString() {
  final _this = this as ListParserResultItem;
  return 'ListParserResultItem(parentData: ${_this.parentData}, title: ${_this.title}, subtitle: ${_this.subtitle}, uploadTime: ${_this.uploadTime}, star: ${_this.star}, imageCount: ${_this.imageCount}, previewImage: ${_this.previewImage}, badges: ${_this.badges}, tags: ${_this.tags}, language: ${_this.language}, idCode: ${_this.idCode}, paper: ${_this.paper})';
}


}

/// @nodoc
abstract mixin class $ListParserResultItemCopyWith<$Res>  {
  factory $ListParserResultItemCopyWith(ListParserResultItem value, $Res Function(ListParserResultItem) _then) = _$ListParserResultItemCopyWithImpl;
@useResult
$Res call({
 DocumentFragment? parentData, StringResult? title, StringResult? subtitle, StringResult? uploadTime, double? star, int? imageCount, ImageResult? previewImage, List<TagResult> badges, List<TagResult> tags, StringResult? language, String? idCode, StringResult? paper
});


$DocumentFragmentCopyWith<$Res>? get parentData;$StringResultCopyWith<$Res>? get title;$StringResultCopyWith<$Res>? get subtitle;$StringResultCopyWith<$Res>? get uploadTime;$ImageResultCopyWith<$Res>? get previewImage;$StringResultCopyWith<$Res>? get language;$StringResultCopyWith<$Res>? get paper;

}
/// @nodoc
class _$ListParserResultItemCopyWithImpl<$Res>
    implements $ListParserResultItemCopyWith<$Res> {
  _$ListParserResultItemCopyWithImpl(this._self, this._then);

  final ListParserResultItem _self;
  final $Res Function(ListParserResultItem) _then;

/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? parentData = freezed,Object? title = freezed,Object? subtitle = freezed,Object? uploadTime = freezed,Object? star = freezed,Object? imageCount = freezed,Object? previewImage = freezed,Object? badges = null,Object? tags = null,Object? language = freezed,Object? idCode = freezed,Object? paper = freezed,}) {
  return _then(ListParserResultItem(
parentData: freezed == parentData ? _self.parentData : parentData // ignore: cast_nullable_to_non_nullable
as DocumentFragment?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringResult?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as StringResult?,uploadTime: freezed == uploadTime ? _self.uploadTime : uploadTime // ignore: cast_nullable_to_non_nullable
as StringResult?,star: freezed == star ? _self.star : star // ignore: cast_nullable_to_non_nullable
as double?,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,previewImage: freezed == previewImage ? _self.previewImage : previewImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,badges: null == badges ? _self.badges : badges // ignore: cast_nullable_to_non_nullable
as List<TagResult>,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<TagResult>,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as StringResult?,idCode: freezed == idCode ? _self.idCode : idCode // ignore: cast_nullable_to_non_nullable
as String?,paper: freezed == paper ? _self.paper : paper // ignore: cast_nullable_to_non_nullable
as StringResult?,
  ));
}
/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DocumentFragmentCopyWith<$Res>? get parentData {
    if (_self.parentData == null) {
    return null;
  }

  return $DocumentFragmentCopyWith<$Res>(_self.parentData!, (value) {
    return _then(_self.copyWith(parentData: value));
  });
}/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get title {
    if (_self.title == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.title!, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get subtitle {
    if (_self.subtitle == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.subtitle!, (value) {
    return _then(_self.copyWith(subtitle: value));
  });
}/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get uploadTime {
    if (_self.uploadTime == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.uploadTime!, (value) {
    return _then(_self.copyWith(uploadTime: value));
  });
}/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get previewImage {
    if (_self.previewImage == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.previewImage!, (value) {
    return _then(_self.copyWith(previewImage: value));
  });
}/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get language {
    if (_self.language == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.language!, (value) {
    return _then(_self.copyWith(language: value));
  });
}/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get paper {
    if (_self.paper == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.paper!, (value) {
    return _then(_self.copyWith(paper: value));
  });
}
}


/// Adds pattern-matching-related methods to [ListParserResultItem].
extension ListParserResultItemPatterns on ListParserResultItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListParserResultItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListParserResultItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListParserResultItem value)  $default,){
final _that = this;
switch (_that) {
case _ListParserResultItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListParserResultItem value)?  $default,){
final _that = this;
switch (_that) {
case _ListParserResultItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentFragment? parentData,  StringResult? title,  StringResult? subtitle,  StringResult? uploadTime,  double? star,  int? imageCount,  ImageResult? previewImage,  List<TagResult> badges,  List<TagResult> tags,  StringResult? language,  String? idCode,  StringResult? paper)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListParserResultItem() when $default != null:
return $default(_that.parentData,_that.title,_that.subtitle,_that.uploadTime,_that.star,_that.imageCount,_that.previewImage,_that.badges,_that.tags,_that.language,_that.idCode,_that.paper);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentFragment? parentData,  StringResult? title,  StringResult? subtitle,  StringResult? uploadTime,  double? star,  int? imageCount,  ImageResult? previewImage,  List<TagResult> badges,  List<TagResult> tags,  StringResult? language,  String? idCode,  StringResult? paper)  $default,) {final _that = this;
switch (_that) {
case _ListParserResultItem():
return $default(_that.parentData,_that.title,_that.subtitle,_that.uploadTime,_that.star,_that.imageCount,_that.previewImage,_that.badges,_that.tags,_that.language,_that.idCode,_that.paper);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentFragment? parentData,  StringResult? title,  StringResult? subtitle,  StringResult? uploadTime,  double? star,  int? imageCount,  ImageResult? previewImage,  List<TagResult> badges,  List<TagResult> tags,  StringResult? language,  String? idCode,  StringResult? paper)?  $default,) {final _that = this;
switch (_that) {
case _ListParserResultItem() when $default != null:
return $default(_that.parentData,_that.title,_that.subtitle,_that.uploadTime,_that.star,_that.imageCount,_that.previewImage,_that.badges,_that.tags,_that.language,_that.idCode,_that.paper);case _:
  return null;

}
}

}

/// @nodoc


class _ListParserResultItem implements ListParserResultItem {
  const _ListParserResultItem({this.parentData, this.title, this.subtitle, this.uploadTime, this.star, this.imageCount, this.previewImage, required  List<TagResult> badges, required  List<TagResult> tags, this.language, this.idCode, this.paper}): _badges = badges,_tags = tags;
  

@override final  DocumentFragment? parentData;
@override final  StringResult? title;
@override final  StringResult? subtitle;
@override final  StringResult? uploadTime;
@override final  double? star;
@override final  int? imageCount;
@override final  ImageResult? previewImage;
 final  List<TagResult> _badges;
@override List<TagResult> get badges {
  if (_badges is EqualUnmodifiableListView) return _badges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_badges);
}

 final  List<TagResult> _tags;
@override List<TagResult> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override final  StringResult? language;
@override final  String? idCode;
@override final  StringResult? paper;

/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListParserResultItemCopyWith<_ListParserResultItem> get copyWith => __$ListParserResultItemCopyWithImpl<_ListParserResultItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListParserResultItem&&(identical(other.parentData, parentData) || other.parentData == parentData)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.uploadTime, uploadTime) || other.uploadTime == uploadTime)&&(identical(other.star, star) || other.star == star)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.previewImage, previewImage) || other.previewImage == previewImage)&&const DeepCollectionEquality().equals(other.badges, _badges)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.language, language) || other.language == language)&&(identical(other.idCode, idCode) || other.idCode == idCode)&&(identical(other.paper, paper) || other.paper == paper));
}


@override
int get hashCode {
    return Object.hash(runtimeType,parentData,title,subtitle,uploadTime,star,imageCount,previewImage,const DeepCollectionEquality().hash(_badges),const DeepCollectionEquality().hash(_tags),language,idCode,paper);
}

@override
String toString() {
    return 'ListParserResultItem(parentData: $parentData, title: $title, subtitle: $subtitle, uploadTime: $uploadTime, star: $star, imageCount: $imageCount, previewImage: $previewImage, badges: $badges, tags: $tags, language: $language, idCode: $idCode, paper: $paper)';
}


}

/// @nodoc
abstract mixin class _$ListParserResultItemCopyWith<$Res> implements $ListParserResultItemCopyWith<$Res> {
  factory _$ListParserResultItemCopyWith(_ListParserResultItem value, $Res Function(_ListParserResultItem) _then) = __$ListParserResultItemCopyWithImpl;
@override @useResult
$Res call({
 DocumentFragment? parentData, StringResult? title, StringResult? subtitle, StringResult? uploadTime, double? star, int? imageCount, ImageResult? previewImage, List<TagResult> badges, List<TagResult> tags, StringResult? language, String? idCode, StringResult? paper
});


@override $DocumentFragmentCopyWith<$Res>? get parentData;@override $StringResultCopyWith<$Res>? get title;@override $StringResultCopyWith<$Res>? get subtitle;@override $StringResultCopyWith<$Res>? get uploadTime;@override $ImageResultCopyWith<$Res>? get previewImage;@override $StringResultCopyWith<$Res>? get language;@override $StringResultCopyWith<$Res>? get paper;

}
/// @nodoc
class __$ListParserResultItemCopyWithImpl<$Res>
    implements _$ListParserResultItemCopyWith<$Res> {
  __$ListParserResultItemCopyWithImpl(this._self, this._then);

  final _ListParserResultItem _self;
  final $Res Function(_ListParserResultItem) _then;

/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? parentData = freezed,Object? title = freezed,Object? subtitle = freezed,Object? uploadTime = freezed,Object? star = freezed,Object? imageCount = freezed,Object? previewImage = freezed,Object? badges = null,Object? tags = null,Object? language = freezed,Object? idCode = freezed,Object? paper = freezed,}) {
  return _then(_ListParserResultItem(
parentData: freezed == parentData ? _self.parentData : parentData // ignore: cast_nullable_to_non_nullable
as DocumentFragment?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringResult?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as StringResult?,uploadTime: freezed == uploadTime ? _self.uploadTime : uploadTime // ignore: cast_nullable_to_non_nullable
as StringResult?,star: freezed == star ? _self.star : star // ignore: cast_nullable_to_non_nullable
as double?,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,previewImage: freezed == previewImage ? _self.previewImage : previewImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,badges: null == badges ? _self._badges : badges // ignore: cast_nullable_to_non_nullable
as List<TagResult>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<TagResult>,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as StringResult?,idCode: freezed == idCode ? _self.idCode : idCode // ignore: cast_nullable_to_non_nullable
as String?,paper: freezed == paper ? _self.paper : paper // ignore: cast_nullable_to_non_nullable
as StringResult?,
  ));
}

/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DocumentFragmentCopyWith<$Res>? get parentData {
    if (_self.parentData == null) {
    return null;
  }

  return $DocumentFragmentCopyWith<$Res>(_self.parentData!, (value) {
    return _then(_self.copyWith(parentData: value));
  });
}/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get title {
    if (_self.title == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.title!, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get subtitle {
    if (_self.subtitle == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.subtitle!, (value) {
    return _then(_self.copyWith(subtitle: value));
  });
}/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get uploadTime {
    if (_self.uploadTime == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.uploadTime!, (value) {
    return _then(_self.copyWith(uploadTime: value));
  });
}/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageResultCopyWith<$Res>? get previewImage {
    if (_self.previewImage == null) {
    return null;
  }

  return $ImageResultCopyWith<$Res>(_self.previewImage!, (value) {
    return _then(_self.copyWith(previewImage: value));
  });
}/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get language {
    if (_self.language == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.language!, (value) {
    return _then(_self.copyWith(language: value));
  });
}/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringResultCopyWith<$Res>? get paper {
    if (_self.paper == null) {
    return null;
  }

  return $StringResultCopyWith<$Res>(_self.paper!, (value) {
    return _then(_self.copyWith(paper: value));
  });
}
}

/// @nodoc
mixin _$TagResult {

 StringResult? get text; String? get color; StringResult? get category;
/// Create a copy of TagResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TagResultCopyWith<TagResult> get copyWith => _$TagResultCopyWithImpl<TagResult>(this as TagResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TagResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TagResult&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.category, _this.category) || other.category == _this.category));
}


@override
int get hashCode {
  final _this = this as TagResult;
  return Object.hash(runtimeType,_this.text,_this.color,_this.category);
}

@override
String toString() {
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


class _TagResult implements TagResult {
  const _TagResult({this.text, this.color, this.category});
  

@override final  StringResult? text;
@override final  String? color;
@override final  StringResult? category;

/// Create a copy of TagResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TagResultCopyWith<_TagResult> get copyWith => __$TagResultCopyWithImpl<_TagResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TagResult&&(identical(other.text, text) || other.text == text)&&(identical(other.color, color) || other.color == color)&&(identical(other.category, category) || other.category == category));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,color,category);
}

@override
String toString() {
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

// dart format on
