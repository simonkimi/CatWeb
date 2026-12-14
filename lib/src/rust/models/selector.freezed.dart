// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'selector.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DocumentFragment {

 DocumentFormat get format; String get content;
/// Create a copy of DocumentFragment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentFragmentCopyWith<DocumentFragment> get copyWith => _$DocumentFragmentCopyWithImpl<DocumentFragment>(this as DocumentFragment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DocumentFragment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentFragment&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.content, _this.content) || other.content == _this.content));
}


@override
int get hashCode {
  final _this = this as DocumentFragment;
  return Object.hash(runtimeType,_this.format,_this.content);
}

@override
String toString() {
  final _this = this as DocumentFragment;
  return 'DocumentFragment(format: ${_this.format}, content: ${_this.content})';
}


}

/// @nodoc
abstract mixin class $DocumentFragmentCopyWith<$Res>  {
  factory $DocumentFragmentCopyWith(DocumentFragment value, $Res Function(DocumentFragment) _then) = _$DocumentFragmentCopyWithImpl;
@useResult
$Res call({
 DocumentFormat format, String content
});




}
/// @nodoc
class _$DocumentFragmentCopyWithImpl<$Res>
    implements $DocumentFragmentCopyWith<$Res> {
  _$DocumentFragmentCopyWithImpl(this._self, this._then);

  final DocumentFragment _self;
  final $Res Function(DocumentFragment) _then;

/// Create a copy of DocumentFragment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? format = null,Object? content = null,}) {
  return _then(DocumentFragment(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DocumentFormat,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentFragment].
extension DocumentFragmentPatterns on DocumentFragment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentFragment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentFragment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentFragment value)  $default,){
final _that = this;
switch (_that) {
case _DocumentFragment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentFragment value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentFragment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentFormat format,  String content)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentFragment() when $default != null:
return $default(_that.format,_that.content);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentFormat format,  String content)  $default,) {final _that = this;
switch (_that) {
case _DocumentFragment():
return $default(_that.format,_that.content);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentFormat format,  String content)?  $default,) {final _that = this;
switch (_that) {
case _DocumentFragment() when $default != null:
return $default(_that.format,_that.content);case _:
  return null;

}
}

}

/// @nodoc


class _DocumentFragment implements DocumentFragment {
  const _DocumentFragment({required this.format, required this.content});
  

@override final  DocumentFormat format;
@override final  String content;

/// Create a copy of DocumentFragment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentFragmentCopyWith<_DocumentFragment> get copyWith => __$DocumentFragmentCopyWithImpl<_DocumentFragment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentFragment&&(identical(other.format, format) || other.format == format)&&(identical(other.content, content) || other.content == content));
}


@override
int get hashCode {
    return Object.hash(runtimeType,format,content);
}

@override
String toString() {
    return 'DocumentFragment(format: $format, content: $content)';
}


}

/// @nodoc
abstract mixin class _$DocumentFragmentCopyWith<$Res> implements $DocumentFragmentCopyWith<$Res> {
  factory _$DocumentFragmentCopyWith(_DocumentFragment value, $Res Function(_DocumentFragment) _then) = __$DocumentFragmentCopyWithImpl;
@override @useResult
$Res call({
 DocumentFormat format, String content
});




}
/// @nodoc
class __$DocumentFragmentCopyWithImpl<$Res>
    implements _$DocumentFragmentCopyWith<$Res> {
  __$DocumentFragmentCopyWithImpl(this._self, this._then);

  final _DocumentFragment _self;
  final $Res Function(_DocumentFragment) _then;

/// Create a copy of DocumentFragment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? format = null,Object? content = null,}) {
  return _then(_DocumentFragment(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DocumentFormat,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ExtraSelectorRule {

 String get id; VariableLifetime get lifetime; SelectorRule get selector;
/// Create a copy of ExtraSelectorRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExtraSelectorRuleCopyWith<ExtraSelectorRule> get copyWith => _$ExtraSelectorRuleCopyWithImpl<ExtraSelectorRule>(this as ExtraSelectorRule, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExtraSelectorRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExtraSelectorRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.lifetime, _this.lifetime) || other.lifetime == _this.lifetime)&&(identical(other.selector, _this.selector) || other.selector == _this.selector));
}


@override
int get hashCode {
  final _this = this as ExtraSelectorRule;
  return Object.hash(runtimeType,_this.id,_this.lifetime,_this.selector);
}

@override
String toString() {
  final _this = this as ExtraSelectorRule;
  return 'ExtraSelectorRule(id: ${_this.id}, lifetime: ${_this.lifetime}, selector: ${_this.selector})';
}


}

/// @nodoc
abstract mixin class $ExtraSelectorRuleCopyWith<$Res>  {
  factory $ExtraSelectorRuleCopyWith(ExtraSelectorRule value, $Res Function(ExtraSelectorRule) _then) = _$ExtraSelectorRuleCopyWithImpl;
@useResult
$Res call({
 String id, VariableLifetime lifetime, SelectorRule selector
});


$SelectorRuleCopyWith<$Res> get selector;

}
/// @nodoc
class _$ExtraSelectorRuleCopyWithImpl<$Res>
    implements $ExtraSelectorRuleCopyWith<$Res> {
  _$ExtraSelectorRuleCopyWithImpl(this._self, this._then);

  final ExtraSelectorRule _self;
  final $Res Function(ExtraSelectorRule) _then;

/// Create a copy of ExtraSelectorRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? lifetime = null,Object? selector = null,}) {
  return _then(ExtraSelectorRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,lifetime: null == lifetime ? _self.lifetime : lifetime // ignore: cast_nullable_to_non_nullable
as VariableLifetime,selector: null == selector ? _self.selector : selector // ignore: cast_nullable_to_non_nullable
as SelectorRule,
  ));
}
/// Create a copy of ExtraSelectorRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SelectorRuleCopyWith<$Res> get selector {
  
  return $SelectorRuleCopyWith<$Res>(_self.selector, (value) {
    return _then(_self.copyWith(selector: value));
  });
}
}


/// Adds pattern-matching-related methods to [ExtraSelectorRule].
extension ExtraSelectorRulePatterns on ExtraSelectorRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExtraSelectorRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExtraSelectorRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExtraSelectorRule value)  $default,){
final _that = this;
switch (_that) {
case _ExtraSelectorRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExtraSelectorRule value)?  $default,){
final _that = this;
switch (_that) {
case _ExtraSelectorRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  VariableLifetime lifetime,  SelectorRule selector)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExtraSelectorRule() when $default != null:
return $default(_that.id,_that.lifetime,_that.selector);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  VariableLifetime lifetime,  SelectorRule selector)  $default,) {final _that = this;
switch (_that) {
case _ExtraSelectorRule():
return $default(_that.id,_that.lifetime,_that.selector);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  VariableLifetime lifetime,  SelectorRule selector)?  $default,) {final _that = this;
switch (_that) {
case _ExtraSelectorRule() when $default != null:
return $default(_that.id,_that.lifetime,_that.selector);case _:
  return null;

}
}

}

/// @nodoc


class _ExtraSelectorRule implements ExtraSelectorRule {
  const _ExtraSelectorRule({required this.id, required this.lifetime, required this.selector});
  

@override final  String id;
@override final  VariableLifetime lifetime;
@override final  SelectorRule selector;

/// Create a copy of ExtraSelectorRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExtraSelectorRuleCopyWith<_ExtraSelectorRule> get copyWith => __$ExtraSelectorRuleCopyWithImpl<_ExtraSelectorRule>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExtraSelectorRule&&(identical(other.id, id) || other.id == id)&&(identical(other.lifetime, lifetime) || other.lifetime == lifetime)&&(identical(other.selector, selector) || other.selector == selector));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,lifetime,selector);
}

@override
String toString() {
    return 'ExtraSelectorRule(id: $id, lifetime: $lifetime, selector: $selector)';
}


}

/// @nodoc
abstract mixin class _$ExtraSelectorRuleCopyWith<$Res> implements $ExtraSelectorRuleCopyWith<$Res> {
  factory _$ExtraSelectorRuleCopyWith(_ExtraSelectorRule value, $Res Function(_ExtraSelectorRule) _then) = __$ExtraSelectorRuleCopyWithImpl;
@override @useResult
$Res call({
 String id, VariableLifetime lifetime, SelectorRule selector
});


@override $SelectorRuleCopyWith<$Res> get selector;

}
/// @nodoc
class __$ExtraSelectorRuleCopyWithImpl<$Res>
    implements _$ExtraSelectorRuleCopyWith<$Res> {
  __$ExtraSelectorRuleCopyWithImpl(this._self, this._then);

  final _ExtraSelectorRule _self;
  final $Res Function(_ExtraSelectorRule) _then;

/// Create a copy of ExtraSelectorRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? lifetime = null,Object? selector = null,}) {
  return _then(_ExtraSelectorRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,lifetime: null == lifetime ? _self.lifetime : lifetime // ignore: cast_nullable_to_non_nullable
as VariableLifetime,selector: null == selector ? _self.selector : selector // ignore: cast_nullable_to_non_nullable
as SelectorRule,
  ));
}

/// Create a copy of ExtraSelectorRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SelectorRuleCopyWith<$Res> get selector {
  
  return $SelectorRuleCopyWith<$Res>(_self.selector, (value) {
    return _then(_self.copyWith(selector: value));
  });
}
}

/// @nodoc
mixin _$ParserConfig {

 DocumentFormat get format; Map<String, String> get imageTransforms; Map<String, SelectorRule> get selectors; List<ExtraSelectorRule> get extras; String get postProcessScript;
/// Create a copy of ParserConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserConfigCopyWith<ParserConfig> get copyWith => _$ParserConfigCopyWithImpl<ParserConfig>(this as ParserConfig, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParserConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserConfig&&(identical(other.format, _this.format) || other.format == _this.format)&&const DeepCollectionEquality().equals(other.imageTransforms, _this.imageTransforms)&&const DeepCollectionEquality().equals(other.selectors, _this.selectors)&&const DeepCollectionEquality().equals(other.extras, _this.extras)&&(identical(other.postProcessScript, _this.postProcessScript) || other.postProcessScript == _this.postProcessScript));
}


@override
int get hashCode {
  final _this = this as ParserConfig;
  return Object.hash(runtimeType,_this.format,const DeepCollectionEquality().hash(_this.imageTransforms),const DeepCollectionEquality().hash(_this.selectors),const DeepCollectionEquality().hash(_this.extras),_this.postProcessScript);
}

@override
String toString() {
  final _this = this as ParserConfig;
  return 'ParserConfig(format: ${_this.format}, imageTransforms: ${_this.imageTransforms}, selectors: ${_this.selectors}, extras: ${_this.extras}, postProcessScript: ${_this.postProcessScript})';
}


}

/// @nodoc
abstract mixin class $ParserConfigCopyWith<$Res>  {
  factory $ParserConfigCopyWith(ParserConfig value, $Res Function(ParserConfig) _then) = _$ParserConfigCopyWithImpl;
@useResult
$Res call({
 DocumentFormat format, Map<String, String> imageTransforms, Map<String, SelectorRule> selectors, List<ExtraSelectorRule> extras, String postProcessScript
});




}
/// @nodoc
class _$ParserConfigCopyWithImpl<$Res>
    implements $ParserConfigCopyWith<$Res> {
  _$ParserConfigCopyWithImpl(this._self, this._then);

  final ParserConfig _self;
  final $Res Function(ParserConfig) _then;

/// Create a copy of ParserConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? format = null,Object? imageTransforms = null,Object? selectors = null,Object? extras = null,Object? postProcessScript = null,}) {
  return _then(ParserConfig(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DocumentFormat,imageTransforms: null == imageTransforms ? _self.imageTransforms : imageTransforms // ignore: cast_nullable_to_non_nullable
as Map<String, String>,selectors: null == selectors ? _self.selectors : selectors // ignore: cast_nullable_to_non_nullable
as Map<String, SelectorRule>,extras: null == extras ? _self.extras : extras // ignore: cast_nullable_to_non_nullable
as List<ExtraSelectorRule>,postProcessScript: null == postProcessScript ? _self.postProcessScript : postProcessScript // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ParserConfig].
extension ParserConfigPatterns on ParserConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParserConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParserConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParserConfig value)  $default,){
final _that = this;
switch (_that) {
case _ParserConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParserConfig value)?  $default,){
final _that = this;
switch (_that) {
case _ParserConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentFormat format,  Map<String, String> imageTransforms,  Map<String, SelectorRule> selectors,  List<ExtraSelectorRule> extras,  String postProcessScript)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParserConfig() when $default != null:
return $default(_that.format,_that.imageTransforms,_that.selectors,_that.extras,_that.postProcessScript);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentFormat format,  Map<String, String> imageTransforms,  Map<String, SelectorRule> selectors,  List<ExtraSelectorRule> extras,  String postProcessScript)  $default,) {final _that = this;
switch (_that) {
case _ParserConfig():
return $default(_that.format,_that.imageTransforms,_that.selectors,_that.extras,_that.postProcessScript);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentFormat format,  Map<String, String> imageTransforms,  Map<String, SelectorRule> selectors,  List<ExtraSelectorRule> extras,  String postProcessScript)?  $default,) {final _that = this;
switch (_that) {
case _ParserConfig() when $default != null:
return $default(_that.format,_that.imageTransforms,_that.selectors,_that.extras,_that.postProcessScript);case _:
  return null;

}
}

}

/// @nodoc


class _ParserConfig implements ParserConfig {
  const _ParserConfig({required this.format, required  Map<String, String> imageTransforms, required  Map<String, SelectorRule> selectors, required  List<ExtraSelectorRule> extras, required this.postProcessScript}): _imageTransforms = imageTransforms,_selectors = selectors,_extras = extras;
  

@override final  DocumentFormat format;
 final  Map<String, String> _imageTransforms;
@override Map<String, String> get imageTransforms {
  if (_imageTransforms is EqualUnmodifiableMapView) return _imageTransforms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_imageTransforms);
}

 final  Map<String, SelectorRule> _selectors;
@override Map<String, SelectorRule> get selectors {
  if (_selectors is EqualUnmodifiableMapView) return _selectors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_selectors);
}

 final  List<ExtraSelectorRule> _extras;
@override List<ExtraSelectorRule> get extras {
  if (_extras is EqualUnmodifiableListView) return _extras;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_extras);
}

@override final  String postProcessScript;

/// Create a copy of ParserConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParserConfigCopyWith<_ParserConfig> get copyWith => __$ParserConfigCopyWithImpl<_ParserConfig>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParserConfig&&(identical(other.format, format) || other.format == format)&&const DeepCollectionEquality().equals(other.imageTransforms, _imageTransforms)&&const DeepCollectionEquality().equals(other.selectors, _selectors)&&const DeepCollectionEquality().equals(other.extras, _extras)&&(identical(other.postProcessScript, postProcessScript) || other.postProcessScript == postProcessScript));
}


@override
int get hashCode {
    return Object.hash(runtimeType,format,const DeepCollectionEquality().hash(_imageTransforms),const DeepCollectionEquality().hash(_selectors),const DeepCollectionEquality().hash(_extras),postProcessScript);
}

@override
String toString() {
    return 'ParserConfig(format: $format, imageTransforms: $imageTransforms, selectors: $selectors, extras: $extras, postProcessScript: $postProcessScript)';
}


}

/// @nodoc
abstract mixin class _$ParserConfigCopyWith<$Res> implements $ParserConfigCopyWith<$Res> {
  factory _$ParserConfigCopyWith(_ParserConfig value, $Res Function(_ParserConfig) _then) = __$ParserConfigCopyWithImpl;
@override @useResult
$Res call({
 DocumentFormat format, Map<String, String> imageTransforms, Map<String, SelectorRule> selectors, List<ExtraSelectorRule> extras, String postProcessScript
});




}
/// @nodoc
class __$ParserConfigCopyWithImpl<$Res>
    implements _$ParserConfigCopyWith<$Res> {
  __$ParserConfigCopyWithImpl(this._self, this._then);

  final _ParserConfig _self;
  final $Res Function(_ParserConfig) _then;

/// Create a copy of ParserConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? format = null,Object? imageTransforms = null,Object? selectors = null,Object? extras = null,Object? postProcessScript = null,}) {
  return _then(_ParserConfig(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DocumentFormat,imageTransforms: null == imageTransforms ? _self._imageTransforms : imageTransforms // ignore: cast_nullable_to_non_nullable
as Map<String, String>,selectors: null == selectors ? _self._selectors : selectors // ignore: cast_nullable_to_non_nullable
as Map<String, SelectorRule>,extras: null == extras ? _self._extras : extras // ignore: cast_nullable_to_non_nullable
as List<ExtraSelectorRule>,postProcessScript: null == postProcessScript ? _self.postProcessScript : postProcessScript // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$SelectorRule {

 String? get source; String get selector; SelectorQueryType get queryType; SelectorFunctionType get function; String get parameter; String get regex; String get replace; SelectorScript get script; String get defaultValue;
/// Create a copy of SelectorRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SelectorRuleCopyWith<SelectorRule> get copyWith => _$SelectorRuleCopyWithImpl<SelectorRule>(this as SelectorRule, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SelectorRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SelectorRule&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.selector, _this.selector) || other.selector == _this.selector)&&(identical(other.queryType, _this.queryType) || other.queryType == _this.queryType)&&(identical(other.function, _this.function) || other.function == _this.function)&&(identical(other.parameter, _this.parameter) || other.parameter == _this.parameter)&&(identical(other.regex, _this.regex) || other.regex == _this.regex)&&(identical(other.replace, _this.replace) || other.replace == _this.replace)&&(identical(other.script, _this.script) || other.script == _this.script)&&(identical(other.defaultValue, _this.defaultValue) || other.defaultValue == _this.defaultValue));
}


@override
int get hashCode {
  final _this = this as SelectorRule;
  return Object.hash(runtimeType,_this.source,_this.selector,_this.queryType,_this.function,_this.parameter,_this.regex,_this.replace,_this.script,_this.defaultValue);
}

@override
String toString() {
  final _this = this as SelectorRule;
  return 'SelectorRule(source: ${_this.source}, selector: ${_this.selector}, queryType: ${_this.queryType}, function: ${_this.function}, parameter: ${_this.parameter}, regex: ${_this.regex}, replace: ${_this.replace}, script: ${_this.script}, defaultValue: ${_this.defaultValue})';
}


}

/// @nodoc
abstract mixin class $SelectorRuleCopyWith<$Res>  {
  factory $SelectorRuleCopyWith(SelectorRule value, $Res Function(SelectorRule) _then) = _$SelectorRuleCopyWithImpl;
@useResult
$Res call({
 String? source, String selector, SelectorQueryType queryType, SelectorFunctionType function, String parameter, String regex, String replace, SelectorScript script, String defaultValue
});


$SelectorScriptCopyWith<$Res> get script;

}
/// @nodoc
class _$SelectorRuleCopyWithImpl<$Res>
    implements $SelectorRuleCopyWith<$Res> {
  _$SelectorRuleCopyWithImpl(this._self, this._then);

  final SelectorRule _self;
  final $Res Function(SelectorRule) _then;

/// Create a copy of SelectorRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? source = freezed,Object? selector = null,Object? queryType = null,Object? function = null,Object? parameter = null,Object? regex = null,Object? replace = null,Object? script = null,Object? defaultValue = null,}) {
  return _then(SelectorRule(
source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,selector: null == selector ? _self.selector : selector // ignore: cast_nullable_to_non_nullable
as String,queryType: null == queryType ? _self.queryType : queryType // ignore: cast_nullable_to_non_nullable
as SelectorQueryType,function: null == function ? _self.function : function // ignore: cast_nullable_to_non_nullable
as SelectorFunctionType,parameter: null == parameter ? _self.parameter : parameter // ignore: cast_nullable_to_non_nullable
as String,regex: null == regex ? _self.regex : regex // ignore: cast_nullable_to_non_nullable
as String,replace: null == replace ? _self.replace : replace // ignore: cast_nullable_to_non_nullable
as String,script: null == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as SelectorScript,defaultValue: null == defaultValue ? _self.defaultValue : defaultValue // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of SelectorRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SelectorScriptCopyWith<$Res> get script {
  
  return $SelectorScriptCopyWith<$Res>(_self.script, (value) {
    return _then(_self.copyWith(script: value));
  });
}
}


/// Adds pattern-matching-related methods to [SelectorRule].
extension SelectorRulePatterns on SelectorRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SelectorRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SelectorRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SelectorRule value)  $default,){
final _that = this;
switch (_that) {
case _SelectorRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SelectorRule value)?  $default,){
final _that = this;
switch (_that) {
case _SelectorRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? source,  String selector,  SelectorQueryType queryType,  SelectorFunctionType function,  String parameter,  String regex,  String replace,  SelectorScript script,  String defaultValue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SelectorRule() when $default != null:
return $default(_that.source,_that.selector,_that.queryType,_that.function,_that.parameter,_that.regex,_that.replace,_that.script,_that.defaultValue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? source,  String selector,  SelectorQueryType queryType,  SelectorFunctionType function,  String parameter,  String regex,  String replace,  SelectorScript script,  String defaultValue)  $default,) {final _that = this;
switch (_that) {
case _SelectorRule():
return $default(_that.source,_that.selector,_that.queryType,_that.function,_that.parameter,_that.regex,_that.replace,_that.script,_that.defaultValue);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? source,  String selector,  SelectorQueryType queryType,  SelectorFunctionType function,  String parameter,  String regex,  String replace,  SelectorScript script,  String defaultValue)?  $default,) {final _that = this;
switch (_that) {
case _SelectorRule() when $default != null:
return $default(_that.source,_that.selector,_that.queryType,_that.function,_that.parameter,_that.regex,_that.replace,_that.script,_that.defaultValue);case _:
  return null;

}
}

}

/// @nodoc


class _SelectorRule implements SelectorRule {
  const _SelectorRule({this.source, required this.selector, required this.queryType, required this.function, required this.parameter, required this.regex, required this.replace, required this.script, required this.defaultValue});
  

@override final  String? source;
@override final  String selector;
@override final  SelectorQueryType queryType;
@override final  SelectorFunctionType function;
@override final  String parameter;
@override final  String regex;
@override final  String replace;
@override final  SelectorScript script;
@override final  String defaultValue;

/// Create a copy of SelectorRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SelectorRuleCopyWith<_SelectorRule> get copyWith => __$SelectorRuleCopyWithImpl<_SelectorRule>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SelectorRule&&(identical(other.source, source) || other.source == source)&&(identical(other.selector, selector) || other.selector == selector)&&(identical(other.queryType, queryType) || other.queryType == queryType)&&(identical(other.function, function) || other.function == function)&&(identical(other.parameter, parameter) || other.parameter == parameter)&&(identical(other.regex, regex) || other.regex == regex)&&(identical(other.replace, replace) || other.replace == replace)&&(identical(other.script, script) || other.script == script)&&(identical(other.defaultValue, defaultValue) || other.defaultValue == defaultValue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source,selector,queryType,function,parameter,regex,replace,script,defaultValue);
}

@override
String toString() {
    return 'SelectorRule(source: $source, selector: $selector, queryType: $queryType, function: $function, parameter: $parameter, regex: $regex, replace: $replace, script: $script, defaultValue: $defaultValue)';
}


}

/// @nodoc
abstract mixin class _$SelectorRuleCopyWith<$Res> implements $SelectorRuleCopyWith<$Res> {
  factory _$SelectorRuleCopyWith(_SelectorRule value, $Res Function(_SelectorRule) _then) = __$SelectorRuleCopyWithImpl;
@override @useResult
$Res call({
 String? source, String selector, SelectorQueryType queryType, SelectorFunctionType function, String parameter, String regex, String replace, SelectorScript script, String defaultValue
});


@override $SelectorScriptCopyWith<$Res> get script;

}
/// @nodoc
class __$SelectorRuleCopyWithImpl<$Res>
    implements _$SelectorRuleCopyWith<$Res> {
  __$SelectorRuleCopyWithImpl(this._self, this._then);

  final _SelectorRule _self;
  final $Res Function(_SelectorRule) _then;

/// Create a copy of SelectorRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = freezed,Object? selector = null,Object? queryType = null,Object? function = null,Object? parameter = null,Object? regex = null,Object? replace = null,Object? script = null,Object? defaultValue = null,}) {
  return _then(_SelectorRule(
source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,selector: null == selector ? _self.selector : selector // ignore: cast_nullable_to_non_nullable
as String,queryType: null == queryType ? _self.queryType : queryType // ignore: cast_nullable_to_non_nullable
as SelectorQueryType,function: null == function ? _self.function : function // ignore: cast_nullable_to_non_nullable
as SelectorFunctionType,parameter: null == parameter ? _self.parameter : parameter // ignore: cast_nullable_to_non_nullable
as String,regex: null == regex ? _self.regex : regex // ignore: cast_nullable_to_non_nullable
as String,replace: null == replace ? _self.replace : replace // ignore: cast_nullable_to_non_nullable
as String,script: null == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as SelectorScript,defaultValue: null == defaultValue ? _self.defaultValue : defaultValue // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of SelectorRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SelectorScriptCopyWith<$Res> get script {
  
  return $SelectorScriptCopyWith<$Res>(_self.script, (value) {
    return _then(_self.copyWith(script: value));
  });
}
}

/// @nodoc
mixin _$SelectorScript {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SelectorScript);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SelectorScript()';
}


}

/// @nodoc
class $SelectorScriptCopyWith<$Res>  {
$SelectorScriptCopyWith(SelectorScript _, $Res Function(SelectorScript) __);
}


/// Adds pattern-matching-related methods to [SelectorScript].
extension SelectorScriptPatterns on SelectorScript {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SelectorScript_Output value)?  output,TResult Function( SelectorScript_Replace value)?  replace,TResult Function( SelectorScript_JavaScript value)?  javaScript,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SelectorScript_Output() when output != null:
return output(_that);case SelectorScript_Replace() when replace != null:
return replace(_that);case SelectorScript_JavaScript() when javaScript != null:
return javaScript(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SelectorScript_Output value)  output,required TResult Function( SelectorScript_Replace value)  replace,required TResult Function( SelectorScript_JavaScript value)  javaScript,}){
final _that = this;
switch (_that) {
case SelectorScript_Output():
return output(_that);case SelectorScript_Replace():
return replace(_that);case SelectorScript_JavaScript():
return javaScript(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SelectorScript_Output value)?  output,TResult? Function( SelectorScript_Replace value)?  replace,TResult? Function( SelectorScript_JavaScript value)?  javaScript,}){
final _that = this;
switch (_that) {
case SelectorScript_Output() when output != null:
return output(_that);case SelectorScript_Replace() when replace != null:
return replace(_that);case SelectorScript_JavaScript() when javaScript != null:
return javaScript(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  output,TResult Function( Map<String, String> values)?  replace,TResult Function( String source)?  javaScript,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SelectorScript_Output() when output != null:
return output();case SelectorScript_Replace() when replace != null:
return replace(_that.values);case SelectorScript_JavaScript() when javaScript != null:
return javaScript(_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  output,required TResult Function( Map<String, String> values)  replace,required TResult Function( String source)  javaScript,}) {final _that = this;
switch (_that) {
case SelectorScript_Output():
return output();case SelectorScript_Replace():
return replace(_that.values);case SelectorScript_JavaScript():
return javaScript(_that.source);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  output,TResult? Function( Map<String, String> values)?  replace,TResult? Function( String source)?  javaScript,}) {final _that = this;
switch (_that) {
case SelectorScript_Output() when output != null:
return output();case SelectorScript_Replace() when replace != null:
return replace(_that.values);case SelectorScript_JavaScript() when javaScript != null:
return javaScript(_that.source);case _:
  return null;

}
}

}

/// @nodoc


class SelectorScript_Output extends SelectorScript {
  const SelectorScript_Output(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SelectorScript_Output);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SelectorScript.output()';
}


}




/// @nodoc


class SelectorScript_Replace extends SelectorScript {
  const SelectorScript_Replace({required  Map<String, String> values}): _values = values,super._();
  

 final  Map<String, String> _values;
 Map<String, String> get values {
  if (_values is EqualUnmodifiableMapView) return _values;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_values);
}


/// Create a copy of SelectorScript
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SelectorScript_ReplaceCopyWith<SelectorScript_Replace> get copyWith => _$SelectorScript_ReplaceCopyWithImpl<SelectorScript_Replace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SelectorScript_Replace&&const DeepCollectionEquality().equals(other.values, _values));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_values));
}

@override
String toString() {
    return 'SelectorScript.replace(values: $values)';
}


}

/// @nodoc
abstract mixin class $SelectorScript_ReplaceCopyWith<$Res> implements $SelectorScriptCopyWith<$Res> {
  factory $SelectorScript_ReplaceCopyWith(SelectorScript_Replace value, $Res Function(SelectorScript_Replace) _then) = _$SelectorScript_ReplaceCopyWithImpl;
@useResult
$Res call({
 Map<String, String> values
});




}
/// @nodoc
class _$SelectorScript_ReplaceCopyWithImpl<$Res>
    implements $SelectorScript_ReplaceCopyWith<$Res> {
  _$SelectorScript_ReplaceCopyWithImpl(this._self, this._then);

  final SelectorScript_Replace _self;
  final $Res Function(SelectorScript_Replace) _then;

/// Create a copy of SelectorScript
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? values = null,}) {
  return _then(SelectorScript_Replace(
values: null == values ? _self._values : values // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

/// @nodoc


class SelectorScript_JavaScript extends SelectorScript {
  const SelectorScript_JavaScript({required this.source}): super._();
  

 final  String source;

/// Create a copy of SelectorScript
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SelectorScript_JavaScriptCopyWith<SelectorScript_JavaScript> get copyWith => _$SelectorScript_JavaScriptCopyWithImpl<SelectorScript_JavaScript>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SelectorScript_JavaScript&&(identical(other.source, source) || other.source == source));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source);
}

@override
String toString() {
    return 'SelectorScript.javaScript(source: $source)';
}


}

/// @nodoc
abstract mixin class $SelectorScript_JavaScriptCopyWith<$Res> implements $SelectorScriptCopyWith<$Res> {
  factory $SelectorScript_JavaScriptCopyWith(SelectorScript_JavaScript value, $Res Function(SelectorScript_JavaScript) _then) = _$SelectorScript_JavaScriptCopyWithImpl;
@useResult
$Res call({
 String source
});




}
/// @nodoc
class _$SelectorScript_JavaScriptCopyWithImpl<$Res>
    implements $SelectorScript_JavaScriptCopyWith<$Res> {
  _$SelectorScript_JavaScriptCopyWithImpl(this._self, this._then);

  final SelectorScript_JavaScript _self;
  final $Res Function(SelectorScript_JavaScript) _then;

/// Create a copy of SelectorScript
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? source = null,}) {
  return _then(SelectorScript_JavaScript(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
