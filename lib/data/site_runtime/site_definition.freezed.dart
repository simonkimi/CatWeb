// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'site_definition.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SiteMeta {

 String get id; String get name; String get namespace; String get baseUrl; String get version; String get description; String get author; String get supportUrl;
/// Create a copy of SiteMeta
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteMetaCopyWith<SiteMeta> get copyWith => _$SiteMetaCopyWithImpl<SiteMeta>(this as SiteMeta, _$identity);

  /// Serializes this SiteMeta to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SiteMeta;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiteMeta&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.namespace, _this.namespace) || other.namespace == _this.namespace)&&(identical(other.baseUrl, _this.baseUrl) || other.baseUrl == _this.baseUrl)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.supportUrl, _this.supportUrl) || other.supportUrl == _this.supportUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SiteMeta;
  return Object.hash(runtimeType,_this.id,_this.name,_this.namespace,_this.baseUrl,_this.version,_this.description,_this.author,_this.supportUrl);
}

@override
String toString() {
  final _this = this as SiteMeta;
  return 'SiteMeta(id: ${_this.id}, name: ${_this.name}, namespace: ${_this.namespace}, baseUrl: ${_this.baseUrl}, version: ${_this.version}, description: ${_this.description}, author: ${_this.author}, supportUrl: ${_this.supportUrl})';
}


}

/// @nodoc
abstract mixin class $SiteMetaCopyWith<$Res>  {
  factory $SiteMetaCopyWith(SiteMeta value, $Res Function(SiteMeta) _then) = _$SiteMetaCopyWithImpl;
@useResult
$Res call({
 String id, String name, String namespace, String baseUrl, String version, String description, String author, String supportUrl
});




}
/// @nodoc
class _$SiteMetaCopyWithImpl<$Res>
    implements $SiteMetaCopyWith<$Res> {
  _$SiteMetaCopyWithImpl(this._self, this._then);

  final SiteMeta _self;
  final $Res Function(SiteMeta) _then;

/// Create a copy of SiteMeta
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? namespace = null,Object? baseUrl = null,Object? version = null,Object? description = null,Object? author = null,Object? supportUrl = null,}) {
  return _then(SiteMeta(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,namespace: null == namespace ? _self.namespace : namespace // ignore: cast_nullable_to_non_nullable
as String,baseUrl: null == baseUrl ? _self.baseUrl : baseUrl // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,supportUrl: null == supportUrl ? _self.supportUrl : supportUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SiteMeta].
extension SiteMetaPatterns on SiteMeta {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiteMeta value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiteMeta() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiteMeta value)  $default,){
final _that = this;
switch (_that) {
case _SiteMeta():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiteMeta value)?  $default,){
final _that = this;
switch (_that) {
case _SiteMeta() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String namespace,  String baseUrl,  String version,  String description,  String author,  String supportUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiteMeta() when $default != null:
return $default(_that.id,_that.name,_that.namespace,_that.baseUrl,_that.version,_that.description,_that.author,_that.supportUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String namespace,  String baseUrl,  String version,  String description,  String author,  String supportUrl)  $default,) {final _that = this;
switch (_that) {
case _SiteMeta():
return $default(_that.id,_that.name,_that.namespace,_that.baseUrl,_that.version,_that.description,_that.author,_that.supportUrl);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String namespace,  String baseUrl,  String version,  String description,  String author,  String supportUrl)?  $default,) {final _that = this;
switch (_that) {
case _SiteMeta() when $default != null:
return $default(_that.id,_that.name,_that.namespace,_that.baseUrl,_that.version,_that.description,_that.author,_that.supportUrl);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _SiteMeta implements SiteMeta {
  const _SiteMeta({this.id = '', this.name = '', this.namespace = '', this.baseUrl = '', this.version = '', this.description = '', this.author = '', this.supportUrl = ''});
  factory _SiteMeta.fromJson(Map<String, dynamic> json) => _$SiteMetaFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String name;
@override@JsonKey() final  String namespace;
@override@JsonKey() final  String baseUrl;
@override@JsonKey() final  String version;
@override@JsonKey() final  String description;
@override@JsonKey() final  String author;
@override@JsonKey() final  String supportUrl;

/// Create a copy of SiteMeta
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteMetaCopyWith<_SiteMeta> get copyWith => __$SiteMetaCopyWithImpl<_SiteMeta>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SiteMetaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiteMeta&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.namespace, namespace) || other.namespace == namespace)&&(identical(other.baseUrl, baseUrl) || other.baseUrl == baseUrl)&&(identical(other.version, version) || other.version == version)&&(identical(other.description, description) || other.description == description)&&(identical(other.author, author) || other.author == author)&&(identical(other.supportUrl, supportUrl) || other.supportUrl == supportUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,namespace,baseUrl,version,description,author,supportUrl);
}

@override
String toString() {
    return 'SiteMeta(id: $id, name: $name, namespace: $namespace, baseUrl: $baseUrl, version: $version, description: $description, author: $author, supportUrl: $supportUrl)';
}


}

/// @nodoc
abstract mixin class _$SiteMetaCopyWith<$Res> implements $SiteMetaCopyWith<$Res> {
  factory _$SiteMetaCopyWith(_SiteMeta value, $Res Function(_SiteMeta) _then) = __$SiteMetaCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String namespace, String baseUrl, String version, String description, String author, String supportUrl
});




}
/// @nodoc
class __$SiteMetaCopyWithImpl<$Res>
    implements _$SiteMetaCopyWith<$Res> {
  __$SiteMetaCopyWithImpl(this._self, this._then);

  final _SiteMeta _self;
  final $Res Function(_SiteMeta) _then;

/// Create a copy of SiteMeta
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? namespace = null,Object? baseUrl = null,Object? version = null,Object? description = null,Object? author = null,Object? supportUrl = null,}) {
  return _then(_SiteMeta(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,namespace: null == namespace ? _self.namespace : namespace // ignore: cast_nullable_to_non_nullable
as String,baseUrl: null == baseUrl ? _self.baseUrl : baseUrl // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,supportUrl: null == supportUrl ? _self.supportUrl : supportUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SiteUpdate {

 String get downloadURL; String get updateURL;
/// Create a copy of SiteUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteUpdateCopyWith<SiteUpdate> get copyWith => _$SiteUpdateCopyWithImpl<SiteUpdate>(this as SiteUpdate, _$identity);

  /// Serializes this SiteUpdate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SiteUpdate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiteUpdate&&(identical(other.downloadURL, _this.downloadURL) || other.downloadURL == _this.downloadURL)&&(identical(other.updateURL, _this.updateURL) || other.updateURL == _this.updateURL));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SiteUpdate;
  return Object.hash(runtimeType,_this.downloadURL,_this.updateURL);
}

@override
String toString() {
  final _this = this as SiteUpdate;
  return 'SiteUpdate(downloadURL: ${_this.downloadURL}, updateURL: ${_this.updateURL})';
}


}

/// @nodoc
abstract mixin class $SiteUpdateCopyWith<$Res>  {
  factory $SiteUpdateCopyWith(SiteUpdate value, $Res Function(SiteUpdate) _then) = _$SiteUpdateCopyWithImpl;
@useResult
$Res call({
 String downloadURL, String updateURL
});




}
/// @nodoc
class _$SiteUpdateCopyWithImpl<$Res>
    implements $SiteUpdateCopyWith<$Res> {
  _$SiteUpdateCopyWithImpl(this._self, this._then);

  final SiteUpdate _self;
  final $Res Function(SiteUpdate) _then;

/// Create a copy of SiteUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? downloadURL = null,Object? updateURL = null,}) {
  return _then(SiteUpdate(
downloadURL: null == downloadURL ? _self.downloadURL : downloadURL // ignore: cast_nullable_to_non_nullable
as String,updateURL: null == updateURL ? _self.updateURL : updateURL // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SiteUpdate].
extension SiteUpdatePatterns on SiteUpdate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiteUpdate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiteUpdate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiteUpdate value)  $default,){
final _that = this;
switch (_that) {
case _SiteUpdate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiteUpdate value)?  $default,){
final _that = this;
switch (_that) {
case _SiteUpdate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String downloadURL,  String updateURL)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiteUpdate() when $default != null:
return $default(_that.downloadURL,_that.updateURL);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String downloadURL,  String updateURL)  $default,) {final _that = this;
switch (_that) {
case _SiteUpdate():
return $default(_that.downloadURL,_that.updateURL);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String downloadURL,  String updateURL)?  $default,) {final _that = this;
switch (_that) {
case _SiteUpdate() when $default != null:
return $default(_that.downloadURL,_that.updateURL);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _SiteUpdate implements SiteUpdate {
  const _SiteUpdate({this.downloadURL = '', this.updateURL = ''});
  factory _SiteUpdate.fromJson(Map<String, dynamic> json) => _$SiteUpdateFromJson(json);

@override@JsonKey() final  String downloadURL;
@override@JsonKey() final  String updateURL;

/// Create a copy of SiteUpdate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteUpdateCopyWith<_SiteUpdate> get copyWith => __$SiteUpdateCopyWithImpl<_SiteUpdate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SiteUpdateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiteUpdate&&(identical(other.downloadURL, downloadURL) || other.downloadURL == downloadURL)&&(identical(other.updateURL, updateURL) || other.updateURL == updateURL));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,downloadURL,updateURL);
}

@override
String toString() {
    return 'SiteUpdate(downloadURL: $downloadURL, updateURL: $updateURL)';
}


}

/// @nodoc
abstract mixin class _$SiteUpdateCopyWith<$Res> implements $SiteUpdateCopyWith<$Res> {
  factory _$SiteUpdateCopyWith(_SiteUpdate value, $Res Function(_SiteUpdate) _then) = __$SiteUpdateCopyWithImpl;
@override @useResult
$Res call({
 String downloadURL, String updateURL
});




}
/// @nodoc
class __$SiteUpdateCopyWithImpl<$Res>
    implements _$SiteUpdateCopyWith<$Res> {
  __$SiteUpdateCopyWithImpl(this._self, this._then);

  final _SiteUpdate _self;
  final $Res Function(_SiteUpdate) _then;

/// Create a copy of SiteUpdate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? downloadURL = null,Object? updateURL = null,}) {
  return _then(_SiteUpdate(
downloadURL: null == downloadURL ? _self.downloadURL : downloadURL // ignore: cast_nullable_to_non_nullable
as String,updateURL: null == updateURL ? _self.updateURL : updateURL // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ImageTransformerRule {

 String get id; String get name; String get script;
/// Create a copy of ImageTransformerRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageTransformerRuleCopyWith<ImageTransformerRule> get copyWith => _$ImageTransformerRuleCopyWithImpl<ImageTransformerRule>(this as ImageTransformerRule, _$identity);

  /// Serializes this ImageTransformerRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ImageTransformerRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageTransformerRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.script, _this.script) || other.script == _this.script));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ImageTransformerRule;
  return Object.hash(runtimeType,_this.id,_this.name,_this.script);
}

@override
String toString() {
  final _this = this as ImageTransformerRule;
  return 'ImageTransformerRule(id: ${_this.id}, name: ${_this.name}, script: ${_this.script})';
}


}

/// @nodoc
abstract mixin class $ImageTransformerRuleCopyWith<$Res>  {
  factory $ImageTransformerRuleCopyWith(ImageTransformerRule value, $Res Function(ImageTransformerRule) _then) = _$ImageTransformerRuleCopyWithImpl;
@useResult
$Res call({
 String id, String name, String script
});




}
/// @nodoc
class _$ImageTransformerRuleCopyWithImpl<$Res>
    implements $ImageTransformerRuleCopyWith<$Res> {
  _$ImageTransformerRuleCopyWithImpl(this._self, this._then);

  final ImageTransformerRule _self;
  final $Res Function(ImageTransformerRule) _then;

/// Create a copy of ImageTransformerRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? script = null,}) {
  return _then(ImageTransformerRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,script: null == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ImageTransformerRule].
extension ImageTransformerRulePatterns on ImageTransformerRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageTransformerRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageTransformerRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageTransformerRule value)  $default,){
final _that = this;
switch (_that) {
case _ImageTransformerRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageTransformerRule value)?  $default,){
final _that = this;
switch (_that) {
case _ImageTransformerRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String script)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageTransformerRule() when $default != null:
return $default(_that.id,_that.name,_that.script);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String script)  $default,) {final _that = this;
switch (_that) {
case _ImageTransformerRule():
return $default(_that.id,_that.name,_that.script);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String script)?  $default,) {final _that = this;
switch (_that) {
case _ImageTransformerRule() when $default != null:
return $default(_that.id,_that.name,_that.script);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ImageTransformerRule implements ImageTransformerRule {
  const _ImageTransformerRule({required this.id, required this.name, required this.script});
  factory _ImageTransformerRule.fromJson(Map<String, dynamic> json) => _$ImageTransformerRuleFromJson(json);

@override final  String id;
@override final  String name;
@override final  String script;

/// Create a copy of ImageTransformerRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageTransformerRuleCopyWith<_ImageTransformerRule> get copyWith => __$ImageTransformerRuleCopyWithImpl<_ImageTransformerRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ImageTransformerRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageTransformerRule&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.script, script) || other.script == script));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,script);
}

@override
String toString() {
    return 'ImageTransformerRule(id: $id, name: $name, script: $script)';
}


}

/// @nodoc
abstract mixin class _$ImageTransformerRuleCopyWith<$Res> implements $ImageTransformerRuleCopyWith<$Res> {
  factory _$ImageTransformerRuleCopyWith(_ImageTransformerRule value, $Res Function(_ImageTransformerRule) _then) = __$ImageTransformerRuleCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String script
});




}
/// @nodoc
class __$ImageTransformerRuleCopyWithImpl<$Res>
    implements _$ImageTransformerRuleCopyWith<$Res> {
  __$ImageTransformerRuleCopyWithImpl(this._self, this._then);

  final _ImageTransformerRule _self;
  final $Res Function(_ImageTransformerRule) _then;

/// Create a copy of ImageTransformerRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? script = null,}) {
  return _then(_ImageTransformerRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,script: null == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SiteDefinition {

 int get schemaVersion; SiteMeta get meta; SiteUpdate get update; SiteOptions get options; List<ImageTransformerRule> get imageTransformers; List<ActionRule> get actions; List<ParserRule> get parsers; List<EndpointRule> get endpoints;
/// Create a copy of SiteDefinition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteDefinitionCopyWith<SiteDefinition> get copyWith => _$SiteDefinitionCopyWithImpl<SiteDefinition>(this as SiteDefinition, _$identity);

  /// Serializes this SiteDefinition to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SiteDefinition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiteDefinition&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.meta, _this.meta) || other.meta == _this.meta)&&(identical(other.update, _this.update) || other.update == _this.update)&&(identical(other.options, _this.options) || other.options == _this.options)&&const DeepCollectionEquality().equals(other.imageTransformers, _this.imageTransformers)&&const DeepCollectionEquality().equals(other.actions, _this.actions)&&const DeepCollectionEquality().equals(other.parsers, _this.parsers)&&const DeepCollectionEquality().equals(other.endpoints, _this.endpoints));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SiteDefinition;
  return Object.hash(runtimeType,_this.schemaVersion,_this.meta,_this.update,_this.options,const DeepCollectionEquality().hash(_this.imageTransformers),const DeepCollectionEquality().hash(_this.actions),const DeepCollectionEquality().hash(_this.parsers),const DeepCollectionEquality().hash(_this.endpoints));
}

@override
String toString() {
  final _this = this as SiteDefinition;
  return 'SiteDefinition(schemaVersion: ${_this.schemaVersion}, meta: ${_this.meta}, update: ${_this.update}, options: ${_this.options}, imageTransformers: ${_this.imageTransformers}, actions: ${_this.actions}, parsers: ${_this.parsers}, endpoints: ${_this.endpoints})';
}


}

/// @nodoc
abstract mixin class $SiteDefinitionCopyWith<$Res>  {
  factory $SiteDefinitionCopyWith(SiteDefinition value, $Res Function(SiteDefinition) _then) = _$SiteDefinitionCopyWithImpl;
@useResult
$Res call({
 int schemaVersion, SiteMeta meta, SiteUpdate update, SiteOptions options, List<ImageTransformerRule> imageTransformers, List<ActionRule> actions, List<ParserRule> parsers, List<EndpointRule> endpoints
});


$SiteMetaCopyWith<$Res> get meta;$SiteUpdateCopyWith<$Res> get update;$SiteOptionsCopyWith<$Res> get options;

}
/// @nodoc
class _$SiteDefinitionCopyWithImpl<$Res>
    implements $SiteDefinitionCopyWith<$Res> {
  _$SiteDefinitionCopyWithImpl(this._self, this._then);

  final SiteDefinition _self;
  final $Res Function(SiteDefinition) _then;

/// Create a copy of SiteDefinition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schemaVersion = null,Object? meta = null,Object? update = null,Object? options = null,Object? imageTransformers = null,Object? actions = null,Object? parsers = null,Object? endpoints = null,}) {
  return _then(SiteDefinition(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as SiteMeta,update: null == update ? _self.update : update // ignore: cast_nullable_to_non_nullable
as SiteUpdate,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as SiteOptions,imageTransformers: null == imageTransformers ? _self.imageTransformers : imageTransformers // ignore: cast_nullable_to_non_nullable
as List<ImageTransformerRule>,actions: null == actions ? _self.actions : actions // ignore: cast_nullable_to_non_nullable
as List<ActionRule>,parsers: null == parsers ? _self.parsers : parsers // ignore: cast_nullable_to_non_nullable
as List<ParserRule>,endpoints: null == endpoints ? _self.endpoints : endpoints // ignore: cast_nullable_to_non_nullable
as List<EndpointRule>,
  ));
}
/// Create a copy of SiteDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteMetaCopyWith<$Res> get meta {
  
  return $SiteMetaCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of SiteDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteUpdateCopyWith<$Res> get update {
  
  return $SiteUpdateCopyWith<$Res>(_self.update, (value) {
    return _then(_self.copyWith(update: value));
  });
}/// Create a copy of SiteDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteOptionsCopyWith<$Res> get options {
  
  return $SiteOptionsCopyWith<$Res>(_self.options, (value) {
    return _then(_self.copyWith(options: value));
  });
}
}


/// Adds pattern-matching-related methods to [SiteDefinition].
extension SiteDefinitionPatterns on SiteDefinition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiteDefinition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiteDefinition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiteDefinition value)  $default,){
final _that = this;
switch (_that) {
case _SiteDefinition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiteDefinition value)?  $default,){
final _that = this;
switch (_that) {
case _SiteDefinition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int schemaVersion,  SiteMeta meta,  SiteUpdate update,  SiteOptions options,  List<ImageTransformerRule> imageTransformers,  List<ActionRule> actions,  List<ParserRule> parsers,  List<EndpointRule> endpoints)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiteDefinition() when $default != null:
return $default(_that.schemaVersion,_that.meta,_that.update,_that.options,_that.imageTransformers,_that.actions,_that.parsers,_that.endpoints);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int schemaVersion,  SiteMeta meta,  SiteUpdate update,  SiteOptions options,  List<ImageTransformerRule> imageTransformers,  List<ActionRule> actions,  List<ParserRule> parsers,  List<EndpointRule> endpoints)  $default,) {final _that = this;
switch (_that) {
case _SiteDefinition():
return $default(_that.schemaVersion,_that.meta,_that.update,_that.options,_that.imageTransformers,_that.actions,_that.parsers,_that.endpoints);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int schemaVersion,  SiteMeta meta,  SiteUpdate update,  SiteOptions options,  List<ImageTransformerRule> imageTransformers,  List<ActionRule> actions,  List<ParserRule> parsers,  List<EndpointRule> endpoints)?  $default,) {final _that = this;
switch (_that) {
case _SiteDefinition() when $default != null:
return $default(_that.schemaVersion,_that.meta,_that.update,_that.options,_that.imageTransformers,_that.actions,_that.parsers,_that.endpoints);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _SiteDefinition extends SiteDefinition {
  const _SiteDefinition({this.schemaVersion = 0, this.meta = const SiteMeta(), this.update = const SiteUpdate(), this.options = const SiteOptions(),  List<ImageTransformerRule> imageTransformers = const <ImageTransformerRule>[],  List<ActionRule> actions = const <ActionRule>[],  List<ParserRule> parsers = const <ParserRule>[],  List<EndpointRule> endpoints = const <EndpointRule>[]}): _imageTransformers = imageTransformers,_actions = actions,_parsers = parsers,_endpoints = endpoints,super._();
  factory _SiteDefinition.fromJson(Map<String, dynamic> json) => _$SiteDefinitionFromJson(json);

@override@JsonKey() final  int schemaVersion;
@override@JsonKey() final  SiteMeta meta;
@override@JsonKey() final  SiteUpdate update;
@override@JsonKey() final  SiteOptions options;
 final  List<ImageTransformerRule> _imageTransformers;
@override@JsonKey() List<ImageTransformerRule> get imageTransformers {
  if (_imageTransformers is EqualUnmodifiableListView) return _imageTransformers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_imageTransformers);
}

 final  List<ActionRule> _actions;
@override@JsonKey() List<ActionRule> get actions {
  if (_actions is EqualUnmodifiableListView) return _actions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_actions);
}

 final  List<ParserRule> _parsers;
@override@JsonKey() List<ParserRule> get parsers {
  if (_parsers is EqualUnmodifiableListView) return _parsers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_parsers);
}

 final  List<EndpointRule> _endpoints;
@override@JsonKey() List<EndpointRule> get endpoints {
  if (_endpoints is EqualUnmodifiableListView) return _endpoints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_endpoints);
}


/// Create a copy of SiteDefinition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteDefinitionCopyWith<_SiteDefinition> get copyWith => __$SiteDefinitionCopyWithImpl<_SiteDefinition>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SiteDefinitionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiteDefinition&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.update, update) || other.update == update)&&(identical(other.options, options) || other.options == options)&&const DeepCollectionEquality().equals(other.imageTransformers, _imageTransformers)&&const DeepCollectionEquality().equals(other.actions, _actions)&&const DeepCollectionEquality().equals(other.parsers, _parsers)&&const DeepCollectionEquality().equals(other.endpoints, _endpoints));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,schemaVersion,meta,update,options,const DeepCollectionEquality().hash(_imageTransformers),const DeepCollectionEquality().hash(_actions),const DeepCollectionEquality().hash(_parsers),const DeepCollectionEquality().hash(_endpoints));
}

@override
String toString() {
    return 'SiteDefinition(schemaVersion: $schemaVersion, meta: $meta, update: $update, options: $options, imageTransformers: $imageTransformers, actions: $actions, parsers: $parsers, endpoints: $endpoints)';
}


}

/// @nodoc
abstract mixin class _$SiteDefinitionCopyWith<$Res> implements $SiteDefinitionCopyWith<$Res> {
  factory _$SiteDefinitionCopyWith(_SiteDefinition value, $Res Function(_SiteDefinition) _then) = __$SiteDefinitionCopyWithImpl;
@override @useResult
$Res call({
 int schemaVersion, SiteMeta meta, SiteUpdate update, SiteOptions options, List<ImageTransformerRule> imageTransformers, List<ActionRule> actions, List<ParserRule> parsers, List<EndpointRule> endpoints
});


@override $SiteMetaCopyWith<$Res> get meta;@override $SiteUpdateCopyWith<$Res> get update;@override $SiteOptionsCopyWith<$Res> get options;

}
/// @nodoc
class __$SiteDefinitionCopyWithImpl<$Res>
    implements _$SiteDefinitionCopyWith<$Res> {
  __$SiteDefinitionCopyWithImpl(this._self, this._then);

  final _SiteDefinition _self;
  final $Res Function(_SiteDefinition) _then;

/// Create a copy of SiteDefinition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schemaVersion = null,Object? meta = null,Object? update = null,Object? options = null,Object? imageTransformers = null,Object? actions = null,Object? parsers = null,Object? endpoints = null,}) {
  return _then(_SiteDefinition(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as SiteMeta,update: null == update ? _self.update : update // ignore: cast_nullable_to_non_nullable
as SiteUpdate,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as SiteOptions,imageTransformers: null == imageTransformers ? _self._imageTransformers : imageTransformers // ignore: cast_nullable_to_non_nullable
as List<ImageTransformerRule>,actions: null == actions ? _self._actions : actions // ignore: cast_nullable_to_non_nullable
as List<ActionRule>,parsers: null == parsers ? _self._parsers : parsers // ignore: cast_nullable_to_non_nullable
as List<ParserRule>,endpoints: null == endpoints ? _self._endpoints : endpoints // ignore: cast_nullable_to_non_nullable
as List<EndpointRule>,
  ));
}

/// Create a copy of SiteDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteMetaCopyWith<$Res> get meta {
  
  return $SiteMetaCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}/// Create a copy of SiteDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteUpdateCopyWith<$Res> get update {
  
  return $SiteUpdateCopyWith<$Res>(_self.update, (value) {
    return _then(_self.copyWith(update: value));
  });
}/// Create a copy of SiteDefinition
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteOptionsCopyWith<$Res> get options {
  
  return $SiteOptionsCopyWith<$Res>(_self.options, (value) {
    return _then(_self.copyWith(options: value));
  });
}
}


/// @nodoc
mixin _$DomainValueRule {

/// 缺少该字段的旧数据仍按正则匹配主机名。
 DomainMatchMode get mode; String get pattern; String get value;
/// Create a copy of DomainValueRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DomainValueRuleCopyWith<DomainValueRule> get copyWith => _$DomainValueRuleCopyWithImpl<DomainValueRule>(this as DomainValueRule, _$identity);

  /// Serializes this DomainValueRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DomainValueRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DomainValueRule&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.pattern, _this.pattern) || other.pattern == _this.pattern)&&(identical(other.value, _this.value) || other.value == _this.value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DomainValueRule;
  return Object.hash(runtimeType,_this.mode,_this.pattern,_this.value);
}

@override
String toString() {
  final _this = this as DomainValueRule;
  return 'DomainValueRule(mode: ${_this.mode}, pattern: ${_this.pattern}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $DomainValueRuleCopyWith<$Res>  {
  factory $DomainValueRuleCopyWith(DomainValueRule value, $Res Function(DomainValueRule) _then) = _$DomainValueRuleCopyWithImpl;
@useResult
$Res call({
 DomainMatchMode mode, String pattern, String value
});




}
/// @nodoc
class _$DomainValueRuleCopyWithImpl<$Res>
    implements $DomainValueRuleCopyWith<$Res> {
  _$DomainValueRuleCopyWithImpl(this._self, this._then);

  final DomainValueRule _self;
  final $Res Function(DomainValueRule) _then;

/// Create a copy of DomainValueRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? pattern = null,Object? value = null,}) {
  return _then(DomainValueRule(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as DomainMatchMode,pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DomainValueRule].
extension DomainValueRulePatterns on DomainValueRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DomainValueRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DomainValueRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DomainValueRule value)  $default,){
final _that = this;
switch (_that) {
case _DomainValueRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DomainValueRule value)?  $default,){
final _that = this;
switch (_that) {
case _DomainValueRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DomainMatchMode mode,  String pattern,  String value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DomainValueRule() when $default != null:
return $default(_that.mode,_that.pattern,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DomainMatchMode mode,  String pattern,  String value)  $default,) {final _that = this;
switch (_that) {
case _DomainValueRule():
return $default(_that.mode,_that.pattern,_that.value);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DomainMatchMode mode,  String pattern,  String value)?  $default,) {final _that = this;
switch (_that) {
case _DomainValueRule() when $default != null:
return $default(_that.mode,_that.pattern,_that.value);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DomainValueRule extends DomainValueRule {
  const _DomainValueRule({this.mode = DomainMatchMode.regex, this.pattern = '', this.value = ''}): super._();
  factory _DomainValueRule.fromJson(Map<String, dynamic> json) => _$DomainValueRuleFromJson(json);

/// 缺少该字段的旧数据仍按正则匹配主机名。
@override@JsonKey() final  DomainMatchMode mode;
@override@JsonKey() final  String pattern;
@override@JsonKey() final  String value;

/// Create a copy of DomainValueRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DomainValueRuleCopyWith<_DomainValueRule> get copyWith => __$DomainValueRuleCopyWithImpl<_DomainValueRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DomainValueRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DomainValueRule&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.pattern, pattern) || other.pattern == pattern)&&(identical(other.value, value) || other.value == value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mode,pattern,value);
}

@override
String toString() {
    return 'DomainValueRule(mode: $mode, pattern: $pattern, value: $value)';
}


}

/// @nodoc
abstract mixin class _$DomainValueRuleCopyWith<$Res> implements $DomainValueRuleCopyWith<$Res> {
  factory _$DomainValueRuleCopyWith(_DomainValueRule value, $Res Function(_DomainValueRule) _then) = __$DomainValueRuleCopyWithImpl;
@override @useResult
$Res call({
 DomainMatchMode mode, String pattern, String value
});




}
/// @nodoc
class __$DomainValueRuleCopyWithImpl<$Res>
    implements _$DomainValueRuleCopyWith<$Res> {
  __$DomainValueRuleCopyWithImpl(this._self, this._then);

  final _DomainValueRule _self;
  final $Res Function(_DomainValueRule) _then;

/// Create a copy of DomainValueRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? pattern = null,Object? value = null,}) {
  return _then(_DomainValueRule(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as DomainMatchMode,pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$NetworkProcessorOptions {

 bool get enabled; List<ProcessorTarget> get targets; String get script;/// Request processors can explicitly opt into caching stable business results.
 bool get cacheable;
/// Create a copy of NetworkProcessorOptions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NetworkProcessorOptionsCopyWith<NetworkProcessorOptions> get copyWith => _$NetworkProcessorOptionsCopyWithImpl<NetworkProcessorOptions>(this as NetworkProcessorOptions, _$identity);

  /// Serializes this NetworkProcessorOptions to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NetworkProcessorOptions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NetworkProcessorOptions&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&const DeepCollectionEquality().equals(other.targets, _this.targets)&&(identical(other.script, _this.script) || other.script == _this.script)&&(identical(other.cacheable, _this.cacheable) || other.cacheable == _this.cacheable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NetworkProcessorOptions;
  return Object.hash(runtimeType,_this.enabled,const DeepCollectionEquality().hash(_this.targets),_this.script,_this.cacheable);
}

@override
String toString() {
  final _this = this as NetworkProcessorOptions;
  return 'NetworkProcessorOptions(enabled: ${_this.enabled}, targets: ${_this.targets}, script: ${_this.script}, cacheable: ${_this.cacheable})';
}


}

/// @nodoc
abstract mixin class $NetworkProcessorOptionsCopyWith<$Res>  {
  factory $NetworkProcessorOptionsCopyWith(NetworkProcessorOptions value, $Res Function(NetworkProcessorOptions) _then) = _$NetworkProcessorOptionsCopyWithImpl;
@useResult
$Res call({
 bool enabled, List<ProcessorTarget> targets, String script, bool cacheable
});




}
/// @nodoc
class _$NetworkProcessorOptionsCopyWithImpl<$Res>
    implements $NetworkProcessorOptionsCopyWith<$Res> {
  _$NetworkProcessorOptionsCopyWithImpl(this._self, this._then);

  final NetworkProcessorOptions _self;
  final $Res Function(NetworkProcessorOptions) _then;

/// Create a copy of NetworkProcessorOptions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? targets = null,Object? script = null,Object? cacheable = null,}) {
  return _then(NetworkProcessorOptions(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,targets: null == targets ? _self.targets : targets // ignore: cast_nullable_to_non_nullable
as List<ProcessorTarget>,script: null == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as String,cacheable: null == cacheable ? _self.cacheable : cacheable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NetworkProcessorOptions].
extension NetworkProcessorOptionsPatterns on NetworkProcessorOptions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NetworkProcessorOptions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NetworkProcessorOptions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NetworkProcessorOptions value)  $default,){
final _that = this;
switch (_that) {
case _NetworkProcessorOptions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NetworkProcessorOptions value)?  $default,){
final _that = this;
switch (_that) {
case _NetworkProcessorOptions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  List<ProcessorTarget> targets,  String script,  bool cacheable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NetworkProcessorOptions() when $default != null:
return $default(_that.enabled,_that.targets,_that.script,_that.cacheable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  List<ProcessorTarget> targets,  String script,  bool cacheable)  $default,) {final _that = this;
switch (_that) {
case _NetworkProcessorOptions():
return $default(_that.enabled,_that.targets,_that.script,_that.cacheable);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  List<ProcessorTarget> targets,  String script,  bool cacheable)?  $default,) {final _that = this;
switch (_that) {
case _NetworkProcessorOptions() when $default != null:
return $default(_that.enabled,_that.targets,_that.script,_that.cacheable);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _NetworkProcessorOptions extends NetworkProcessorOptions {
  const _NetworkProcessorOptions({this.enabled = false,  List<ProcessorTarget> targets = const [ProcessorTarget.document, ProcessorTarget.fetch], this.script = '', this.cacheable = false}): _targets = targets,super._();
  factory _NetworkProcessorOptions.fromJson(Map<String, dynamic> json) => _$NetworkProcessorOptionsFromJson(json);

@override@JsonKey() final  bool enabled;
 final  List<ProcessorTarget> _targets;
@override@JsonKey() List<ProcessorTarget> get targets {
  if (_targets is EqualUnmodifiableListView) return _targets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_targets);
}

@override@JsonKey() final  String script;
/// Request processors can explicitly opt into caching stable business results.
@override@JsonKey() final  bool cacheable;

/// Create a copy of NetworkProcessorOptions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NetworkProcessorOptionsCopyWith<_NetworkProcessorOptions> get copyWith => __$NetworkProcessorOptionsCopyWithImpl<_NetworkProcessorOptions>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NetworkProcessorOptionsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NetworkProcessorOptions&&(identical(other.enabled, enabled) || other.enabled == enabled)&&const DeepCollectionEquality().equals(other.targets, _targets)&&(identical(other.script, script) || other.script == script)&&(identical(other.cacheable, cacheable) || other.cacheable == cacheable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,const DeepCollectionEquality().hash(_targets),script,cacheable);
}

@override
String toString() {
    return 'NetworkProcessorOptions(enabled: $enabled, targets: $targets, script: $script, cacheable: $cacheable)';
}


}

/// @nodoc
abstract mixin class _$NetworkProcessorOptionsCopyWith<$Res> implements $NetworkProcessorOptionsCopyWith<$Res> {
  factory _$NetworkProcessorOptionsCopyWith(_NetworkProcessorOptions value, $Res Function(_NetworkProcessorOptions) _then) = __$NetworkProcessorOptionsCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, List<ProcessorTarget> targets, String script, bool cacheable
});




}
/// @nodoc
class __$NetworkProcessorOptionsCopyWithImpl<$Res>
    implements _$NetworkProcessorOptionsCopyWith<$Res> {
  __$NetworkProcessorOptionsCopyWithImpl(this._self, this._then);

  final _NetworkProcessorOptions _self;
  final $Res Function(_NetworkProcessorOptions) _then;

/// Create a copy of NetworkProcessorOptions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? targets = null,Object? script = null,Object? cacheable = null,}) {
  return _then(_NetworkProcessorOptions(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,targets: null == targets ? _self._targets : targets // ignore: cast_nullable_to_non_nullable
as List<ProcessorTarget>,script: null == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as String,cacheable: null == cacheable ? _self.cacheable : cacheable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$MirrorGroup {

 String get id; List<String> get origins; String get probePath;
/// Create a copy of MirrorGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MirrorGroupCopyWith<MirrorGroup> get copyWith => _$MirrorGroupCopyWithImpl<MirrorGroup>(this as MirrorGroup, _$identity);

  /// Serializes this MirrorGroup to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MirrorGroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MirrorGroup&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.origins, _this.origins)&&(identical(other.probePath, _this.probePath) || other.probePath == _this.probePath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MirrorGroup;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.origins),_this.probePath);
}

@override
String toString() {
  final _this = this as MirrorGroup;
  return 'MirrorGroup(id: ${_this.id}, origins: ${_this.origins}, probePath: ${_this.probePath})';
}


}

/// @nodoc
abstract mixin class $MirrorGroupCopyWith<$Res>  {
  factory $MirrorGroupCopyWith(MirrorGroup value, $Res Function(MirrorGroup) _then) = _$MirrorGroupCopyWithImpl;
@useResult
$Res call({
 String id, List<String> origins, String probePath
});




}
/// @nodoc
class _$MirrorGroupCopyWithImpl<$Res>
    implements $MirrorGroupCopyWith<$Res> {
  _$MirrorGroupCopyWithImpl(this._self, this._then);

  final MirrorGroup _self;
  final $Res Function(MirrorGroup) _then;

/// Create a copy of MirrorGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? origins = null,Object? probePath = null,}) {
  return _then(MirrorGroup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,origins: null == origins ? _self.origins : origins // ignore: cast_nullable_to_non_nullable
as List<String>,probePath: null == probePath ? _self.probePath : probePath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MirrorGroup].
extension MirrorGroupPatterns on MirrorGroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MirrorGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MirrorGroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MirrorGroup value)  $default,){
final _that = this;
switch (_that) {
case _MirrorGroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MirrorGroup value)?  $default,){
final _that = this;
switch (_that) {
case _MirrorGroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  List<String> origins,  String probePath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MirrorGroup() when $default != null:
return $default(_that.id,_that.origins,_that.probePath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  List<String> origins,  String probePath)  $default,) {final _that = this;
switch (_that) {
case _MirrorGroup():
return $default(_that.id,_that.origins,_that.probePath);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  List<String> origins,  String probePath)?  $default,) {final _that = this;
switch (_that) {
case _MirrorGroup() when $default != null:
return $default(_that.id,_that.origins,_that.probePath);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MirrorGroup implements MirrorGroup {
  const _MirrorGroup({required this.id, required  List<String> origins, this.probePath = '/'}): _origins = origins;
  factory _MirrorGroup.fromJson(Map<String, dynamic> json) => _$MirrorGroupFromJson(json);

@override final  String id;
 final  List<String> _origins;
@override List<String> get origins {
  if (_origins is EqualUnmodifiableListView) return _origins;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_origins);
}

@override@JsonKey() final  String probePath;

/// Create a copy of MirrorGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MirrorGroupCopyWith<_MirrorGroup> get copyWith => __$MirrorGroupCopyWithImpl<_MirrorGroup>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MirrorGroupToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MirrorGroup&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.origins, _origins)&&(identical(other.probePath, probePath) || other.probePath == probePath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_origins),probePath);
}

@override
String toString() {
    return 'MirrorGroup(id: $id, origins: $origins, probePath: $probePath)';
}


}

/// @nodoc
abstract mixin class _$MirrorGroupCopyWith<$Res> implements $MirrorGroupCopyWith<$Res> {
  factory _$MirrorGroupCopyWith(_MirrorGroup value, $Res Function(_MirrorGroup) _then) = __$MirrorGroupCopyWithImpl;
@override @useResult
$Res call({
 String id, List<String> origins, String probePath
});




}
/// @nodoc
class __$MirrorGroupCopyWithImpl<$Res>
    implements _$MirrorGroupCopyWith<$Res> {
  __$MirrorGroupCopyWithImpl(this._self, this._then);

  final _MirrorGroup _self;
  final $Res Function(_MirrorGroup) _then;

/// Create a copy of MirrorGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? origins = null,Object? probePath = null,}) {
  return _then(_MirrorGroup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,origins: null == origins ? _self._origins : origins // ignore: cast_nullable_to_non_nullable
as List<String>,probePath: null == probePath ? _self.probePath : probePath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SiteOptions {

 List<MirrorGroup> get mirrorGroups;/// 站点图标：HTTP(S) 图片链接或 data:image/...;base64,...。
 String get icon; bool get ignoreCertificate;/// 导入规则时把站点安全模式默认关掉。导入后仍可在网站设置里打开。
 bool get disableSafeMode; SiteCacheMode get cacheMode;/// [cacheMode] 为 [SiteCacheMode.days] 时的保留天数。
 int get cacheDays; List<DomainValueRule> get headers; NetworkProcessorOptions get requestProcessor; NetworkProcessorOptions get responseProcessor; List<DomainValueRule> get cookies;/// 安全模式下，除站点地址外还允许页面请求和 `$fetch` 访问的主机。
 List<String> get activeDomains;
/// Create a copy of SiteOptions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteOptionsCopyWith<SiteOptions> get copyWith => _$SiteOptionsCopyWithImpl<SiteOptions>(this as SiteOptions, _$identity);

  /// Serializes this SiteOptions to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SiteOptions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiteOptions&&const DeepCollectionEquality().equals(other.mirrorGroups, _this.mirrorGroups)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.ignoreCertificate, _this.ignoreCertificate) || other.ignoreCertificate == _this.ignoreCertificate)&&(identical(other.disableSafeMode, _this.disableSafeMode) || other.disableSafeMode == _this.disableSafeMode)&&(identical(other.cacheMode, _this.cacheMode) || other.cacheMode == _this.cacheMode)&&(identical(other.cacheDays, _this.cacheDays) || other.cacheDays == _this.cacheDays)&&const DeepCollectionEquality().equals(other.headers, _this.headers)&&(identical(other.requestProcessor, _this.requestProcessor) || other.requestProcessor == _this.requestProcessor)&&(identical(other.responseProcessor, _this.responseProcessor) || other.responseProcessor == _this.responseProcessor)&&const DeepCollectionEquality().equals(other.cookies, _this.cookies)&&const DeepCollectionEquality().equals(other.activeDomains, _this.activeDomains));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SiteOptions;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.mirrorGroups),_this.icon,_this.ignoreCertificate,_this.disableSafeMode,_this.cacheMode,_this.cacheDays,const DeepCollectionEquality().hash(_this.headers),_this.requestProcessor,_this.responseProcessor,const DeepCollectionEquality().hash(_this.cookies),const DeepCollectionEquality().hash(_this.activeDomains));
}

@override
String toString() {
  final _this = this as SiteOptions;
  return 'SiteOptions(mirrorGroups: ${_this.mirrorGroups}, icon: ${_this.icon}, ignoreCertificate: ${_this.ignoreCertificate}, disableSafeMode: ${_this.disableSafeMode}, cacheMode: ${_this.cacheMode}, cacheDays: ${_this.cacheDays}, headers: ${_this.headers}, requestProcessor: ${_this.requestProcessor}, responseProcessor: ${_this.responseProcessor}, cookies: ${_this.cookies}, activeDomains: ${_this.activeDomains})';
}


}

/// @nodoc
abstract mixin class $SiteOptionsCopyWith<$Res>  {
  factory $SiteOptionsCopyWith(SiteOptions value, $Res Function(SiteOptions) _then) = _$SiteOptionsCopyWithImpl;
@useResult
$Res call({
 List<MirrorGroup> mirrorGroups, String icon, bool ignoreCertificate, bool disableSafeMode, SiteCacheMode cacheMode, int cacheDays, List<DomainValueRule> headers, NetworkProcessorOptions requestProcessor, NetworkProcessorOptions responseProcessor, List<DomainValueRule> cookies, List<String> activeDomains
});


$NetworkProcessorOptionsCopyWith<$Res> get requestProcessor;$NetworkProcessorOptionsCopyWith<$Res> get responseProcessor;

}
/// @nodoc
class _$SiteOptionsCopyWithImpl<$Res>
    implements $SiteOptionsCopyWith<$Res> {
  _$SiteOptionsCopyWithImpl(this._self, this._then);

  final SiteOptions _self;
  final $Res Function(SiteOptions) _then;

/// Create a copy of SiteOptions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mirrorGroups = null,Object? icon = null,Object? ignoreCertificate = null,Object? disableSafeMode = null,Object? cacheMode = null,Object? cacheDays = null,Object? headers = null,Object? requestProcessor = null,Object? responseProcessor = null,Object? cookies = null,Object? activeDomains = null,}) {
  return _then(SiteOptions(
mirrorGroups: null == mirrorGroups ? _self.mirrorGroups : mirrorGroups // ignore: cast_nullable_to_non_nullable
as List<MirrorGroup>,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,ignoreCertificate: null == ignoreCertificate ? _self.ignoreCertificate : ignoreCertificate // ignore: cast_nullable_to_non_nullable
as bool,disableSafeMode: null == disableSafeMode ? _self.disableSafeMode : disableSafeMode // ignore: cast_nullable_to_non_nullable
as bool,cacheMode: null == cacheMode ? _self.cacheMode : cacheMode // ignore: cast_nullable_to_non_nullable
as SiteCacheMode,cacheDays: null == cacheDays ? _self.cacheDays : cacheDays // ignore: cast_nullable_to_non_nullable
as int,headers: null == headers ? _self.headers : headers // ignore: cast_nullable_to_non_nullable
as List<DomainValueRule>,requestProcessor: null == requestProcessor ? _self.requestProcessor : requestProcessor // ignore: cast_nullable_to_non_nullable
as NetworkProcessorOptions,responseProcessor: null == responseProcessor ? _self.responseProcessor : responseProcessor // ignore: cast_nullable_to_non_nullable
as NetworkProcessorOptions,cookies: null == cookies ? _self.cookies : cookies // ignore: cast_nullable_to_non_nullable
as List<DomainValueRule>,activeDomains: null == activeDomains ? _self.activeDomains : activeDomains // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of SiteOptions
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NetworkProcessorOptionsCopyWith<$Res> get requestProcessor {
  
  return $NetworkProcessorOptionsCopyWith<$Res>(_self.requestProcessor, (value) {
    return _then(_self.copyWith(requestProcessor: value));
  });
}/// Create a copy of SiteOptions
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NetworkProcessorOptionsCopyWith<$Res> get responseProcessor {
  
  return $NetworkProcessorOptionsCopyWith<$Res>(_self.responseProcessor, (value) {
    return _then(_self.copyWith(responseProcessor: value));
  });
}
}


/// Adds pattern-matching-related methods to [SiteOptions].
extension SiteOptionsPatterns on SiteOptions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiteOptions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiteOptions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiteOptions value)  $default,){
final _that = this;
switch (_that) {
case _SiteOptions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiteOptions value)?  $default,){
final _that = this;
switch (_that) {
case _SiteOptions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<MirrorGroup> mirrorGroups,  String icon,  bool ignoreCertificate,  bool disableSafeMode,  SiteCacheMode cacheMode,  int cacheDays,  List<DomainValueRule> headers,  NetworkProcessorOptions requestProcessor,  NetworkProcessorOptions responseProcessor,  List<DomainValueRule> cookies,  List<String> activeDomains)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiteOptions() when $default != null:
return $default(_that.mirrorGroups,_that.icon,_that.ignoreCertificate,_that.disableSafeMode,_that.cacheMode,_that.cacheDays,_that.headers,_that.requestProcessor,_that.responseProcessor,_that.cookies,_that.activeDomains);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<MirrorGroup> mirrorGroups,  String icon,  bool ignoreCertificate,  bool disableSafeMode,  SiteCacheMode cacheMode,  int cacheDays,  List<DomainValueRule> headers,  NetworkProcessorOptions requestProcessor,  NetworkProcessorOptions responseProcessor,  List<DomainValueRule> cookies,  List<String> activeDomains)  $default,) {final _that = this;
switch (_that) {
case _SiteOptions():
return $default(_that.mirrorGroups,_that.icon,_that.ignoreCertificate,_that.disableSafeMode,_that.cacheMode,_that.cacheDays,_that.headers,_that.requestProcessor,_that.responseProcessor,_that.cookies,_that.activeDomains);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<MirrorGroup> mirrorGroups,  String icon,  bool ignoreCertificate,  bool disableSafeMode,  SiteCacheMode cacheMode,  int cacheDays,  List<DomainValueRule> headers,  NetworkProcessorOptions requestProcessor,  NetworkProcessorOptions responseProcessor,  List<DomainValueRule> cookies,  List<String> activeDomains)?  $default,) {final _that = this;
switch (_that) {
case _SiteOptions() when $default != null:
return $default(_that.mirrorGroups,_that.icon,_that.ignoreCertificate,_that.disableSafeMode,_that.cacheMode,_that.cacheDays,_that.headers,_that.requestProcessor,_that.responseProcessor,_that.cookies,_that.activeDomains);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _SiteOptions implements SiteOptions {
  const _SiteOptions({ List<MirrorGroup> mirrorGroups = const <MirrorGroup>[], this.icon = '', this.ignoreCertificate = false, this.disableSafeMode = false, this.cacheMode = SiteCacheMode.standard, this.cacheDays = 1,  List<DomainValueRule> headers = const <DomainValueRule>[], this.requestProcessor = const NetworkProcessorOptions(), this.responseProcessor = const NetworkProcessorOptions(),  List<DomainValueRule> cookies = const <DomainValueRule>[],  List<String> activeDomains = const <String>[]}): _mirrorGroups = mirrorGroups,_headers = headers,_cookies = cookies,_activeDomains = activeDomains;
  factory _SiteOptions.fromJson(Map<String, dynamic> json) => _$SiteOptionsFromJson(json);

 final  List<MirrorGroup> _mirrorGroups;
@override@JsonKey() List<MirrorGroup> get mirrorGroups {
  if (_mirrorGroups is EqualUnmodifiableListView) return _mirrorGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mirrorGroups);
}

/// 站点图标：HTTP(S) 图片链接或 data:image/...;base64,...。
@override@JsonKey() final  String icon;
@override@JsonKey() final  bool ignoreCertificate;
/// 导入规则时把站点安全模式默认关掉。导入后仍可在网站设置里打开。
@override@JsonKey() final  bool disableSafeMode;
@override@JsonKey() final  SiteCacheMode cacheMode;
/// [cacheMode] 为 [SiteCacheMode.days] 时的保留天数。
@override@JsonKey() final  int cacheDays;
 final  List<DomainValueRule> _headers;
@override@JsonKey() List<DomainValueRule> get headers {
  if (_headers is EqualUnmodifiableListView) return _headers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_headers);
}

@override@JsonKey() final  NetworkProcessorOptions requestProcessor;
@override@JsonKey() final  NetworkProcessorOptions responseProcessor;
 final  List<DomainValueRule> _cookies;
@override@JsonKey() List<DomainValueRule> get cookies {
  if (_cookies is EqualUnmodifiableListView) return _cookies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cookies);
}

/// 安全模式下，除站点地址外还允许页面请求和 `$fetch` 访问的主机。
 final  List<String> _activeDomains;
/// 安全模式下，除站点地址外还允许页面请求和 `$fetch` 访问的主机。
@override@JsonKey() List<String> get activeDomains {
  if (_activeDomains is EqualUnmodifiableListView) return _activeDomains;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activeDomains);
}


/// Create a copy of SiteOptions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteOptionsCopyWith<_SiteOptions> get copyWith => __$SiteOptionsCopyWithImpl<_SiteOptions>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SiteOptionsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiteOptions&&const DeepCollectionEquality().equals(other.mirrorGroups, _mirrorGroups)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.ignoreCertificate, ignoreCertificate) || other.ignoreCertificate == ignoreCertificate)&&(identical(other.disableSafeMode, disableSafeMode) || other.disableSafeMode == disableSafeMode)&&(identical(other.cacheMode, cacheMode) || other.cacheMode == cacheMode)&&(identical(other.cacheDays, cacheDays) || other.cacheDays == cacheDays)&&const DeepCollectionEquality().equals(other.headers, _headers)&&(identical(other.requestProcessor, requestProcessor) || other.requestProcessor == requestProcessor)&&(identical(other.responseProcessor, responseProcessor) || other.responseProcessor == responseProcessor)&&const DeepCollectionEquality().equals(other.cookies, _cookies)&&const DeepCollectionEquality().equals(other.activeDomains, _activeDomains));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_mirrorGroups),icon,ignoreCertificate,disableSafeMode,cacheMode,cacheDays,const DeepCollectionEquality().hash(_headers),requestProcessor,responseProcessor,const DeepCollectionEquality().hash(_cookies),const DeepCollectionEquality().hash(_activeDomains));
}

@override
String toString() {
    return 'SiteOptions(mirrorGroups: $mirrorGroups, icon: $icon, ignoreCertificate: $ignoreCertificate, disableSafeMode: $disableSafeMode, cacheMode: $cacheMode, cacheDays: $cacheDays, headers: $headers, requestProcessor: $requestProcessor, responseProcessor: $responseProcessor, cookies: $cookies, activeDomains: $activeDomains)';
}


}

/// @nodoc
abstract mixin class _$SiteOptionsCopyWith<$Res> implements $SiteOptionsCopyWith<$Res> {
  factory _$SiteOptionsCopyWith(_SiteOptions value, $Res Function(_SiteOptions) _then) = __$SiteOptionsCopyWithImpl;
@override @useResult
$Res call({
 List<MirrorGroup> mirrorGroups, String icon, bool ignoreCertificate, bool disableSafeMode, SiteCacheMode cacheMode, int cacheDays, List<DomainValueRule> headers, NetworkProcessorOptions requestProcessor, NetworkProcessorOptions responseProcessor, List<DomainValueRule> cookies, List<String> activeDomains
});


@override $NetworkProcessorOptionsCopyWith<$Res> get requestProcessor;@override $NetworkProcessorOptionsCopyWith<$Res> get responseProcessor;

}
/// @nodoc
class __$SiteOptionsCopyWithImpl<$Res>
    implements _$SiteOptionsCopyWith<$Res> {
  __$SiteOptionsCopyWithImpl(this._self, this._then);

  final _SiteOptions _self;
  final $Res Function(_SiteOptions) _then;

/// Create a copy of SiteOptions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mirrorGroups = null,Object? icon = null,Object? ignoreCertificate = null,Object? disableSafeMode = null,Object? cacheMode = null,Object? cacheDays = null,Object? headers = null,Object? requestProcessor = null,Object? responseProcessor = null,Object? cookies = null,Object? activeDomains = null,}) {
  return _then(_SiteOptions(
mirrorGroups: null == mirrorGroups ? _self._mirrorGroups : mirrorGroups // ignore: cast_nullable_to_non_nullable
as List<MirrorGroup>,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,ignoreCertificate: null == ignoreCertificate ? _self.ignoreCertificate : ignoreCertificate // ignore: cast_nullable_to_non_nullable
as bool,disableSafeMode: null == disableSafeMode ? _self.disableSafeMode : disableSafeMode // ignore: cast_nullable_to_non_nullable
as bool,cacheMode: null == cacheMode ? _self.cacheMode : cacheMode // ignore: cast_nullable_to_non_nullable
as SiteCacheMode,cacheDays: null == cacheDays ? _self.cacheDays : cacheDays // ignore: cast_nullable_to_non_nullable
as int,headers: null == headers ? _self._headers : headers // ignore: cast_nullable_to_non_nullable
as List<DomainValueRule>,requestProcessor: null == requestProcessor ? _self.requestProcessor : requestProcessor // ignore: cast_nullable_to_non_nullable
as NetworkProcessorOptions,responseProcessor: null == responseProcessor ? _self.responseProcessor : responseProcessor // ignore: cast_nullable_to_non_nullable
as NetworkProcessorOptions,cookies: null == cookies ? _self._cookies : cookies // ignore: cast_nullable_to_non_nullable
as List<DomainValueRule>,activeDomains: null == activeDomains ? _self._activeDomains : activeDomains // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of SiteOptions
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NetworkProcessorOptionsCopyWith<$Res> get requestProcessor {
  
  return $NetworkProcessorOptionsCopyWith<$Res>(_self.requestProcessor, (value) {
    return _then(_self.copyWith(requestProcessor: value));
  });
}/// Create a copy of SiteOptions
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NetworkProcessorOptionsCopyWith<$Res> get responseProcessor {
  
  return $NetworkProcessorOptionsCopyWith<$Res>(_self.responseProcessor, (value) {
    return _then(_self.copyWith(responseProcessor: value));
  });
}
}


/// @nodoc
mixin _$ParserRule {

 String get id; String get name;@ParserEndpointKindJsonConverter() EndpointKind get kind; ParserConfig get config;
/// Create a copy of ParserRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserRuleCopyWith<ParserRule> get copyWith => _$ParserRuleCopyWithImpl<ParserRule>(this as ParserRule, _$identity);

  /// Serializes this ParserRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ParserRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.config, _this.config) || other.config == _this.config));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ParserRule;
  return Object.hash(runtimeType,_this.id,_this.name,_this.kind,_this.config);
}

@override
String toString() {
  final _this = this as ParserRule;
  return 'ParserRule(id: ${_this.id}, name: ${_this.name}, kind: ${_this.kind}, config: ${_this.config})';
}


}

/// @nodoc
abstract mixin class $ParserRuleCopyWith<$Res>  {
  factory $ParserRuleCopyWith(ParserRule value, $Res Function(ParserRule) _then) = _$ParserRuleCopyWithImpl;
@useResult
$Res call({
 String id, String name,@ParserEndpointKindJsonConverter() EndpointKind kind, ParserConfig config
});


$ParserConfigCopyWith<$Res> get config;

}
/// @nodoc
class _$ParserRuleCopyWithImpl<$Res>
    implements $ParserRuleCopyWith<$Res> {
  _$ParserRuleCopyWithImpl(this._self, this._then);

  final ParserRule _self;
  final $Res Function(ParserRule) _then;

/// Create a copy of ParserRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? config = null,}) {
  return _then(ParserRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as EndpointKind,config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as ParserConfig,
  ));
}
/// Create a copy of ParserRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParserConfigCopyWith<$Res> get config {
  
  return $ParserConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}
}


/// Adds pattern-matching-related methods to [ParserRule].
extension ParserRulePatterns on ParserRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParserRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParserRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParserRule value)  $default,){
final _that = this;
switch (_that) {
case _ParserRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParserRule value)?  $default,){
final _that = this;
switch (_that) {
case _ParserRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name, @ParserEndpointKindJsonConverter()  EndpointKind kind,  ParserConfig config)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParserRule() when $default != null:
return $default(_that.id,_that.name,_that.kind,_that.config);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name, @ParserEndpointKindJsonConverter()  EndpointKind kind,  ParserConfig config)  $default,) {final _that = this;
switch (_that) {
case _ParserRule():
return $default(_that.id,_that.name,_that.kind,_that.config);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name, @ParserEndpointKindJsonConverter()  EndpointKind kind,  ParserConfig config)?  $default,) {final _that = this;
switch (_that) {
case _ParserRule() when $default != null:
return $default(_that.id,_that.name,_that.kind,_that.config);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ParserRule implements ParserRule {
  const _ParserRule({required this.id, this.name = '', @ParserEndpointKindJsonConverter() required this.kind, this.config = const ParserConfig()});
  factory _ParserRule.fromJson(Map<String, dynamic> json) => _$ParserRuleFromJson(json);

@override final  String id;
@override@JsonKey() final  String name;
@override@ParserEndpointKindJsonConverter() final  EndpointKind kind;
@override@JsonKey() final  ParserConfig config;

/// Create a copy of ParserRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParserRuleCopyWith<_ParserRule> get copyWith => __$ParserRuleCopyWithImpl<_ParserRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ParserRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParserRule&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.config, config) || other.config == config));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,kind,config);
}

@override
String toString() {
    return 'ParserRule(id: $id, name: $name, kind: $kind, config: $config)';
}


}

/// @nodoc
abstract mixin class _$ParserRuleCopyWith<$Res> implements $ParserRuleCopyWith<$Res> {
  factory _$ParserRuleCopyWith(_ParserRule value, $Res Function(_ParserRule) _then) = __$ParserRuleCopyWithImpl;
@override @useResult
$Res call({
 String id, String name,@ParserEndpointKindJsonConverter() EndpointKind kind, ParserConfig config
});


@override $ParserConfigCopyWith<$Res> get config;

}
/// @nodoc
class __$ParserRuleCopyWithImpl<$Res>
    implements _$ParserRuleCopyWith<$Res> {
  __$ParserRuleCopyWithImpl(this._self, this._then);

  final _ParserRule _self;
  final $Res Function(_ParserRule) _then;

/// Create a copy of ParserRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? config = null,}) {
  return _then(_ParserRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as EndpointKind,config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as ParserConfig,
  ));
}

/// Create a copy of ParserRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParserConfigCopyWith<$Res> get config {
  
  return $ParserConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}
}


/// @nodoc
mixin _$DocumentFragment {

 DocumentFormat get format; String get content;
/// Create a copy of DocumentFragment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentFragmentCopyWith<DocumentFragment> get copyWith => _$DocumentFragmentCopyWithImpl<DocumentFragment>(this as DocumentFragment, _$identity);

  /// Serializes this DocumentFragment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DocumentFragment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentFragment&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.content, _this.content) || other.content == _this.content));
}

@JsonKey(includeFromJson: false, includeToJson: false)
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
@JsonSerializable()

class _DocumentFragment implements DocumentFragment {
  const _DocumentFragment({required this.format, required this.content});
  factory _DocumentFragment.fromJson(Map<String, dynamic> json) => _$DocumentFragmentFromJson(json);

@override final  DocumentFormat format;
@override final  String content;

/// Create a copy of DocumentFragment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentFragmentCopyWith<_DocumentFragment> get copyWith => __$DocumentFragmentCopyWithImpl<_DocumentFragment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DocumentFragmentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentFragment&&(identical(other.format, format) || other.format == format)&&(identical(other.content, content) || other.content == content));
}

@JsonKey(includeFromJson: false, includeToJson: false)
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

SelectorScript _$SelectorScriptFromJson(
  Map<String, dynamic> json
) {
        switch (json['type']) {
                  case 'output':
          return OutputSelectorScript.fromJson(
            json
          );
                case 'replace':
          return ReplaceSelectorScript.fromJson(
            json
          );
                case 'javaScript':
          return JavaScriptSelectorScript.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'type',
  'SelectorScript',
  'Invalid union type "${json['type']}"!'
);
        }
      
}

/// @nodoc
mixin _$SelectorScript {



  /// Serializes this SelectorScript to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SelectorScript);
}

@JsonKey(includeFromJson: false, includeToJson: false)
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OutputSelectorScript value)?  output,TResult Function( ReplaceSelectorScript value)?  replace,TResult Function( JavaScriptSelectorScript value)?  javaScript,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OutputSelectorScript() when output != null:
return output(_that);case ReplaceSelectorScript() when replace != null:
return replace(_that);case JavaScriptSelectorScript() when javaScript != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OutputSelectorScript value)  output,required TResult Function( ReplaceSelectorScript value)  replace,required TResult Function( JavaScriptSelectorScript value)  javaScript,}){
final _that = this;
switch (_that) {
case OutputSelectorScript():
return output(_that);case ReplaceSelectorScript():
return replace(_that);case JavaScriptSelectorScript():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OutputSelectorScript value)?  output,TResult? Function( ReplaceSelectorScript value)?  replace,TResult? Function( JavaScriptSelectorScript value)?  javaScript,}){
final _that = this;
switch (_that) {
case OutputSelectorScript() when output != null:
return output(_that);case ReplaceSelectorScript() when replace != null:
return replace(_that);case JavaScriptSelectorScript() when javaScript != null:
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
case OutputSelectorScript() when output != null:
return output();case ReplaceSelectorScript() when replace != null:
return replace(_that.values);case JavaScriptSelectorScript() when javaScript != null:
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
case OutputSelectorScript():
return output();case ReplaceSelectorScript():
return replace(_that.values);case JavaScriptSelectorScript():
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
case OutputSelectorScript() when output != null:
return output();case ReplaceSelectorScript() when replace != null:
return replace(_that.values);case JavaScriptSelectorScript() when javaScript != null:
return javaScript(_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class OutputSelectorScript implements SelectorScript {
  const OutputSelectorScript({ String? $type}): $type = $type ?? 'output';
  factory OutputSelectorScript.fromJson(Map<String, dynamic> json) => _$OutputSelectorScriptFromJson(json);



@JsonKey(name: 'type')
final String $type;



@override
Map<String, dynamic> toJson() {
  return _$OutputSelectorScriptToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OutputSelectorScript);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SelectorScript.output()';
}


}




/// @nodoc
@JsonSerializable()

class ReplaceSelectorScript implements SelectorScript {
  const ReplaceSelectorScript({ Map<String, String> values = const <String, String>{},  String? $type}): _values = values,$type = $type ?? 'replace';
  factory ReplaceSelectorScript.fromJson(Map<String, dynamic> json) => _$ReplaceSelectorScriptFromJson(json);

 final  Map<String, String> _values;
@JsonKey() Map<String, String> get values {
  if (_values is EqualUnmodifiableMapView) return _values;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_values);
}


@JsonKey(name: 'type')
final String $type;


/// Create a copy of SelectorScript
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReplaceSelectorScriptCopyWith<ReplaceSelectorScript> get copyWith => _$ReplaceSelectorScriptCopyWithImpl<ReplaceSelectorScript>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReplaceSelectorScriptToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReplaceSelectorScript&&const DeepCollectionEquality().equals(other.values, _values));
}

@JsonKey(includeFromJson: false, includeToJson: false)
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
abstract mixin class $ReplaceSelectorScriptCopyWith<$Res> implements $SelectorScriptCopyWith<$Res> {
  factory $ReplaceSelectorScriptCopyWith(ReplaceSelectorScript value, $Res Function(ReplaceSelectorScript) _then) = _$ReplaceSelectorScriptCopyWithImpl;
@useResult
$Res call({
 Map<String, String> values
});




}
/// @nodoc
class _$ReplaceSelectorScriptCopyWithImpl<$Res>
    implements $ReplaceSelectorScriptCopyWith<$Res> {
  _$ReplaceSelectorScriptCopyWithImpl(this._self, this._then);

  final ReplaceSelectorScript _self;
  final $Res Function(ReplaceSelectorScript) _then;

/// Create a copy of SelectorScript
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? values = null,}) {
  return _then(ReplaceSelectorScript(
values: null == values ? _self._values : values // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class JavaScriptSelectorScript implements SelectorScript {
  const JavaScriptSelectorScript({this.source = '',  String? $type}): $type = $type ?? 'javaScript';
  factory JavaScriptSelectorScript.fromJson(Map<String, dynamic> json) => _$JavaScriptSelectorScriptFromJson(json);

@JsonKey() final  String source;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of SelectorScript
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JavaScriptSelectorScriptCopyWith<JavaScriptSelectorScript> get copyWith => _$JavaScriptSelectorScriptCopyWithImpl<JavaScriptSelectorScript>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JavaScriptSelectorScriptToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JavaScriptSelectorScript&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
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
abstract mixin class $JavaScriptSelectorScriptCopyWith<$Res> implements $SelectorScriptCopyWith<$Res> {
  factory $JavaScriptSelectorScriptCopyWith(JavaScriptSelectorScript value, $Res Function(JavaScriptSelectorScript) _then) = _$JavaScriptSelectorScriptCopyWithImpl;
@useResult
$Res call({
 String source
});




}
/// @nodoc
class _$JavaScriptSelectorScriptCopyWithImpl<$Res>
    implements $JavaScriptSelectorScriptCopyWith<$Res> {
  _$JavaScriptSelectorScriptCopyWithImpl(this._self, this._then);

  final JavaScriptSelectorScript _self;
  final $Res Function(JavaScriptSelectorScript) _then;

/// Create a copy of SelectorScript
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? source = null,}) {
  return _then(JavaScriptSelectorScript(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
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

  /// Serializes this SelectorRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SelectorRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SelectorRule&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.selector, _this.selector) || other.selector == _this.selector)&&(identical(other.queryType, _this.queryType) || other.queryType == _this.queryType)&&(identical(other.function, _this.function) || other.function == _this.function)&&(identical(other.parameter, _this.parameter) || other.parameter == _this.parameter)&&(identical(other.regex, _this.regex) || other.regex == _this.regex)&&(identical(other.replace, _this.replace) || other.replace == _this.replace)&&(identical(other.script, _this.script) || other.script == _this.script)&&(identical(other.defaultValue, _this.defaultValue) || other.defaultValue == _this.defaultValue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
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

@JsonSerializable(explicitToJson: true)
class _SelectorRule extends SelectorRule {
  const _SelectorRule({this.source, this.selector = '', this.queryType = SelectorQueryType.css, this.function = SelectorFunctionType.text, this.parameter = '', this.regex = '', this.replace = '', this.script = const SelectorScript.output(), this.defaultValue = ''}): super._();
  factory _SelectorRule.fromJson(Map<String, dynamic> json) => _$SelectorRuleFromJson(json);

@override final  String? source;
@override@JsonKey() final  String selector;
@override@JsonKey() final  SelectorQueryType queryType;
@override@JsonKey() final  SelectorFunctionType function;
@override@JsonKey() final  String parameter;
@override@JsonKey() final  String regex;
@override@JsonKey() final  String replace;
@override@JsonKey() final  SelectorScript script;
@override@JsonKey() final  String defaultValue;

/// Create a copy of SelectorRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SelectorRuleCopyWith<_SelectorRule> get copyWith => __$SelectorRuleCopyWithImpl<_SelectorRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SelectorRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SelectorRule&&(identical(other.source, source) || other.source == source)&&(identical(other.selector, selector) || other.selector == selector)&&(identical(other.queryType, queryType) || other.queryType == queryType)&&(identical(other.function, function) || other.function == function)&&(identical(other.parameter, parameter) || other.parameter == parameter)&&(identical(other.regex, regex) || other.regex == regex)&&(identical(other.replace, replace) || other.replace == replace)&&(identical(other.script, script) || other.script == script)&&(identical(other.defaultValue, defaultValue) || other.defaultValue == defaultValue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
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
mixin _$ExtraSelectorRule {

 String get id; VariableLifetime get lifetime; SelectorRule get selector;
/// Create a copy of ExtraSelectorRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExtraSelectorRuleCopyWith<ExtraSelectorRule> get copyWith => _$ExtraSelectorRuleCopyWithImpl<ExtraSelectorRule>(this as ExtraSelectorRule, _$identity);

  /// Serializes this ExtraSelectorRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExtraSelectorRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExtraSelectorRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.lifetime, _this.lifetime) || other.lifetime == _this.lifetime)&&(identical(other.selector, _this.selector) || other.selector == _this.selector));
}

@JsonKey(includeFromJson: false, includeToJson: false)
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

@JsonSerializable(explicitToJson: true)
class _ExtraSelectorRule implements ExtraSelectorRule {
  const _ExtraSelectorRule({required this.id, this.lifetime = VariableLifetime.context, this.selector = const SelectorRule()});
  factory _ExtraSelectorRule.fromJson(Map<String, dynamic> json) => _$ExtraSelectorRuleFromJson(json);

@override final  String id;
@override@JsonKey() final  VariableLifetime lifetime;
@override@JsonKey() final  SelectorRule selector;

/// Create a copy of ExtraSelectorRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExtraSelectorRuleCopyWith<_ExtraSelectorRule> get copyWith => __$ExtraSelectorRuleCopyWithImpl<_ExtraSelectorRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExtraSelectorRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExtraSelectorRule&&(identical(other.id, id) || other.id == id)&&(identical(other.lifetime, lifetime) || other.lifetime == lifetime)&&(identical(other.selector, selector) || other.selector == selector));
}

@JsonKey(includeFromJson: false, includeToJson: false)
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

 Map<String, String> get imageTransforms; Map<String, SelectorRule> get selectors; List<ExtraSelectorRule> get extras; String get postProcessScript;
/// Create a copy of ParserConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParserConfigCopyWith<ParserConfig> get copyWith => _$ParserConfigCopyWithImpl<ParserConfig>(this as ParserConfig, _$identity);

  /// Serializes this ParserConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ParserConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParserConfig&&const DeepCollectionEquality().equals(other.imageTransforms, _this.imageTransforms)&&const DeepCollectionEquality().equals(other.selectors, _this.selectors)&&const DeepCollectionEquality().equals(other.extras, _this.extras)&&(identical(other.postProcessScript, _this.postProcessScript) || other.postProcessScript == _this.postProcessScript));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ParserConfig;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.imageTransforms),const DeepCollectionEquality().hash(_this.selectors),const DeepCollectionEquality().hash(_this.extras),_this.postProcessScript);
}

@override
String toString() {
  final _this = this as ParserConfig;
  return 'ParserConfig(imageTransforms: ${_this.imageTransforms}, selectors: ${_this.selectors}, extras: ${_this.extras}, postProcessScript: ${_this.postProcessScript})';
}


}

/// @nodoc
abstract mixin class $ParserConfigCopyWith<$Res>  {
  factory $ParserConfigCopyWith(ParserConfig value, $Res Function(ParserConfig) _then) = _$ParserConfigCopyWithImpl;
@useResult
$Res call({
 Map<String, String> imageTransforms, Map<String, SelectorRule> selectors, List<ExtraSelectorRule> extras, String postProcessScript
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
@pragma('vm:prefer-inline') @override $Res call({Object? imageTransforms = null,Object? selectors = null,Object? extras = null,Object? postProcessScript = null,}) {
  return _then(ParserConfig(
imageTransforms: null == imageTransforms ? _self.imageTransforms : imageTransforms // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, String> imageTransforms,  Map<String, SelectorRule> selectors,  List<ExtraSelectorRule> extras,  String postProcessScript)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParserConfig() when $default != null:
return $default(_that.imageTransforms,_that.selectors,_that.extras,_that.postProcessScript);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, String> imageTransforms,  Map<String, SelectorRule> selectors,  List<ExtraSelectorRule> extras,  String postProcessScript)  $default,) {final _that = this;
switch (_that) {
case _ParserConfig():
return $default(_that.imageTransforms,_that.selectors,_that.extras,_that.postProcessScript);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, String> imageTransforms,  Map<String, SelectorRule> selectors,  List<ExtraSelectorRule> extras,  String postProcessScript)?  $default,) {final _that = this;
switch (_that) {
case _ParserConfig() when $default != null:
return $default(_that.imageTransforms,_that.selectors,_that.extras,_that.postProcessScript);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ParserConfig extends ParserConfig {
  const _ParserConfig({ Map<String, String> imageTransforms = const <String, String>{},  Map<String, SelectorRule> selectors = const <String, SelectorRule>{},  List<ExtraSelectorRule> extras = const <ExtraSelectorRule>[], this.postProcessScript = ''}): _imageTransforms = imageTransforms,_selectors = selectors,_extras = extras,super._();
  factory _ParserConfig.fromJson(Map<String, dynamic> json) => _$ParserConfigFromJson(json);

 final  Map<String, String> _imageTransforms;
@override@JsonKey() Map<String, String> get imageTransforms {
  if (_imageTransforms is EqualUnmodifiableMapView) return _imageTransforms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_imageTransforms);
}

 final  Map<String, SelectorRule> _selectors;
@override@JsonKey() Map<String, SelectorRule> get selectors {
  if (_selectors is EqualUnmodifiableMapView) return _selectors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_selectors);
}

 final  List<ExtraSelectorRule> _extras;
@override@JsonKey() List<ExtraSelectorRule> get extras {
  if (_extras is EqualUnmodifiableListView) return _extras;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_extras);
}

@override@JsonKey() final  String postProcessScript;

/// Create a copy of ParserConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParserConfigCopyWith<_ParserConfig> get copyWith => __$ParserConfigCopyWithImpl<_ParserConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ParserConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParserConfig&&const DeepCollectionEquality().equals(other.imageTransforms, _imageTransforms)&&const DeepCollectionEquality().equals(other.selectors, _selectors)&&const DeepCollectionEquality().equals(other.extras, _extras)&&(identical(other.postProcessScript, postProcessScript) || other.postProcessScript == postProcessScript));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_imageTransforms),const DeepCollectionEquality().hash(_selectors),const DeepCollectionEquality().hash(_extras),postProcessScript);
}

@override
String toString() {
    return 'ParserConfig(imageTransforms: $imageTransforms, selectors: $selectors, extras: $extras, postProcessScript: $postProcessScript)';
}


}

/// @nodoc
abstract mixin class _$ParserConfigCopyWith<$Res> implements $ParserConfigCopyWith<$Res> {
  factory _$ParserConfigCopyWith(_ParserConfig value, $Res Function(_ParserConfig) _then) = __$ParserConfigCopyWithImpl;
@override @useResult
$Res call({
 Map<String, String> imageTransforms, Map<String, SelectorRule> selectors, List<ExtraSelectorRule> extras, String postProcessScript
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
@override @pragma('vm:prefer-inline') $Res call({Object? imageTransforms = null,Object? selectors = null,Object? extras = null,Object? postProcessScript = null,}) {
  return _then(_ParserConfig(
imageTransforms: null == imageTransforms ? _self._imageTransforms : imageTransforms // ignore: cast_nullable_to_non_nullable
as Map<String, String>,selectors: null == selectors ? _self._selectors : selectors // ignore: cast_nullable_to_non_nullable
as Map<String, SelectorRule>,extras: null == extras ? _self._extras : extras // ignore: cast_nullable_to_non_nullable
as List<ExtraSelectorRule>,postProcessScript: null == postProcessScript ? _self.postProcessScript : postProcessScript // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PageRequestRule {

 DocumentFormat get format; RequestRule get request; EndpointCachePolicy get cachePolicy;
/// Create a copy of PageRequestRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PageRequestRuleCopyWith<PageRequestRule> get copyWith => _$PageRequestRuleCopyWithImpl<PageRequestRule>(this as PageRequestRule, _$identity);

  /// Serializes this PageRequestRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PageRequestRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PageRequestRule&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.request, _this.request) || other.request == _this.request)&&(identical(other.cachePolicy, _this.cachePolicy) || other.cachePolicy == _this.cachePolicy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PageRequestRule;
  return Object.hash(runtimeType,_this.format,_this.request,_this.cachePolicy);
}

@override
String toString() {
  final _this = this as PageRequestRule;
  return 'PageRequestRule(format: ${_this.format}, request: ${_this.request}, cachePolicy: ${_this.cachePolicy})';
}


}

/// @nodoc
abstract mixin class $PageRequestRuleCopyWith<$Res>  {
  factory $PageRequestRuleCopyWith(PageRequestRule value, $Res Function(PageRequestRule) _then) = _$PageRequestRuleCopyWithImpl;
@useResult
$Res call({
 DocumentFormat format, RequestRule request, EndpointCachePolicy cachePolicy
});


$RequestRuleCopyWith<$Res> get request;

}
/// @nodoc
class _$PageRequestRuleCopyWithImpl<$Res>
    implements $PageRequestRuleCopyWith<$Res> {
  _$PageRequestRuleCopyWithImpl(this._self, this._then);

  final PageRequestRule _self;
  final $Res Function(PageRequestRule) _then;

/// Create a copy of PageRequestRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? format = null,Object? request = null,Object? cachePolicy = null,}) {
  return _then(PageRequestRule(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DocumentFormat,request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as RequestRule,cachePolicy: null == cachePolicy ? _self.cachePolicy : cachePolicy // ignore: cast_nullable_to_non_nullable
as EndpointCachePolicy,
  ));
}
/// Create a copy of PageRequestRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestRuleCopyWith<$Res> get request {
  
  return $RequestRuleCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}


/// Adds pattern-matching-related methods to [PageRequestRule].
extension PageRequestRulePatterns on PageRequestRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PageRequestRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PageRequestRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PageRequestRule value)  $default,){
final _that = this;
switch (_that) {
case _PageRequestRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PageRequestRule value)?  $default,){
final _that = this;
switch (_that) {
case _PageRequestRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentFormat format,  RequestRule request,  EndpointCachePolicy cachePolicy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PageRequestRule() when $default != null:
return $default(_that.format,_that.request,_that.cachePolicy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentFormat format,  RequestRule request,  EndpointCachePolicy cachePolicy)  $default,) {final _that = this;
switch (_that) {
case _PageRequestRule():
return $default(_that.format,_that.request,_that.cachePolicy);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentFormat format,  RequestRule request,  EndpointCachePolicy cachePolicy)?  $default,) {final _that = this;
switch (_that) {
case _PageRequestRule() when $default != null:
return $default(_that.format,_that.request,_that.cachePolicy);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _PageRequestRule implements PageRequestRule {
  const _PageRequestRule({this.format = DocumentFormat.html, required this.request, this.cachePolicy = EndpointCachePolicy.networkFirst});
  factory _PageRequestRule.fromJson(Map<String, dynamic> json) => _$PageRequestRuleFromJson(json);

@override@JsonKey() final  DocumentFormat format;
@override final  RequestRule request;
@override@JsonKey() final  EndpointCachePolicy cachePolicy;

/// Create a copy of PageRequestRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PageRequestRuleCopyWith<_PageRequestRule> get copyWith => __$PageRequestRuleCopyWithImpl<_PageRequestRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PageRequestRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PageRequestRule&&(identical(other.format, format) || other.format == format)&&(identical(other.request, request) || other.request == request)&&(identical(other.cachePolicy, cachePolicy) || other.cachePolicy == cachePolicy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,format,request,cachePolicy);
}

@override
String toString() {
    return 'PageRequestRule(format: $format, request: $request, cachePolicy: $cachePolicy)';
}


}

/// @nodoc
abstract mixin class _$PageRequestRuleCopyWith<$Res> implements $PageRequestRuleCopyWith<$Res> {
  factory _$PageRequestRuleCopyWith(_PageRequestRule value, $Res Function(_PageRequestRule) _then) = __$PageRequestRuleCopyWithImpl;
@override @useResult
$Res call({
 DocumentFormat format, RequestRule request, EndpointCachePolicy cachePolicy
});


@override $RequestRuleCopyWith<$Res> get request;

}
/// @nodoc
class __$PageRequestRuleCopyWithImpl<$Res>
    implements _$PageRequestRuleCopyWith<$Res> {
  __$PageRequestRuleCopyWithImpl(this._self, this._then);

  final _PageRequestRule _self;
  final $Res Function(_PageRequestRule) _then;

/// Create a copy of PageRequestRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? format = null,Object? request = null,Object? cachePolicy = null,}) {
  return _then(_PageRequestRule(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DocumentFormat,request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as RequestRule,cachePolicy: null == cachePolicy ? _self.cachePolicy : cachePolicy // ignore: cast_nullable_to_non_nullable
as EndpointCachePolicy,
  ));
}

/// Create a copy of PageRequestRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestRuleCopyWith<$Res> get request {
  
  return $RequestRuleCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}


/// @nodoc
mixin _$AdditionalRequestRule {

 RequestRule get request; EndpointCachePolicy get cachePolicy; DocumentFormat get format; bool get isRequired; RequestTiming get timing;
/// Create a copy of AdditionalRequestRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdditionalRequestRuleCopyWith<AdditionalRequestRule> get copyWith => _$AdditionalRequestRuleCopyWithImpl<AdditionalRequestRule>(this as AdditionalRequestRule, _$identity);

  /// Serializes this AdditionalRequestRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdditionalRequestRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdditionalRequestRule&&(identical(other.request, _this.request) || other.request == _this.request)&&(identical(other.cachePolicy, _this.cachePolicy) || other.cachePolicy == _this.cachePolicy)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.isRequired, _this.isRequired) || other.isRequired == _this.isRequired)&&(identical(other.timing, _this.timing) || other.timing == _this.timing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdditionalRequestRule;
  return Object.hash(runtimeType,_this.request,_this.cachePolicy,_this.format,_this.isRequired,_this.timing);
}

@override
String toString() {
  final _this = this as AdditionalRequestRule;
  return 'AdditionalRequestRule(request: ${_this.request}, cachePolicy: ${_this.cachePolicy}, format: ${_this.format}, isRequired: ${_this.isRequired}, timing: ${_this.timing})';
}


}

/// @nodoc
abstract mixin class $AdditionalRequestRuleCopyWith<$Res>  {
  factory $AdditionalRequestRuleCopyWith(AdditionalRequestRule value, $Res Function(AdditionalRequestRule) _then) = _$AdditionalRequestRuleCopyWithImpl;
@useResult
$Res call({
 RequestRule request, EndpointCachePolicy cachePolicy, DocumentFormat format, bool isRequired, RequestTiming timing
});


$RequestRuleCopyWith<$Res> get request;

}
/// @nodoc
class _$AdditionalRequestRuleCopyWithImpl<$Res>
    implements $AdditionalRequestRuleCopyWith<$Res> {
  _$AdditionalRequestRuleCopyWithImpl(this._self, this._then);

  final AdditionalRequestRule _self;
  final $Res Function(AdditionalRequestRule) _then;

/// Create a copy of AdditionalRequestRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? request = null,Object? cachePolicy = null,Object? format = null,Object? isRequired = null,Object? timing = null,}) {
  return _then(AdditionalRequestRule(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as RequestRule,cachePolicy: null == cachePolicy ? _self.cachePolicy : cachePolicy // ignore: cast_nullable_to_non_nullable
as EndpointCachePolicy,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DocumentFormat,isRequired: null == isRequired ? _self.isRequired : isRequired // ignore: cast_nullable_to_non_nullable
as bool,timing: null == timing ? _self.timing : timing // ignore: cast_nullable_to_non_nullable
as RequestTiming,
  ));
}
/// Create a copy of AdditionalRequestRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestRuleCopyWith<$Res> get request {
  
  return $RequestRuleCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdditionalRequestRule].
extension AdditionalRequestRulePatterns on AdditionalRequestRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdditionalRequestRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdditionalRequestRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdditionalRequestRule value)  $default,){
final _that = this;
switch (_that) {
case _AdditionalRequestRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdditionalRequestRule value)?  $default,){
final _that = this;
switch (_that) {
case _AdditionalRequestRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestRule request,  EndpointCachePolicy cachePolicy,  DocumentFormat format,  bool isRequired,  RequestTiming timing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdditionalRequestRule() when $default != null:
return $default(_that.request,_that.cachePolicy,_that.format,_that.isRequired,_that.timing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestRule request,  EndpointCachePolicy cachePolicy,  DocumentFormat format,  bool isRequired,  RequestTiming timing)  $default,) {final _that = this;
switch (_that) {
case _AdditionalRequestRule():
return $default(_that.request,_that.cachePolicy,_that.format,_that.isRequired,_that.timing);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestRule request,  EndpointCachePolicy cachePolicy,  DocumentFormat format,  bool isRequired,  RequestTiming timing)?  $default,) {final _that = this;
switch (_that) {
case _AdditionalRequestRule() when $default != null:
return $default(_that.request,_that.cachePolicy,_that.format,_that.isRequired,_that.timing);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _AdditionalRequestRule implements AdditionalRequestRule {
  const _AdditionalRequestRule({required this.request, this.cachePolicy = EndpointCachePolicy.networkFirst, required this.format, this.isRequired = false, this.timing = RequestTiming.everyPage});
  factory _AdditionalRequestRule.fromJson(Map<String, dynamic> json) => _$AdditionalRequestRuleFromJson(json);

@override final  RequestRule request;
@override@JsonKey() final  EndpointCachePolicy cachePolicy;
@override final  DocumentFormat format;
@override@JsonKey() final  bool isRequired;
@override@JsonKey() final  RequestTiming timing;

/// Create a copy of AdditionalRequestRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdditionalRequestRuleCopyWith<_AdditionalRequestRule> get copyWith => __$AdditionalRequestRuleCopyWithImpl<_AdditionalRequestRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdditionalRequestRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdditionalRequestRule&&(identical(other.request, request) || other.request == request)&&(identical(other.cachePolicy, cachePolicy) || other.cachePolicy == cachePolicy)&&(identical(other.format, format) || other.format == format)&&(identical(other.isRequired, isRequired) || other.isRequired == isRequired)&&(identical(other.timing, timing) || other.timing == timing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,request,cachePolicy,format,isRequired,timing);
}

@override
String toString() {
    return 'AdditionalRequestRule(request: $request, cachePolicy: $cachePolicy, format: $format, isRequired: $isRequired, timing: $timing)';
}


}

/// @nodoc
abstract mixin class _$AdditionalRequestRuleCopyWith<$Res> implements $AdditionalRequestRuleCopyWith<$Res> {
  factory _$AdditionalRequestRuleCopyWith(_AdditionalRequestRule value, $Res Function(_AdditionalRequestRule) _then) = __$AdditionalRequestRuleCopyWithImpl;
@override @useResult
$Res call({
 RequestRule request, EndpointCachePolicy cachePolicy, DocumentFormat format, bool isRequired, RequestTiming timing
});


@override $RequestRuleCopyWith<$Res> get request;

}
/// @nodoc
class __$AdditionalRequestRuleCopyWithImpl<$Res>
    implements _$AdditionalRequestRuleCopyWith<$Res> {
  __$AdditionalRequestRuleCopyWithImpl(this._self, this._then);

  final _AdditionalRequestRule _self;
  final $Res Function(_AdditionalRequestRule) _then;

/// Create a copy of AdditionalRequestRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? request = null,Object? cachePolicy = null,Object? format = null,Object? isRequired = null,Object? timing = null,}) {
  return _then(_AdditionalRequestRule(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as RequestRule,cachePolicy: null == cachePolicy ? _self.cachePolicy : cachePolicy // ignore: cast_nullable_to_non_nullable
as EndpointCachePolicy,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DocumentFormat,isRequired: null == isRequired ? _self.isRequired : isRequired // ignore: cast_nullable_to_non_nullable
as bool,timing: null == timing ? _self.timing : timing // ignore: cast_nullable_to_non_nullable
as RequestTiming,
  ));
}

/// Create a copy of AdditionalRequestRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestRuleCopyWith<$Res> get request {
  
  return $RequestRuleCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}

EndpointSource _$EndpointSourceFromJson(
  Map<String, dynamic> json
) {
        switch (json['type']) {
                  case 'fetch':
          return FetchEndpointSource.fromJson(
            json
          );
                case 'script':
          return ScriptEndpointSource.fromJson(
            json
          );
                case 'parent':
          return ParentEndpointSource.fromJson(
            json
          );
                case 'directImage':
          return DirectImageEndpointSource.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'type',
  'EndpointSource',
  'Invalid union type "${json['type']}"!'
);
        }
      
}

/// @nodoc
mixin _$EndpointSource {



  /// Serializes this EndpointSource to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EndpointSource);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EndpointSource()';
}


}

/// @nodoc
class $EndpointSourceCopyWith<$Res>  {
$EndpointSourceCopyWith(EndpointSource _, $Res Function(EndpointSource) __);
}


/// Adds pattern-matching-related methods to [EndpointSource].
extension EndpointSourcePatterns on EndpointSource {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( FetchEndpointSource value)?  fetch,TResult Function( ScriptEndpointSource value)?  script,TResult Function( ParentEndpointSource value)?  parent,TResult Function( DirectImageEndpointSource value)?  directImage,required TResult orElse(),}){
final _that = this;
switch (_that) {
case FetchEndpointSource() when fetch != null:
return fetch(_that);case ScriptEndpointSource() when script != null:
return script(_that);case ParentEndpointSource() when parent != null:
return parent(_that);case DirectImageEndpointSource() when directImage != null:
return directImage(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( FetchEndpointSource value)  fetch,required TResult Function( ScriptEndpointSource value)  script,required TResult Function( ParentEndpointSource value)  parent,required TResult Function( DirectImageEndpointSource value)  directImage,}){
final _that = this;
switch (_that) {
case FetchEndpointSource():
return fetch(_that);case ScriptEndpointSource():
return script(_that);case ParentEndpointSource():
return parent(_that);case DirectImageEndpointSource():
return directImage(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( FetchEndpointSource value)?  fetch,TResult? Function( ScriptEndpointSource value)?  script,TResult? Function( ParentEndpointSource value)?  parent,TResult? Function( DirectImageEndpointSource value)?  directImage,}){
final _that = this;
switch (_that) {
case FetchEndpointSource() when fetch != null:
return fetch(_that);case ScriptEndpointSource() when script != null:
return script(_that);case ParentEndpointSource() when parent != null:
return parent(_that);case DirectImageEndpointSource() when directImage != null:
return directImage(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( PageRequestRule main,  String parserId,  Map<String, AdditionalRequestRule> additional)?  fetch,TResult Function( String source)?  script,TResult Function( String parserId)?  parent,TResult Function()?  directImage,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FetchEndpointSource() when fetch != null:
return fetch(_that.main,_that.parserId,_that.additional);case ScriptEndpointSource() when script != null:
return script(_that.source);case ParentEndpointSource() when parent != null:
return parent(_that.parserId);case DirectImageEndpointSource() when directImage != null:
return directImage();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( PageRequestRule main,  String parserId,  Map<String, AdditionalRequestRule> additional)  fetch,required TResult Function( String source)  script,required TResult Function( String parserId)  parent,required TResult Function()  directImage,}) {final _that = this;
switch (_that) {
case FetchEndpointSource():
return fetch(_that.main,_that.parserId,_that.additional);case ScriptEndpointSource():
return script(_that.source);case ParentEndpointSource():
return parent(_that.parserId);case DirectImageEndpointSource():
return directImage();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( PageRequestRule main,  String parserId,  Map<String, AdditionalRequestRule> additional)?  fetch,TResult? Function( String source)?  script,TResult? Function( String parserId)?  parent,TResult? Function()?  directImage,}) {final _that = this;
switch (_that) {
case FetchEndpointSource() when fetch != null:
return fetch(_that.main,_that.parserId,_that.additional);case ScriptEndpointSource() when script != null:
return script(_that.source);case ParentEndpointSource() when parent != null:
return parent(_that.parserId);case DirectImageEndpointSource() when directImage != null:
return directImage();case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class FetchEndpointSource extends EndpointSource {
  const FetchEndpointSource({required this.main, required this.parserId,  Map<String, AdditionalRequestRule> additional = const <String, AdditionalRequestRule>{},  String? $type}): _additional = additional,$type = $type ?? 'fetch',super._();
  factory FetchEndpointSource.fromJson(Map<String, dynamic> json) => _$FetchEndpointSourceFromJson(json);

 final  PageRequestRule main;
 final  String parserId;
 final  Map<String, AdditionalRequestRule> _additional;
@JsonKey() Map<String, AdditionalRequestRule> get additional {
  if (_additional is EqualUnmodifiableMapView) return _additional;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_additional);
}


@JsonKey(name: 'type')
final String $type;


/// Create a copy of EndpointSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FetchEndpointSourceCopyWith<FetchEndpointSource> get copyWith => _$FetchEndpointSourceCopyWithImpl<FetchEndpointSource>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FetchEndpointSourceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FetchEndpointSource&&(identical(other.main, main) || other.main == main)&&(identical(other.parserId, parserId) || other.parserId == parserId)&&const DeepCollectionEquality().equals(other.additional, _additional));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,main,parserId,const DeepCollectionEquality().hash(_additional));
}

@override
String toString() {
    return 'EndpointSource.fetch(main: $main, parserId: $parserId, additional: $additional)';
}


}

/// @nodoc
abstract mixin class $FetchEndpointSourceCopyWith<$Res> implements $EndpointSourceCopyWith<$Res> {
  factory $FetchEndpointSourceCopyWith(FetchEndpointSource value, $Res Function(FetchEndpointSource) _then) = _$FetchEndpointSourceCopyWithImpl;
@useResult
$Res call({
 PageRequestRule main, String parserId, Map<String, AdditionalRequestRule> additional
});


$PageRequestRuleCopyWith<$Res> get main;

}
/// @nodoc
class _$FetchEndpointSourceCopyWithImpl<$Res>
    implements $FetchEndpointSourceCopyWith<$Res> {
  _$FetchEndpointSourceCopyWithImpl(this._self, this._then);

  final FetchEndpointSource _self;
  final $Res Function(FetchEndpointSource) _then;

/// Create a copy of EndpointSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? main = null,Object? parserId = null,Object? additional = null,}) {
  return _then(FetchEndpointSource(
main: null == main ? _self.main : main // ignore: cast_nullable_to_non_nullable
as PageRequestRule,parserId: null == parserId ? _self.parserId : parserId // ignore: cast_nullable_to_non_nullable
as String,additional: null == additional ? _self._additional : additional // ignore: cast_nullable_to_non_nullable
as Map<String, AdditionalRequestRule>,
  ));
}

/// Create a copy of EndpointSource
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PageRequestRuleCopyWith<$Res> get main {
  
  return $PageRequestRuleCopyWith<$Res>(_self.main, (value) {
    return _then(_self.copyWith(main: value));
  });
}
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class ScriptEndpointSource extends EndpointSource {
  const ScriptEndpointSource({required this.source,  String? $type}): $type = $type ?? 'script',super._();
  factory ScriptEndpointSource.fromJson(Map<String, dynamic> json) => _$ScriptEndpointSourceFromJson(json);

 final  String source;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of EndpointSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScriptEndpointSourceCopyWith<ScriptEndpointSource> get copyWith => _$ScriptEndpointSourceCopyWithImpl<ScriptEndpointSource>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScriptEndpointSourceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScriptEndpointSource&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,source);
}

@override
String toString() {
    return 'EndpointSource.script(source: $source)';
}


}

/// @nodoc
abstract mixin class $ScriptEndpointSourceCopyWith<$Res> implements $EndpointSourceCopyWith<$Res> {
  factory $ScriptEndpointSourceCopyWith(ScriptEndpointSource value, $Res Function(ScriptEndpointSource) _then) = _$ScriptEndpointSourceCopyWithImpl;
@useResult
$Res call({
 String source
});




}
/// @nodoc
class _$ScriptEndpointSourceCopyWithImpl<$Res>
    implements $ScriptEndpointSourceCopyWith<$Res> {
  _$ScriptEndpointSourceCopyWithImpl(this._self, this._then);

  final ScriptEndpointSource _self;
  final $Res Function(ScriptEndpointSource) _then;

/// Create a copy of EndpointSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? source = null,}) {
  return _then(ScriptEndpointSource(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ParentEndpointSource extends EndpointSource {
  const ParentEndpointSource({required this.parserId,  String? $type}): $type = $type ?? 'parent',super._();
  factory ParentEndpointSource.fromJson(Map<String, dynamic> json) => _$ParentEndpointSourceFromJson(json);

 final  String parserId;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of EndpointSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParentEndpointSourceCopyWith<ParentEndpointSource> get copyWith => _$ParentEndpointSourceCopyWithImpl<ParentEndpointSource>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ParentEndpointSourceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ParentEndpointSource&&(identical(other.parserId, parserId) || other.parserId == parserId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,parserId);
}

@override
String toString() {
    return 'EndpointSource.parent(parserId: $parserId)';
}


}

/// @nodoc
abstract mixin class $ParentEndpointSourceCopyWith<$Res> implements $EndpointSourceCopyWith<$Res> {
  factory $ParentEndpointSourceCopyWith(ParentEndpointSource value, $Res Function(ParentEndpointSource) _then) = _$ParentEndpointSourceCopyWithImpl;
@useResult
$Res call({
 String parserId
});




}
/// @nodoc
class _$ParentEndpointSourceCopyWithImpl<$Res>
    implements $ParentEndpointSourceCopyWith<$Res> {
  _$ParentEndpointSourceCopyWithImpl(this._self, this._then);

  final ParentEndpointSource _self;
  final $Res Function(ParentEndpointSource) _then;

/// Create a copy of EndpointSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? parserId = null,}) {
  return _then(ParentEndpointSource(
parserId: null == parserId ? _self.parserId : parserId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class DirectImageEndpointSource extends EndpointSource {
  const DirectImageEndpointSource({ String? $type}): $type = $type ?? 'directImage',super._();
  factory DirectImageEndpointSource.fromJson(Map<String, dynamic> json) => _$DirectImageEndpointSourceFromJson(json);



@JsonKey(name: 'type')
final String $type;



@override
Map<String, dynamic> toJson() {
  return _$DirectImageEndpointSourceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DirectImageEndpointSource);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EndpointSource.directImage()';
}


}





/// @nodoc
mixin _$ActionRule {

 String get id; String get title; String get script; String get icon; String get selectedTitle; String get selectedIcon;
/// Create a copy of ActionRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActionRuleCopyWith<ActionRule> get copyWith => _$ActionRuleCopyWithImpl<ActionRule>(this as ActionRule, _$identity);

  /// Serializes this ActionRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ActionRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActionRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.script, _this.script) || other.script == _this.script)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.selectedTitle, _this.selectedTitle) || other.selectedTitle == _this.selectedTitle)&&(identical(other.selectedIcon, _this.selectedIcon) || other.selectedIcon == _this.selectedIcon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ActionRule;
  return Object.hash(runtimeType,_this.id,_this.title,_this.script,_this.icon,_this.selectedTitle,_this.selectedIcon);
}

@override
String toString() {
  final _this = this as ActionRule;
  return 'ActionRule(id: ${_this.id}, title: ${_this.title}, script: ${_this.script}, icon: ${_this.icon}, selectedTitle: ${_this.selectedTitle}, selectedIcon: ${_this.selectedIcon})';
}


}

/// @nodoc
abstract mixin class $ActionRuleCopyWith<$Res>  {
  factory $ActionRuleCopyWith(ActionRule value, $Res Function(ActionRule) _then) = _$ActionRuleCopyWithImpl;
@useResult
$Res call({
 String id, String title, String script, String icon, String selectedTitle, String selectedIcon
});




}
/// @nodoc
class _$ActionRuleCopyWithImpl<$Res>
    implements $ActionRuleCopyWith<$Res> {
  _$ActionRuleCopyWithImpl(this._self, this._then);

  final ActionRule _self;
  final $Res Function(ActionRule) _then;

/// Create a copy of ActionRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? script = null,Object? icon = null,Object? selectedTitle = null,Object? selectedIcon = null,}) {
  return _then(ActionRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,script: null == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,selectedTitle: null == selectedTitle ? _self.selectedTitle : selectedTitle // ignore: cast_nullable_to_non_nullable
as String,selectedIcon: null == selectedIcon ? _self.selectedIcon : selectedIcon // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ActionRule].
extension ActionRulePatterns on ActionRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActionRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActionRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActionRule value)  $default,){
final _that = this;
switch (_that) {
case _ActionRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActionRule value)?  $default,){
final _that = this;
switch (_that) {
case _ActionRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String script,  String icon,  String selectedTitle,  String selectedIcon)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActionRule() when $default != null:
return $default(_that.id,_that.title,_that.script,_that.icon,_that.selectedTitle,_that.selectedIcon);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String script,  String icon,  String selectedTitle,  String selectedIcon)  $default,) {final _that = this;
switch (_that) {
case _ActionRule():
return $default(_that.id,_that.title,_that.script,_that.icon,_that.selectedTitle,_that.selectedIcon);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String script,  String icon,  String selectedTitle,  String selectedIcon)?  $default,) {final _that = this;
switch (_that) {
case _ActionRule() when $default != null:
return $default(_that.id,_that.title,_that.script,_that.icon,_that.selectedTitle,_that.selectedIcon);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ActionRule implements ActionRule {
  const _ActionRule({required this.id, required this.title, required this.script, this.icon = '', this.selectedTitle = '', this.selectedIcon = ''});
  factory _ActionRule.fromJson(Map<String, dynamic> json) => _$ActionRuleFromJson(json);

@override final  String id;
@override final  String title;
@override final  String script;
@override@JsonKey() final  String icon;
@override@JsonKey() final  String selectedTitle;
@override@JsonKey() final  String selectedIcon;

/// Create a copy of ActionRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActionRuleCopyWith<_ActionRule> get copyWith => __$ActionRuleCopyWithImpl<_ActionRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ActionRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActionRule&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.script, script) || other.script == script)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.selectedTitle, selectedTitle) || other.selectedTitle == selectedTitle)&&(identical(other.selectedIcon, selectedIcon) || other.selectedIcon == selectedIcon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,script,icon,selectedTitle,selectedIcon);
}

@override
String toString() {
    return 'ActionRule(id: $id, title: $title, script: $script, icon: $icon, selectedTitle: $selectedTitle, selectedIcon: $selectedIcon)';
}


}

/// @nodoc
abstract mixin class _$ActionRuleCopyWith<$Res> implements $ActionRuleCopyWith<$Res> {
  factory _$ActionRuleCopyWith(_ActionRule value, $Res Function(_ActionRule) _then) = __$ActionRuleCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String script, String icon, String selectedTitle, String selectedIcon
});




}
/// @nodoc
class __$ActionRuleCopyWithImpl<$Res>
    implements _$ActionRuleCopyWith<$Res> {
  __$ActionRuleCopyWithImpl(this._self, this._then);

  final _ActionRule _self;
  final $Res Function(_ActionRule) _then;

/// Create a copy of ActionRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? script = null,Object? icon = null,Object? selectedTitle = null,Object? selectedIcon = null,}) {
  return _then(_ActionRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,script: null == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,selectedTitle: null == selectedTitle ? _self.selectedTitle : selectedTitle // ignore: cast_nullable_to_non_nullable
as String,selectedIcon: null == selectedIcon ? _self.selectedIcon : selectedIcon // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ActionBinding {

 String get actionId; ActionTrigger get trigger; String get selectedVariable; String get selectedValue;
/// Create a copy of ActionBinding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActionBindingCopyWith<ActionBinding> get copyWith => _$ActionBindingCopyWithImpl<ActionBinding>(this as ActionBinding, _$identity);

  /// Serializes this ActionBinding to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ActionBinding;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActionBinding&&(identical(other.actionId, _this.actionId) || other.actionId == _this.actionId)&&(identical(other.trigger, _this.trigger) || other.trigger == _this.trigger)&&(identical(other.selectedVariable, _this.selectedVariable) || other.selectedVariable == _this.selectedVariable)&&(identical(other.selectedValue, _this.selectedValue) || other.selectedValue == _this.selectedValue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ActionBinding;
  return Object.hash(runtimeType,_this.actionId,_this.trigger,_this.selectedVariable,_this.selectedValue);
}

@override
String toString() {
  final _this = this as ActionBinding;
  return 'ActionBinding(actionId: ${_this.actionId}, trigger: ${_this.trigger}, selectedVariable: ${_this.selectedVariable}, selectedValue: ${_this.selectedValue})';
}


}

/// @nodoc
abstract mixin class $ActionBindingCopyWith<$Res>  {
  factory $ActionBindingCopyWith(ActionBinding value, $Res Function(ActionBinding) _then) = _$ActionBindingCopyWithImpl;
@useResult
$Res call({
 String actionId, ActionTrigger trigger, String selectedVariable, String selectedValue
});




}
/// @nodoc
class _$ActionBindingCopyWithImpl<$Res>
    implements $ActionBindingCopyWith<$Res> {
  _$ActionBindingCopyWithImpl(this._self, this._then);

  final ActionBinding _self;
  final $Res Function(ActionBinding) _then;

/// Create a copy of ActionBinding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? actionId = null,Object? trigger = null,Object? selectedVariable = null,Object? selectedValue = null,}) {
  return _then(ActionBinding(
actionId: null == actionId ? _self.actionId : actionId // ignore: cast_nullable_to_non_nullable
as String,trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as ActionTrigger,selectedVariable: null == selectedVariable ? _self.selectedVariable : selectedVariable // ignore: cast_nullable_to_non_nullable
as String,selectedValue: null == selectedValue ? _self.selectedValue : selectedValue // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ActionBinding].
extension ActionBindingPatterns on ActionBinding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActionBinding value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActionBinding() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActionBinding value)  $default,){
final _that = this;
switch (_that) {
case _ActionBinding():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActionBinding value)?  $default,){
final _that = this;
switch (_that) {
case _ActionBinding() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String actionId,  ActionTrigger trigger,  String selectedVariable,  String selectedValue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActionBinding() when $default != null:
return $default(_that.actionId,_that.trigger,_that.selectedVariable,_that.selectedValue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String actionId,  ActionTrigger trigger,  String selectedVariable,  String selectedValue)  $default,) {final _that = this;
switch (_that) {
case _ActionBinding():
return $default(_that.actionId,_that.trigger,_that.selectedVariable,_that.selectedValue);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String actionId,  ActionTrigger trigger,  String selectedVariable,  String selectedValue)?  $default,) {final _that = this;
switch (_that) {
case _ActionBinding() when $default != null:
return $default(_that.actionId,_that.trigger,_that.selectedVariable,_that.selectedValue);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ActionBinding implements ActionBinding {
  const _ActionBinding({required this.actionId, required this.trigger, this.selectedVariable = '', this.selectedValue = ''});
  factory _ActionBinding.fromJson(Map<String, dynamic> json) => _$ActionBindingFromJson(json);

@override final  String actionId;
@override final  ActionTrigger trigger;
@override@JsonKey() final  String selectedVariable;
@override@JsonKey() final  String selectedValue;

/// Create a copy of ActionBinding
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActionBindingCopyWith<_ActionBinding> get copyWith => __$ActionBindingCopyWithImpl<_ActionBinding>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ActionBindingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActionBinding&&(identical(other.actionId, actionId) || other.actionId == actionId)&&(identical(other.trigger, trigger) || other.trigger == trigger)&&(identical(other.selectedVariable, selectedVariable) || other.selectedVariable == selectedVariable)&&(identical(other.selectedValue, selectedValue) || other.selectedValue == selectedValue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,actionId,trigger,selectedVariable,selectedValue);
}

@override
String toString() {
    return 'ActionBinding(actionId: $actionId, trigger: $trigger, selectedVariable: $selectedVariable, selectedValue: $selectedValue)';
}


}

/// @nodoc
abstract mixin class _$ActionBindingCopyWith<$Res> implements $ActionBindingCopyWith<$Res> {
  factory _$ActionBindingCopyWith(_ActionBinding value, $Res Function(_ActionBinding) _then) = __$ActionBindingCopyWithImpl;
@override @useResult
$Res call({
 String actionId, ActionTrigger trigger, String selectedVariable, String selectedValue
});




}
/// @nodoc
class __$ActionBindingCopyWithImpl<$Res>
    implements _$ActionBindingCopyWith<$Res> {
  __$ActionBindingCopyWithImpl(this._self, this._then);

  final _ActionBinding _self;
  final $Res Function(_ActionBinding) _then;

/// Create a copy of ActionBinding
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? actionId = null,Object? trigger = null,Object? selectedVariable = null,Object? selectedValue = null,}) {
  return _then(_ActionBinding(
actionId: null == actionId ? _self.actionId : actionId // ignore: cast_nullable_to_non_nullable
as String,trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as ActionTrigger,selectedVariable: null == selectedVariable ? _self.selectedVariable : selectedVariable // ignore: cast_nullable_to_non_nullable
as String,selectedValue: null == selectedValue ? _self.selectedValue : selectedValue // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$EndpointRule {

 String get id; String get name; String get icon; bool get visible; List<ActionBinding> get actionBindings; EndpointSource get source; EndpointConfig get config;
/// Create a copy of EndpointRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EndpointRuleCopyWith<EndpointRule> get copyWith => _$EndpointRuleCopyWithImpl<EndpointRule>(this as EndpointRule, _$identity);

  /// Serializes this EndpointRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EndpointRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EndpointRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.visible, _this.visible) || other.visible == _this.visible)&&const DeepCollectionEquality().equals(other.actionBindings, _this.actionBindings)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.config, _this.config) || other.config == _this.config));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EndpointRule;
  return Object.hash(runtimeType,_this.id,_this.name,_this.icon,_this.visible,const DeepCollectionEquality().hash(_this.actionBindings),_this.source,_this.config);
}

@override
String toString() {
  final _this = this as EndpointRule;
  return 'EndpointRule(id: ${_this.id}, name: ${_this.name}, icon: ${_this.icon}, visible: ${_this.visible}, actionBindings: ${_this.actionBindings}, source: ${_this.source}, config: ${_this.config})';
}


}

/// @nodoc
abstract mixin class $EndpointRuleCopyWith<$Res>  {
  factory $EndpointRuleCopyWith(EndpointRule value, $Res Function(EndpointRule) _then) = _$EndpointRuleCopyWithImpl;
@useResult
$Res call({
 String id, String name, String icon, bool visible, List<ActionBinding> actionBindings, EndpointSource source, EndpointConfig config
});


$EndpointSourceCopyWith<$Res> get source;$EndpointConfigCopyWith<$Res> get config;

}
/// @nodoc
class _$EndpointRuleCopyWithImpl<$Res>
    implements $EndpointRuleCopyWith<$Res> {
  _$EndpointRuleCopyWithImpl(this._self, this._then);

  final EndpointRule _self;
  final $Res Function(EndpointRule) _then;

/// Create a copy of EndpointRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? visible = null,Object? actionBindings = null,Object? source = null,Object? config = null,}) {
  return _then(EndpointRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,visible: null == visible ? _self.visible : visible // ignore: cast_nullable_to_non_nullable
as bool,actionBindings: null == actionBindings ? _self.actionBindings : actionBindings // ignore: cast_nullable_to_non_nullable
as List<ActionBinding>,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as EndpointSource,config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as EndpointConfig,
  ));
}
/// Create a copy of EndpointRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EndpointSourceCopyWith<$Res> get source {
  
  return $EndpointSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}/// Create a copy of EndpointRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EndpointConfigCopyWith<$Res> get config {
  
  return $EndpointConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}
}


/// Adds pattern-matching-related methods to [EndpointRule].
extension EndpointRulePatterns on EndpointRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EndpointRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EndpointRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EndpointRule value)  $default,){
final _that = this;
switch (_that) {
case _EndpointRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EndpointRule value)?  $default,){
final _that = this;
switch (_that) {
case _EndpointRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String icon,  bool visible,  List<ActionBinding> actionBindings,  EndpointSource source,  EndpointConfig config)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EndpointRule() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.visible,_that.actionBindings,_that.source,_that.config);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String icon,  bool visible,  List<ActionBinding> actionBindings,  EndpointSource source,  EndpointConfig config)  $default,) {final _that = this;
switch (_that) {
case _EndpointRule():
return $default(_that.id,_that.name,_that.icon,_that.visible,_that.actionBindings,_that.source,_that.config);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String icon,  bool visible,  List<ActionBinding> actionBindings,  EndpointSource source,  EndpointConfig config)?  $default,) {final _that = this;
switch (_that) {
case _EndpointRule() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.visible,_that.actionBindings,_that.source,_that.config);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _EndpointRule extends EndpointRule {
  const _EndpointRule({required this.id, required this.name, this.icon = '', this.visible = true,  List<ActionBinding> actionBindings = const <ActionBinding>[], required this.source, required this.config}): _actionBindings = actionBindings,super._();
  factory _EndpointRule.fromJson(Map<String, dynamic> json) => _$EndpointRuleFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String icon;
@override@JsonKey() final  bool visible;
 final  List<ActionBinding> _actionBindings;
@override@JsonKey() List<ActionBinding> get actionBindings {
  if (_actionBindings is EqualUnmodifiableListView) return _actionBindings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_actionBindings);
}

@override final  EndpointSource source;
@override final  EndpointConfig config;

/// Create a copy of EndpointRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EndpointRuleCopyWith<_EndpointRule> get copyWith => __$EndpointRuleCopyWithImpl<_EndpointRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EndpointRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EndpointRule&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.visible, visible) || other.visible == visible)&&const DeepCollectionEquality().equals(other.actionBindings, _actionBindings)&&(identical(other.source, source) || other.source == source)&&(identical(other.config, config) || other.config == config));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,icon,visible,const DeepCollectionEquality().hash(_actionBindings),source,config);
}

@override
String toString() {
    return 'EndpointRule(id: $id, name: $name, icon: $icon, visible: $visible, actionBindings: $actionBindings, source: $source, config: $config)';
}


}

/// @nodoc
abstract mixin class _$EndpointRuleCopyWith<$Res> implements $EndpointRuleCopyWith<$Res> {
  factory _$EndpointRuleCopyWith(_EndpointRule value, $Res Function(_EndpointRule) _then) = __$EndpointRuleCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String icon, bool visible, List<ActionBinding> actionBindings, EndpointSource source, EndpointConfig config
});


@override $EndpointSourceCopyWith<$Res> get source;@override $EndpointConfigCopyWith<$Res> get config;

}
/// @nodoc
class __$EndpointRuleCopyWithImpl<$Res>
    implements _$EndpointRuleCopyWith<$Res> {
  __$EndpointRuleCopyWithImpl(this._self, this._then);

  final _EndpointRule _self;
  final $Res Function(_EndpointRule) _then;

/// Create a copy of EndpointRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? visible = null,Object? actionBindings = null,Object? source = null,Object? config = null,}) {
  return _then(_EndpointRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,visible: null == visible ? _self.visible : visible // ignore: cast_nullable_to_non_nullable
as bool,actionBindings: null == actionBindings ? _self._actionBindings : actionBindings // ignore: cast_nullable_to_non_nullable
as List<ActionBinding>,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as EndpointSource,config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as EndpointConfig,
  ));
}

/// Create a copy of EndpointRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EndpointSourceCopyWith<$Res> get source {
  
  return $EndpointSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}/// Create a copy of EndpointRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EndpointConfigCopyWith<$Res> get config {
  
  return $EndpointConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}
}

EndpointConfig _$EndpointConfigFromJson(
  Map<String, dynamic> json
) {
        switch (json['type']) {
                  case 'list':
          return ListEndpointConfig.fromJson(
            json
          );
                case 'gallery':
          return GalleryEndpointConfig.fromJson(
            json
          );
                case 'reader':
          return ReaderEndpointConfig.fromJson(
            json
          );
                case 'autocomplete':
          return AutocompleteEndpointConfig.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'type',
  'EndpointConfig',
  'Invalid union type "${json['type']}"!'
);
        }
      
}

/// @nodoc
mixin _$EndpointConfig {



  /// Serializes this EndpointConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EndpointConfig);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'EndpointConfig()';
}


}

/// @nodoc
class $EndpointConfigCopyWith<$Res>  {
$EndpointConfigCopyWith(EndpointConfig _, $Res Function(EndpointConfig) __);
}


/// Adds pattern-matching-related methods to [EndpointConfig].
extension EndpointConfigPatterns on EndpointConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ListEndpointConfig value)?  list,TResult Function( GalleryEndpointConfig value)?  gallery,TResult Function( ReaderEndpointConfig value)?  reader,TResult Function( AutocompleteEndpointConfig value)?  autocomplete,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ListEndpointConfig() when list != null:
return list(_that);case GalleryEndpointConfig() when gallery != null:
return gallery(_that);case ReaderEndpointConfig() when reader != null:
return reader(_that);case AutocompleteEndpointConfig() when autocomplete != null:
return autocomplete(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ListEndpointConfig value)  list,required TResult Function( GalleryEndpointConfig value)  gallery,required TResult Function( ReaderEndpointConfig value)  reader,required TResult Function( AutocompleteEndpointConfig value)  autocomplete,}){
final _that = this;
switch (_that) {
case ListEndpointConfig():
return list(_that);case GalleryEndpointConfig():
return gallery(_that);case ReaderEndpointConfig():
return reader(_that);case AutocompleteEndpointConfig():
return autocomplete(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ListEndpointConfig value)?  list,TResult? Function( GalleryEndpointConfig value)?  gallery,TResult? Function( ReaderEndpointConfig value)?  reader,TResult? Function( AutocompleteEndpointConfig value)?  autocomplete,}){
final _that = this;
switch (_that) {
case ListEndpointConfig() when list != null:
return list(_that);case GalleryEndpointConfig() when gallery != null:
return gallery(_that);case ReaderEndpointConfig() when reader != null:
return reader(_that);case AutocompleteEndpointConfig() when autocomplete != null:
return autocomplete(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function(@JsonKey(includeIfNull: false)  double? defaultAspectRatio,  PaginationRule pagination, @JsonKey(includeIfNull: false)  String? item,  bool search, @JsonKey(includeIfNull: false)  String? autocomplete,  List<EndpointSubpage> subpages,  List<EndpointFilter> filters,  SelectorScript filterScript,  ListDisplayStyle displayStyle)?  list,TResult Function(@JsonKey(includeIfNull: false)  double? defaultAspectRatio,  PaginationRule pagination, @JsonKey(includeIfNull: false)  String? reader, @JsonKey(includeIfNull: false)  String? group)?  gallery,TResult Function(@JsonKey(includeIfNull: false)  double? defaultAspectRatio)?  reader,TResult Function( int timeout)?  autocomplete,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ListEndpointConfig() when list != null:
return list(_that.defaultAspectRatio,_that.pagination,_that.item,_that.search,_that.autocomplete,_that.subpages,_that.filters,_that.filterScript,_that.displayStyle);case GalleryEndpointConfig() when gallery != null:
return gallery(_that.defaultAspectRatio,_that.pagination,_that.reader,_that.group);case ReaderEndpointConfig() when reader != null:
return reader(_that.defaultAspectRatio);case AutocompleteEndpointConfig() when autocomplete != null:
return autocomplete(_that.timeout);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function(@JsonKey(includeIfNull: false)  double? defaultAspectRatio,  PaginationRule pagination, @JsonKey(includeIfNull: false)  String? item,  bool search, @JsonKey(includeIfNull: false)  String? autocomplete,  List<EndpointSubpage> subpages,  List<EndpointFilter> filters,  SelectorScript filterScript,  ListDisplayStyle displayStyle)  list,required TResult Function(@JsonKey(includeIfNull: false)  double? defaultAspectRatio,  PaginationRule pagination, @JsonKey(includeIfNull: false)  String? reader, @JsonKey(includeIfNull: false)  String? group)  gallery,required TResult Function(@JsonKey(includeIfNull: false)  double? defaultAspectRatio)  reader,required TResult Function( int timeout)  autocomplete,}) {final _that = this;
switch (_that) {
case ListEndpointConfig():
return list(_that.defaultAspectRatio,_that.pagination,_that.item,_that.search,_that.autocomplete,_that.subpages,_that.filters,_that.filterScript,_that.displayStyle);case GalleryEndpointConfig():
return gallery(_that.defaultAspectRatio,_that.pagination,_that.reader,_that.group);case ReaderEndpointConfig():
return reader(_that.defaultAspectRatio);case AutocompleteEndpointConfig():
return autocomplete(_that.timeout);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function(@JsonKey(includeIfNull: false)  double? defaultAspectRatio,  PaginationRule pagination, @JsonKey(includeIfNull: false)  String? item,  bool search, @JsonKey(includeIfNull: false)  String? autocomplete,  List<EndpointSubpage> subpages,  List<EndpointFilter> filters,  SelectorScript filterScript,  ListDisplayStyle displayStyle)?  list,TResult? Function(@JsonKey(includeIfNull: false)  double? defaultAspectRatio,  PaginationRule pagination, @JsonKey(includeIfNull: false)  String? reader, @JsonKey(includeIfNull: false)  String? group)?  gallery,TResult? Function(@JsonKey(includeIfNull: false)  double? defaultAspectRatio)?  reader,TResult? Function( int timeout)?  autocomplete,}) {final _that = this;
switch (_that) {
case ListEndpointConfig() when list != null:
return list(_that.defaultAspectRatio,_that.pagination,_that.item,_that.search,_that.autocomplete,_that.subpages,_that.filters,_that.filterScript,_that.displayStyle);case GalleryEndpointConfig() when gallery != null:
return gallery(_that.defaultAspectRatio,_that.pagination,_that.reader,_that.group);case ReaderEndpointConfig() when reader != null:
return reader(_that.defaultAspectRatio);case AutocompleteEndpointConfig() when autocomplete != null:
return autocomplete(_that.timeout);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class ListEndpointConfig extends EndpointConfig {
  const ListEndpointConfig({@JsonKey(includeIfNull: false) this.defaultAspectRatio, required this.pagination, @JsonKey(includeIfNull: false) this.item, this.search = false, @JsonKey(includeIfNull: false) this.autocomplete,  List<EndpointSubpage> subpages = const <EndpointSubpage>[],  List<EndpointFilter> filters = const <EndpointFilter>[], this.filterScript = const SelectorScript.output(), this.displayStyle = ListDisplayStyle.normal,  String? $type}): _subpages = subpages,_filters = filters,$type = $type ?? 'list',super._();
  factory ListEndpointConfig.fromJson(Map<String, dynamic> json) => _$ListEndpointConfigFromJson(json);

@JsonKey(includeIfNull: false) final  double? defaultAspectRatio;
 final  PaginationRule pagination;
@JsonKey(includeIfNull: false) final  String? item;
@JsonKey() final  bool search;
@JsonKey(includeIfNull: false) final  String? autocomplete;
 final  List<EndpointSubpage> _subpages;
@JsonKey() List<EndpointSubpage> get subpages {
  if (_subpages is EqualUnmodifiableListView) return _subpages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subpages);
}

 final  List<EndpointFilter> _filters;
@JsonKey() List<EndpointFilter> get filters {
  if (_filters is EqualUnmodifiableListView) return _filters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_filters);
}

@JsonKey() final  SelectorScript filterScript;
@JsonKey() final  ListDisplayStyle displayStyle;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of EndpointConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListEndpointConfigCopyWith<ListEndpointConfig> get copyWith => _$ListEndpointConfigCopyWithImpl<ListEndpointConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListEndpointConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListEndpointConfig&&(identical(other.defaultAspectRatio, defaultAspectRatio) || other.defaultAspectRatio == defaultAspectRatio)&&(identical(other.pagination, pagination) || other.pagination == pagination)&&(identical(other.item, item) || other.item == item)&&(identical(other.search, search) || other.search == search)&&(identical(other.autocomplete, autocomplete) || other.autocomplete == autocomplete)&&const DeepCollectionEquality().equals(other.subpages, _subpages)&&const DeepCollectionEquality().equals(other.filters, _filters)&&(identical(other.filterScript, filterScript) || other.filterScript == filterScript)&&(identical(other.displayStyle, displayStyle) || other.displayStyle == displayStyle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,defaultAspectRatio,pagination,item,search,autocomplete,const DeepCollectionEquality().hash(_subpages),const DeepCollectionEquality().hash(_filters),filterScript,displayStyle);
}

@override
String toString() {
    return 'EndpointConfig.list(defaultAspectRatio: $defaultAspectRatio, pagination: $pagination, item: $item, search: $search, autocomplete: $autocomplete, subpages: $subpages, filters: $filters, filterScript: $filterScript, displayStyle: $displayStyle)';
}


}

/// @nodoc
abstract mixin class $ListEndpointConfigCopyWith<$Res> implements $EndpointConfigCopyWith<$Res> {
  factory $ListEndpointConfigCopyWith(ListEndpointConfig value, $Res Function(ListEndpointConfig) _then) = _$ListEndpointConfigCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeIfNull: false) double? defaultAspectRatio, PaginationRule pagination,@JsonKey(includeIfNull: false) String? item, bool search,@JsonKey(includeIfNull: false) String? autocomplete, List<EndpointSubpage> subpages, List<EndpointFilter> filters, SelectorScript filterScript, ListDisplayStyle displayStyle
});


$PaginationRuleCopyWith<$Res> get pagination;$SelectorScriptCopyWith<$Res> get filterScript;

}
/// @nodoc
class _$ListEndpointConfigCopyWithImpl<$Res>
    implements $ListEndpointConfigCopyWith<$Res> {
  _$ListEndpointConfigCopyWithImpl(this._self, this._then);

  final ListEndpointConfig _self;
  final $Res Function(ListEndpointConfig) _then;

/// Create a copy of EndpointConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? defaultAspectRatio = freezed,Object? pagination = null,Object? item = freezed,Object? search = null,Object? autocomplete = freezed,Object? subpages = null,Object? filters = null,Object? filterScript = null,Object? displayStyle = null,}) {
  return _then(ListEndpointConfig(
defaultAspectRatio: freezed == defaultAspectRatio ? _self.defaultAspectRatio : defaultAspectRatio // ignore: cast_nullable_to_non_nullable
as double?,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as PaginationRule,item: freezed == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as String?,search: null == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as bool,autocomplete: freezed == autocomplete ? _self.autocomplete : autocomplete // ignore: cast_nullable_to_non_nullable
as String?,subpages: null == subpages ? _self._subpages : subpages // ignore: cast_nullable_to_non_nullable
as List<EndpointSubpage>,filters: null == filters ? _self._filters : filters // ignore: cast_nullable_to_non_nullable
as List<EndpointFilter>,filterScript: null == filterScript ? _self.filterScript : filterScript // ignore: cast_nullable_to_non_nullable
as SelectorScript,displayStyle: null == displayStyle ? _self.displayStyle : displayStyle // ignore: cast_nullable_to_non_nullable
as ListDisplayStyle,
  ));
}

/// Create a copy of EndpointConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationRuleCopyWith<$Res> get pagination {
  
  return $PaginationRuleCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}/// Create a copy of EndpointConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SelectorScriptCopyWith<$Res> get filterScript {
  
  return $SelectorScriptCopyWith<$Res>(_self.filterScript, (value) {
    return _then(_self.copyWith(filterScript: value));
  });
}
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class GalleryEndpointConfig extends EndpointConfig {
  const GalleryEndpointConfig({@JsonKey(includeIfNull: false) this.defaultAspectRatio, required this.pagination, @JsonKey(includeIfNull: false) this.reader, @JsonKey(includeIfNull: false) this.group,  String? $type}): $type = $type ?? 'gallery',super._();
  factory GalleryEndpointConfig.fromJson(Map<String, dynamic> json) => _$GalleryEndpointConfigFromJson(json);

@JsonKey(includeIfNull: false) final  double? defaultAspectRatio;
 final  PaginationRule pagination;
@JsonKey(includeIfNull: false) final  String? reader;
@JsonKey(includeIfNull: false) final  String? group;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of EndpointConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GalleryEndpointConfigCopyWith<GalleryEndpointConfig> get copyWith => _$GalleryEndpointConfigCopyWithImpl<GalleryEndpointConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GalleryEndpointConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GalleryEndpointConfig&&(identical(other.defaultAspectRatio, defaultAspectRatio) || other.defaultAspectRatio == defaultAspectRatio)&&(identical(other.pagination, pagination) || other.pagination == pagination)&&(identical(other.reader, reader) || other.reader == reader)&&(identical(other.group, group) || other.group == group));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,defaultAspectRatio,pagination,reader,group);
}

@override
String toString() {
    return 'EndpointConfig.gallery(defaultAspectRatio: $defaultAspectRatio, pagination: $pagination, reader: $reader, group: $group)';
}


}

/// @nodoc
abstract mixin class $GalleryEndpointConfigCopyWith<$Res> implements $EndpointConfigCopyWith<$Res> {
  factory $GalleryEndpointConfigCopyWith(GalleryEndpointConfig value, $Res Function(GalleryEndpointConfig) _then) = _$GalleryEndpointConfigCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeIfNull: false) double? defaultAspectRatio, PaginationRule pagination,@JsonKey(includeIfNull: false) String? reader,@JsonKey(includeIfNull: false) String? group
});


$PaginationRuleCopyWith<$Res> get pagination;

}
/// @nodoc
class _$GalleryEndpointConfigCopyWithImpl<$Res>
    implements $GalleryEndpointConfigCopyWith<$Res> {
  _$GalleryEndpointConfigCopyWithImpl(this._self, this._then);

  final GalleryEndpointConfig _self;
  final $Res Function(GalleryEndpointConfig) _then;

/// Create a copy of EndpointConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? defaultAspectRatio = freezed,Object? pagination = null,Object? reader = freezed,Object? group = freezed,}) {
  return _then(GalleryEndpointConfig(
defaultAspectRatio: freezed == defaultAspectRatio ? _self.defaultAspectRatio : defaultAspectRatio // ignore: cast_nullable_to_non_nullable
as double?,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as PaginationRule,reader: freezed == reader ? _self.reader : reader // ignore: cast_nullable_to_non_nullable
as String?,group: freezed == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of EndpointConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationRuleCopyWith<$Res> get pagination {
  
  return $PaginationRuleCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class ReaderEndpointConfig extends EndpointConfig {
  const ReaderEndpointConfig({@JsonKey(includeIfNull: false) this.defaultAspectRatio,  String? $type}): $type = $type ?? 'reader',super._();
  factory ReaderEndpointConfig.fromJson(Map<String, dynamic> json) => _$ReaderEndpointConfigFromJson(json);

@JsonKey(includeIfNull: false) final  double? defaultAspectRatio;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of EndpointConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReaderEndpointConfigCopyWith<ReaderEndpointConfig> get copyWith => _$ReaderEndpointConfigCopyWithImpl<ReaderEndpointConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReaderEndpointConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReaderEndpointConfig&&(identical(other.defaultAspectRatio, defaultAspectRatio) || other.defaultAspectRatio == defaultAspectRatio));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,defaultAspectRatio);
}

@override
String toString() {
    return 'EndpointConfig.reader(defaultAspectRatio: $defaultAspectRatio)';
}


}

/// @nodoc
abstract mixin class $ReaderEndpointConfigCopyWith<$Res> implements $EndpointConfigCopyWith<$Res> {
  factory $ReaderEndpointConfigCopyWith(ReaderEndpointConfig value, $Res Function(ReaderEndpointConfig) _then) = _$ReaderEndpointConfigCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeIfNull: false) double? defaultAspectRatio
});




}
/// @nodoc
class _$ReaderEndpointConfigCopyWithImpl<$Res>
    implements $ReaderEndpointConfigCopyWith<$Res> {
  _$ReaderEndpointConfigCopyWithImpl(this._self, this._then);

  final ReaderEndpointConfig _self;
  final $Res Function(ReaderEndpointConfig) _then;

/// Create a copy of EndpointConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? defaultAspectRatio = freezed,}) {
  return _then(ReaderEndpointConfig(
defaultAspectRatio: freezed == defaultAspectRatio ? _self.defaultAspectRatio : defaultAspectRatio // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class AutocompleteEndpointConfig extends EndpointConfig {
  const AutocompleteEndpointConfig({this.timeout = 2000,  String? $type}): $type = $type ?? 'autocomplete',super._();
  factory AutocompleteEndpointConfig.fromJson(Map<String, dynamic> json) => _$AutocompleteEndpointConfigFromJson(json);

@JsonKey() final  int timeout;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of EndpointConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutocompleteEndpointConfigCopyWith<AutocompleteEndpointConfig> get copyWith => _$AutocompleteEndpointConfigCopyWithImpl<AutocompleteEndpointConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AutocompleteEndpointConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AutocompleteEndpointConfig&&(identical(other.timeout, timeout) || other.timeout == timeout));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,timeout);
}

@override
String toString() {
    return 'EndpointConfig.autocomplete(timeout: $timeout)';
}


}

/// @nodoc
abstract mixin class $AutocompleteEndpointConfigCopyWith<$Res> implements $EndpointConfigCopyWith<$Res> {
  factory $AutocompleteEndpointConfigCopyWith(AutocompleteEndpointConfig value, $Res Function(AutocompleteEndpointConfig) _then) = _$AutocompleteEndpointConfigCopyWithImpl;
@useResult
$Res call({
 int timeout
});




}
/// @nodoc
class _$AutocompleteEndpointConfigCopyWithImpl<$Res>
    implements $AutocompleteEndpointConfigCopyWith<$Res> {
  _$AutocompleteEndpointConfigCopyWithImpl(this._self, this._then);

  final AutocompleteEndpointConfig _self;
  final $Res Function(AutocompleteEndpointConfig) _then;

/// Create a copy of EndpointConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? timeout = null,}) {
  return _then(AutocompleteEndpointConfig(
timeout: null == timeout ? _self.timeout : timeout // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$EndpointSubpage {

 String get name; String get key; String get value;
/// Create a copy of EndpointSubpage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EndpointSubpageCopyWith<EndpointSubpage> get copyWith => _$EndpointSubpageCopyWithImpl<EndpointSubpage>(this as EndpointSubpage, _$identity);

  /// Serializes this EndpointSubpage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EndpointSubpage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EndpointSubpage&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.value, _this.value) || other.value == _this.value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EndpointSubpage;
  return Object.hash(runtimeType,_this.name,_this.key,_this.value);
}

@override
String toString() {
  final _this = this as EndpointSubpage;
  return 'EndpointSubpage(name: ${_this.name}, key: ${_this.key}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $EndpointSubpageCopyWith<$Res>  {
  factory $EndpointSubpageCopyWith(EndpointSubpage value, $Res Function(EndpointSubpage) _then) = _$EndpointSubpageCopyWithImpl;
@useResult
$Res call({
 String name, String key, String value
});




}
/// @nodoc
class _$EndpointSubpageCopyWithImpl<$Res>
    implements $EndpointSubpageCopyWith<$Res> {
  _$EndpointSubpageCopyWithImpl(this._self, this._then);

  final EndpointSubpage _self;
  final $Res Function(EndpointSubpage) _then;

/// Create a copy of EndpointSubpage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? key = null,Object? value = null,}) {
  return _then(EndpointSubpage(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [EndpointSubpage].
extension EndpointSubpagePatterns on EndpointSubpage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EndpointSubpage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EndpointSubpage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EndpointSubpage value)  $default,){
final _that = this;
switch (_that) {
case _EndpointSubpage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EndpointSubpage value)?  $default,){
final _that = this;
switch (_that) {
case _EndpointSubpage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String key,  String value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EndpointSubpage() when $default != null:
return $default(_that.name,_that.key,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String key,  String value)  $default,) {final _that = this;
switch (_that) {
case _EndpointSubpage():
return $default(_that.name,_that.key,_that.value);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String key,  String value)?  $default,) {final _that = this;
switch (_that) {
case _EndpointSubpage() when $default != null:
return $default(_that.name,_that.key,_that.value);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EndpointSubpage implements EndpointSubpage {
  const _EndpointSubpage({this.name = '', this.key = '', this.value = ''});
  factory _EndpointSubpage.fromJson(Map<String, dynamic> json) => _$EndpointSubpageFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  String key;
@override@JsonKey() final  String value;

/// Create a copy of EndpointSubpage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EndpointSubpageCopyWith<_EndpointSubpage> get copyWith => __$EndpointSubpageCopyWithImpl<_EndpointSubpage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EndpointSubpageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EndpointSubpage&&(identical(other.name, name) || other.name == name)&&(identical(other.key, key) || other.key == key)&&(identical(other.value, value) || other.value == value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,key,value);
}

@override
String toString() {
    return 'EndpointSubpage(name: $name, key: $key, value: $value)';
}


}

/// @nodoc
abstract mixin class _$EndpointSubpageCopyWith<$Res> implements $EndpointSubpageCopyWith<$Res> {
  factory _$EndpointSubpageCopyWith(_EndpointSubpage value, $Res Function(_EndpointSubpage) _then) = __$EndpointSubpageCopyWithImpl;
@override @useResult
$Res call({
 String name, String key, String value
});




}
/// @nodoc
class __$EndpointSubpageCopyWithImpl<$Res>
    implements _$EndpointSubpageCopyWith<$Res> {
  __$EndpointSubpageCopyWithImpl(this._self, this._then);

  final _EndpointSubpage _self;
  final $Res Function(_EndpointSubpage) _then;

/// Create a copy of EndpointSubpage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? key = null,Object? value = null,}) {
  return _then(_EndpointSubpage(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$EndpointFilter {

 String get name; String get key; EndpointFilterType get type; String get defaultValue;
/// Create a copy of EndpointFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EndpointFilterCopyWith<EndpointFilter> get copyWith => _$EndpointFilterCopyWithImpl<EndpointFilter>(this as EndpointFilter, _$identity);

  /// Serializes this EndpointFilter to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EndpointFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EndpointFilter&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.defaultValue, _this.defaultValue) || other.defaultValue == _this.defaultValue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EndpointFilter;
  return Object.hash(runtimeType,_this.name,_this.key,_this.type,_this.defaultValue);
}

@override
String toString() {
  final _this = this as EndpointFilter;
  return 'EndpointFilter(name: ${_this.name}, key: ${_this.key}, type: ${_this.type}, defaultValue: ${_this.defaultValue})';
}


}

/// @nodoc
abstract mixin class $EndpointFilterCopyWith<$Res>  {
  factory $EndpointFilterCopyWith(EndpointFilter value, $Res Function(EndpointFilter) _then) = _$EndpointFilterCopyWithImpl;
@useResult
$Res call({
 String name, String key, EndpointFilterType type, String defaultValue
});




}
/// @nodoc
class _$EndpointFilterCopyWithImpl<$Res>
    implements $EndpointFilterCopyWith<$Res> {
  _$EndpointFilterCopyWithImpl(this._self, this._then);

  final EndpointFilter _self;
  final $Res Function(EndpointFilter) _then;

/// Create a copy of EndpointFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? key = null,Object? type = null,Object? defaultValue = null,}) {
  return _then(EndpointFilter(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as EndpointFilterType,defaultValue: null == defaultValue ? _self.defaultValue : defaultValue // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [EndpointFilter].
extension EndpointFilterPatterns on EndpointFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EndpointFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EndpointFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EndpointFilter value)  $default,){
final _that = this;
switch (_that) {
case _EndpointFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EndpointFilter value)?  $default,){
final _that = this;
switch (_that) {
case _EndpointFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String key,  EndpointFilterType type,  String defaultValue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EndpointFilter() when $default != null:
return $default(_that.name,_that.key,_that.type,_that.defaultValue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String key,  EndpointFilterType type,  String defaultValue)  $default,) {final _that = this;
switch (_that) {
case _EndpointFilter():
return $default(_that.name,_that.key,_that.type,_that.defaultValue);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String key,  EndpointFilterType type,  String defaultValue)?  $default,) {final _that = this;
switch (_that) {
case _EndpointFilter() when $default != null:
return $default(_that.name,_that.key,_that.type,_that.defaultValue);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EndpointFilter implements EndpointFilter {
  const _EndpointFilter({this.name = '', this.key = '', this.type = EndpointFilterType.text, this.defaultValue = ''});
  factory _EndpointFilter.fromJson(Map<String, dynamic> json) => _$EndpointFilterFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  String key;
@override@JsonKey() final  EndpointFilterType type;
@override@JsonKey() final  String defaultValue;

/// Create a copy of EndpointFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EndpointFilterCopyWith<_EndpointFilter> get copyWith => __$EndpointFilterCopyWithImpl<_EndpointFilter>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EndpointFilterToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EndpointFilter&&(identical(other.name, name) || other.name == name)&&(identical(other.key, key) || other.key == key)&&(identical(other.type, type) || other.type == type)&&(identical(other.defaultValue, defaultValue) || other.defaultValue == defaultValue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,key,type,defaultValue);
}

@override
String toString() {
    return 'EndpointFilter(name: $name, key: $key, type: $type, defaultValue: $defaultValue)';
}


}

/// @nodoc
abstract mixin class _$EndpointFilterCopyWith<$Res> implements $EndpointFilterCopyWith<$Res> {
  factory _$EndpointFilterCopyWith(_EndpointFilter value, $Res Function(_EndpointFilter) _then) = __$EndpointFilterCopyWithImpl;
@override @useResult
$Res call({
 String name, String key, EndpointFilterType type, String defaultValue
});




}
/// @nodoc
class __$EndpointFilterCopyWithImpl<$Res>
    implements _$EndpointFilterCopyWith<$Res> {
  __$EndpointFilterCopyWithImpl(this._self, this._then);

  final _EndpointFilter _self;
  final $Res Function(_EndpointFilter) _then;

/// Create a copy of EndpointFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? key = null,Object? type = null,Object? defaultValue = null,}) {
  return _then(_EndpointFilter(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as EndpointFilterType,defaultValue: null == defaultValue ? _self.defaultValue : defaultValue // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$RequestRule {

 RequestMethod get method;@JsonKey(includeIfNull: false) String? get mirrorGroup; String get url;@FrozenJsonMapConverter() JsonMap get query;@FrozenJsonMapConverter() JsonMap get headers; RequestBodyRule get body; bool get idempotent;
/// Create a copy of RequestRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestRuleCopyWith<RequestRule> get copyWith => _$RequestRuleCopyWithImpl<RequestRule>(this as RequestRule, _$identity);

  /// Serializes this RequestRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RequestRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestRule&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.mirrorGroup, _this.mirrorGroup) || other.mirrorGroup == _this.mirrorGroup)&&(identical(other.url, _this.url) || other.url == _this.url)&&const DeepCollectionEquality().equals(other.query, _this.query)&&const DeepCollectionEquality().equals(other.headers, _this.headers)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.idempotent, _this.idempotent) || other.idempotent == _this.idempotent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RequestRule;
  return Object.hash(runtimeType,_this.method,_this.mirrorGroup,_this.url,const DeepCollectionEquality().hash(_this.query),const DeepCollectionEquality().hash(_this.headers),_this.body,_this.idempotent);
}

@override
String toString() {
  final _this = this as RequestRule;
  return 'RequestRule(method: ${_this.method}, mirrorGroup: ${_this.mirrorGroup}, url: ${_this.url}, query: ${_this.query}, headers: ${_this.headers}, body: ${_this.body}, idempotent: ${_this.idempotent})';
}


}

/// @nodoc
abstract mixin class $RequestRuleCopyWith<$Res>  {
  factory $RequestRuleCopyWith(RequestRule value, $Res Function(RequestRule) _then) = _$RequestRuleCopyWithImpl;
@useResult
$Res call({
 RequestMethod method,@JsonKey(includeIfNull: false) String? mirrorGroup, String url,@FrozenJsonMapConverter() JsonMap query,@FrozenJsonMapConverter() JsonMap headers, RequestBodyRule body, bool idempotent
});


$RequestBodyRuleCopyWith<$Res> get body;

}
/// @nodoc
class _$RequestRuleCopyWithImpl<$Res>
    implements $RequestRuleCopyWith<$Res> {
  _$RequestRuleCopyWithImpl(this._self, this._then);

  final RequestRule _self;
  final $Res Function(RequestRule) _then;

/// Create a copy of RequestRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? method = null,Object? mirrorGroup = freezed,Object? url = null,Object? query = null,Object? headers = null,Object? body = null,Object? idempotent = null,}) {
  return _then(RequestRule(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as RequestMethod,mirrorGroup: freezed == mirrorGroup ? _self.mirrorGroup : mirrorGroup // ignore: cast_nullable_to_non_nullable
as String?,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as JsonMap,headers: null == headers ? _self.headers : headers // ignore: cast_nullable_to_non_nullable
as JsonMap,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as RequestBodyRule,idempotent: null == idempotent ? _self.idempotent : idempotent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of RequestRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestBodyRuleCopyWith<$Res> get body {
  
  return $RequestBodyRuleCopyWith<$Res>(_self.body, (value) {
    return _then(_self.copyWith(body: value));
  });
}
}


/// Adds pattern-matching-related methods to [RequestRule].
extension RequestRulePatterns on RequestRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestRule value)  $default,){
final _that = this;
switch (_that) {
case _RequestRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestRule value)?  $default,){
final _that = this;
switch (_that) {
case _RequestRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequestMethod method, @JsonKey(includeIfNull: false)  String? mirrorGroup,  String url, @FrozenJsonMapConverter()  JsonMap query, @FrozenJsonMapConverter()  JsonMap headers,  RequestBodyRule body,  bool idempotent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestRule() when $default != null:
return $default(_that.method,_that.mirrorGroup,_that.url,_that.query,_that.headers,_that.body,_that.idempotent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequestMethod method, @JsonKey(includeIfNull: false)  String? mirrorGroup,  String url, @FrozenJsonMapConverter()  JsonMap query, @FrozenJsonMapConverter()  JsonMap headers,  RequestBodyRule body,  bool idempotent)  $default,) {final _that = this;
switch (_that) {
case _RequestRule():
return $default(_that.method,_that.mirrorGroup,_that.url,_that.query,_that.headers,_that.body,_that.idempotent);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequestMethod method, @JsonKey(includeIfNull: false)  String? mirrorGroup,  String url, @FrozenJsonMapConverter()  JsonMap query, @FrozenJsonMapConverter()  JsonMap headers,  RequestBodyRule body,  bool idempotent)?  $default,) {final _that = this;
switch (_that) {
case _RequestRule() when $default != null:
return $default(_that.method,_that.mirrorGroup,_that.url,_that.query,_that.headers,_that.body,_that.idempotent);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _RequestRule extends RequestRule {
  const _RequestRule({required this.method, @JsonKey(includeIfNull: false) this.mirrorGroup, required this.url, @FrozenJsonMapConverter()  JsonMap query = const <String, Object?>{}, @FrozenJsonMapConverter()  JsonMap headers = const <String, Object?>{}, this.body = const RequestBodyRule.none(), this.idempotent = false}): _query = query,_headers = headers,super._();
  factory _RequestRule.fromJson(Map<String, dynamic> json) => _$RequestRuleFromJson(json);

@override final  RequestMethod method;
@override@JsonKey(includeIfNull: false) final  String? mirrorGroup;
@override final  String url;
 final  JsonMap _query;
@override@JsonKey()@FrozenJsonMapConverter() JsonMap get query {
  if (_query is EqualUnmodifiableMapView) return _query;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_query);
}

 final  JsonMap _headers;
@override@JsonKey()@FrozenJsonMapConverter() JsonMap get headers {
  if (_headers is EqualUnmodifiableMapView) return _headers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_headers);
}

@override@JsonKey() final  RequestBodyRule body;
@override@JsonKey() final  bool idempotent;

/// Create a copy of RequestRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestRuleCopyWith<_RequestRule> get copyWith => __$RequestRuleCopyWithImpl<_RequestRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestRule&&(identical(other.method, method) || other.method == method)&&(identical(other.mirrorGroup, mirrorGroup) || other.mirrorGroup == mirrorGroup)&&(identical(other.url, url) || other.url == url)&&const DeepCollectionEquality().equals(other.query, _query)&&const DeepCollectionEquality().equals(other.headers, _headers)&&(identical(other.body, body) || other.body == body)&&(identical(other.idempotent, idempotent) || other.idempotent == idempotent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,method,mirrorGroup,url,const DeepCollectionEquality().hash(_query),const DeepCollectionEquality().hash(_headers),body,idempotent);
}

@override
String toString() {
    return 'RequestRule(method: $method, mirrorGroup: $mirrorGroup, url: $url, query: $query, headers: $headers, body: $body, idempotent: $idempotent)';
}


}

/// @nodoc
abstract mixin class _$RequestRuleCopyWith<$Res> implements $RequestRuleCopyWith<$Res> {
  factory _$RequestRuleCopyWith(_RequestRule value, $Res Function(_RequestRule) _then) = __$RequestRuleCopyWithImpl;
@override @useResult
$Res call({
 RequestMethod method,@JsonKey(includeIfNull: false) String? mirrorGroup, String url,@FrozenJsonMapConverter() JsonMap query,@FrozenJsonMapConverter() JsonMap headers, RequestBodyRule body, bool idempotent
});


@override $RequestBodyRuleCopyWith<$Res> get body;

}
/// @nodoc
class __$RequestRuleCopyWithImpl<$Res>
    implements _$RequestRuleCopyWith<$Res> {
  __$RequestRuleCopyWithImpl(this._self, this._then);

  final _RequestRule _self;
  final $Res Function(_RequestRule) _then;

/// Create a copy of RequestRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? method = null,Object? mirrorGroup = freezed,Object? url = null,Object? query = null,Object? headers = null,Object? body = null,Object? idempotent = null,}) {
  return _then(_RequestRule(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as RequestMethod,mirrorGroup: freezed == mirrorGroup ? _self.mirrorGroup : mirrorGroup // ignore: cast_nullable_to_non_nullable
as String?,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,query: null == query ? _self._query : query // ignore: cast_nullable_to_non_nullable
as JsonMap,headers: null == headers ? _self._headers : headers // ignore: cast_nullable_to_non_nullable
as JsonMap,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as RequestBodyRule,idempotent: null == idempotent ? _self.idempotent : idempotent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of RequestRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestBodyRuleCopyWith<$Res> get body {
  
  return $RequestBodyRuleCopyWith<$Res>(_self.body, (value) {
    return _then(_self.copyWith(body: value));
  });
}
}

RequestBodyRule _$RequestBodyRuleFromJson(
  Map<String, dynamic> json
) {
        switch (json['type']) {
                  case 'none':
          return NoRequestBodyRule.fromJson(
            json
          );
                case 'json':
          return JsonRequestBodyRule.fromJson(
            json
          );
                case 'form':
          return FormRequestBodyRule.fromJson(
            json
          );
                case 'text':
          return TextRequestBodyRule.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'type',
  'RequestBodyRule',
  'Invalid union type "${json['type']}"!'
);
        }
      
}

/// @nodoc
mixin _$RequestBodyRule {



  /// Serializes this RequestBodyRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestBodyRule);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestBodyRule()';
}


}

/// @nodoc
class $RequestBodyRuleCopyWith<$Res>  {
$RequestBodyRuleCopyWith(RequestBodyRule _, $Res Function(RequestBodyRule) __);
}


/// Adds pattern-matching-related methods to [RequestBodyRule].
extension RequestBodyRulePatterns on RequestBodyRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NoRequestBodyRule value)?  none,TResult Function( JsonRequestBodyRule value)?  json,TResult Function( FormRequestBodyRule value)?  form,TResult Function( TextRequestBodyRule value)?  text,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NoRequestBodyRule() when none != null:
return none(_that);case JsonRequestBodyRule() when json != null:
return json(_that);case FormRequestBodyRule() when form != null:
return form(_that);case TextRequestBodyRule() when text != null:
return text(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NoRequestBodyRule value)  none,required TResult Function( JsonRequestBodyRule value)  json,required TResult Function( FormRequestBodyRule value)  form,required TResult Function( TextRequestBodyRule value)  text,}){
final _that = this;
switch (_that) {
case NoRequestBodyRule():
return none(_that);case JsonRequestBodyRule():
return json(_that);case FormRequestBodyRule():
return form(_that);case TextRequestBodyRule():
return text(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NoRequestBodyRule value)?  none,TResult? Function( JsonRequestBodyRule value)?  json,TResult? Function( FormRequestBodyRule value)?  form,TResult? Function( TextRequestBodyRule value)?  text,}){
final _that = this;
switch (_that) {
case NoRequestBodyRule() when none != null:
return none(_that);case JsonRequestBodyRule() when json != null:
return json(_that);case FormRequestBodyRule() when form != null:
return form(_that);case TextRequestBodyRule() when text != null:
return text(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  none,TResult Function(@FrozenJsonValueConverter()  Object? value)?  json,TResult Function(@FrozenJsonMapConverter()  JsonMap fields)?  form,TResult Function( String value)?  text,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NoRequestBodyRule() when none != null:
return none();case JsonRequestBodyRule() when json != null:
return json(_that.value);case FormRequestBodyRule() when form != null:
return form(_that.fields);case TextRequestBodyRule() when text != null:
return text(_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  none,required TResult Function(@FrozenJsonValueConverter()  Object? value)  json,required TResult Function(@FrozenJsonMapConverter()  JsonMap fields)  form,required TResult Function( String value)  text,}) {final _that = this;
switch (_that) {
case NoRequestBodyRule():
return none();case JsonRequestBodyRule():
return json(_that.value);case FormRequestBodyRule():
return form(_that.fields);case TextRequestBodyRule():
return text(_that.value);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  none,TResult? Function(@FrozenJsonValueConverter()  Object? value)?  json,TResult? Function(@FrozenJsonMapConverter()  JsonMap fields)?  form,TResult? Function( String value)?  text,}) {final _that = this;
switch (_that) {
case NoRequestBodyRule() when none != null:
return none();case JsonRequestBodyRule() when json != null:
return json(_that.value);case FormRequestBodyRule() when form != null:
return form(_that.fields);case TextRequestBodyRule() when text != null:
return text(_that.value);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class NoRequestBodyRule implements RequestBodyRule {
  const NoRequestBodyRule({ String? $type}): $type = $type ?? 'none';
  factory NoRequestBodyRule.fromJson(Map<String, dynamic> json) => _$NoRequestBodyRuleFromJson(json);



@JsonKey(name: 'type')
final String $type;



@override
Map<String, dynamic> toJson() {
  return _$NoRequestBodyRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoRequestBodyRule);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RequestBodyRule.none()';
}


}




/// @nodoc
@JsonSerializable()

class JsonRequestBodyRule implements RequestBodyRule {
  const JsonRequestBodyRule(@FrozenJsonValueConverter() this.value, { String? $type}): $type = $type ?? 'json';
  factory JsonRequestBodyRule.fromJson(Map<String, dynamic> json) => _$JsonRequestBodyRuleFromJson(json);

@FrozenJsonValueConverter() final  Object? value;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of RequestBodyRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JsonRequestBodyRuleCopyWith<JsonRequestBodyRule> get copyWith => _$JsonRequestBodyRuleCopyWithImpl<JsonRequestBodyRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JsonRequestBodyRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JsonRequestBodyRule&&const DeepCollectionEquality().equals(other.value, value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(value));
}

@override
String toString() {
    return 'RequestBodyRule.json(value: $value)';
}


}

/// @nodoc
abstract mixin class $JsonRequestBodyRuleCopyWith<$Res> implements $RequestBodyRuleCopyWith<$Res> {
  factory $JsonRequestBodyRuleCopyWith(JsonRequestBodyRule value, $Res Function(JsonRequestBodyRule) _then) = _$JsonRequestBodyRuleCopyWithImpl;
@useResult
$Res call({
@FrozenJsonValueConverter() Object? value
});




}
/// @nodoc
class _$JsonRequestBodyRuleCopyWithImpl<$Res>
    implements $JsonRequestBodyRuleCopyWith<$Res> {
  _$JsonRequestBodyRuleCopyWithImpl(this._self, this._then);

  final JsonRequestBodyRule _self;
  final $Res Function(JsonRequestBodyRule) _then;

/// Create a copy of RequestBodyRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = freezed,}) {
  return _then(JsonRequestBodyRule(
freezed == value ? _self.value : value ,
  ));
}


}

/// @nodoc
@JsonSerializable()

class FormRequestBodyRule implements RequestBodyRule {
  const FormRequestBodyRule(@FrozenJsonMapConverter()  JsonMap fields, { String? $type}): _fields = fields,$type = $type ?? 'form';
  factory FormRequestBodyRule.fromJson(Map<String, dynamic> json) => _$FormRequestBodyRuleFromJson(json);

 final  JsonMap _fields;
@FrozenJsonMapConverter() JsonMap get fields {
  if (_fields is EqualUnmodifiableMapView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fields);
}


@JsonKey(name: 'type')
final String $type;


/// Create a copy of RequestBodyRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FormRequestBodyRuleCopyWith<FormRequestBodyRule> get copyWith => _$FormRequestBodyRuleCopyWithImpl<FormRequestBodyRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FormRequestBodyRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FormRequestBodyRule&&const DeepCollectionEquality().equals(other.fields, _fields));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_fields));
}

@override
String toString() {
    return 'RequestBodyRule.form(fields: $fields)';
}


}

/// @nodoc
abstract mixin class $FormRequestBodyRuleCopyWith<$Res> implements $RequestBodyRuleCopyWith<$Res> {
  factory $FormRequestBodyRuleCopyWith(FormRequestBodyRule value, $Res Function(FormRequestBodyRule) _then) = _$FormRequestBodyRuleCopyWithImpl;
@useResult
$Res call({
@FrozenJsonMapConverter() JsonMap fields
});




}
/// @nodoc
class _$FormRequestBodyRuleCopyWithImpl<$Res>
    implements $FormRequestBodyRuleCopyWith<$Res> {
  _$FormRequestBodyRuleCopyWithImpl(this._self, this._then);

  final FormRequestBodyRule _self;
  final $Res Function(FormRequestBodyRule) _then;

/// Create a copy of RequestBodyRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? fields = null,}) {
  return _then(FormRequestBodyRule(
null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as JsonMap,
  ));
}


}

/// @nodoc
@JsonSerializable()

class TextRequestBodyRule implements RequestBodyRule {
  const TextRequestBodyRule(this.value, { String? $type}): $type = $type ?? 'text';
  factory TextRequestBodyRule.fromJson(Map<String, dynamic> json) => _$TextRequestBodyRuleFromJson(json);

 final  String value;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of RequestBodyRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TextRequestBodyRuleCopyWith<TextRequestBodyRule> get copyWith => _$TextRequestBodyRuleCopyWithImpl<TextRequestBodyRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TextRequestBodyRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TextRequestBodyRule&&(identical(other.value, value) || other.value == value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value);
}

@override
String toString() {
    return 'RequestBodyRule.text(value: $value)';
}


}

/// @nodoc
abstract mixin class $TextRequestBodyRuleCopyWith<$Res> implements $RequestBodyRuleCopyWith<$Res> {
  factory $TextRequestBodyRuleCopyWith(TextRequestBodyRule value, $Res Function(TextRequestBodyRule) _then) = _$TextRequestBodyRuleCopyWithImpl;
@useResult
$Res call({
 String value
});




}
/// @nodoc
class _$TextRequestBodyRuleCopyWithImpl<$Res>
    implements $TextRequestBodyRuleCopyWith<$Res> {
  _$TextRequestBodyRuleCopyWithImpl(this._self, this._then);

  final TextRequestBodyRule _self;
  final $Res Function(TextRequestBodyRule) _then;

/// Create a copy of RequestBodyRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(TextRequestBodyRule(
null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

PaginationRule _$PaginationRuleFromJson(
  Map<String, dynamic> json
) {
        switch (json['type']) {
                  case 'none':
          return NoPaginationRule.fromJson(
            json
          );
                case 'fixed':
          return FixedPaginationRule.fromJson(
            json
          );
                case 'variable':
          return VariablePaginationRule.fromJson(
            json
          );
                case 'continuation':
          return ContinuationPaginationRule.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'type',
  'PaginationRule',
  'Invalid union type "${json['type']}"!'
);
        }
      
}

/// @nodoc
mixin _$PaginationRule {



  /// Serializes this PaginationRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PaginationRule);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PaginationRule()';
}


}

/// @nodoc
class $PaginationRuleCopyWith<$Res>  {
$PaginationRuleCopyWith(PaginationRule _, $Res Function(PaginationRule) __);
}


/// Adds pattern-matching-related methods to [PaginationRule].
extension PaginationRulePatterns on PaginationRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NoPaginationRule value)?  none,TResult Function( FixedPaginationRule value)?  fixed,TResult Function( VariablePaginationRule value)?  variable,TResult Function( ContinuationPaginationRule value)?  continuation,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NoPaginationRule() when none != null:
return none(_that);case FixedPaginationRule() when fixed != null:
return fixed(_that);case VariablePaginationRule() when variable != null:
return variable(_that);case ContinuationPaginationRule() when continuation != null:
return continuation(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NoPaginationRule value)  none,required TResult Function( FixedPaginationRule value)  fixed,required TResult Function( VariablePaginationRule value)  variable,required TResult Function( ContinuationPaginationRule value)  continuation,}){
final _that = this;
switch (_that) {
case NoPaginationRule():
return none(_that);case FixedPaginationRule():
return fixed(_that);case VariablePaginationRule():
return variable(_that);case ContinuationPaginationRule():
return continuation(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NoPaginationRule value)?  none,TResult? Function( FixedPaginationRule value)?  fixed,TResult? Function( VariablePaginationRule value)?  variable,TResult? Function( ContinuationPaginationRule value)?  continuation,}){
final _that = this;
switch (_that) {
case NoPaginationRule() when none != null:
return none(_that);case FixedPaginationRule() when fixed != null:
return fixed(_that);case VariablePaginationRule() when variable != null:
return variable(_that);case ContinuationPaginationRule() when continuation != null:
return continuation(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  none,TResult Function( String variable,  int initial,  int step)?  fixed,TResult Function( String variable,  int initial,  int step)?  variable,TResult Function( ContinuationTarget target, @JsonKey(includeIfNull: false)  String? variable)?  continuation,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NoPaginationRule() when none != null:
return none();case FixedPaginationRule() when fixed != null:
return fixed(_that.variable,_that.initial,_that.step);case VariablePaginationRule() when variable != null:
return variable(_that.variable,_that.initial,_that.step);case ContinuationPaginationRule() when continuation != null:
return continuation(_that.target,_that.variable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  none,required TResult Function( String variable,  int initial,  int step)  fixed,required TResult Function( String variable,  int initial,  int step)  variable,required TResult Function( ContinuationTarget target, @JsonKey(includeIfNull: false)  String? variable)  continuation,}) {final _that = this;
switch (_that) {
case NoPaginationRule():
return none();case FixedPaginationRule():
return fixed(_that.variable,_that.initial,_that.step);case VariablePaginationRule():
return variable(_that.variable,_that.initial,_that.step);case ContinuationPaginationRule():
return continuation(_that.target,_that.variable);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  none,TResult? Function( String variable,  int initial,  int step)?  fixed,TResult? Function( String variable,  int initial,  int step)?  variable,TResult? Function( ContinuationTarget target, @JsonKey(includeIfNull: false)  String? variable)?  continuation,}) {final _that = this;
switch (_that) {
case NoPaginationRule() when none != null:
return none();case FixedPaginationRule() when fixed != null:
return fixed(_that.variable,_that.initial,_that.step);case VariablePaginationRule() when variable != null:
return variable(_that.variable,_that.initial,_that.step);case ContinuationPaginationRule() when continuation != null:
return continuation(_that.target,_that.variable);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class NoPaginationRule implements PaginationRule {
  const NoPaginationRule({ String? $type}): $type = $type ?? 'none';
  factory NoPaginationRule.fromJson(Map<String, dynamic> json) => _$NoPaginationRuleFromJson(json);



@JsonKey(name: 'type')
final String $type;



@override
Map<String, dynamic> toJson() {
  return _$NoPaginationRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoPaginationRule);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PaginationRule.none()';
}


}




/// @nodoc
@JsonSerializable()

class FixedPaginationRule implements PaginationRule {
  const FixedPaginationRule({required this.variable, required this.initial, required this.step,  String? $type}): $type = $type ?? 'fixed';
  factory FixedPaginationRule.fromJson(Map<String, dynamic> json) => _$FixedPaginationRuleFromJson(json);

 final  String variable;
 final  int initial;
 final  int step;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of PaginationRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FixedPaginationRuleCopyWith<FixedPaginationRule> get copyWith => _$FixedPaginationRuleCopyWithImpl<FixedPaginationRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FixedPaginationRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FixedPaginationRule&&(identical(other.variable, variable) || other.variable == variable)&&(identical(other.initial, initial) || other.initial == initial)&&(identical(other.step, step) || other.step == step));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,variable,initial,step);
}

@override
String toString() {
    return 'PaginationRule.fixed(variable: $variable, initial: $initial, step: $step)';
}


}

/// @nodoc
abstract mixin class $FixedPaginationRuleCopyWith<$Res> implements $PaginationRuleCopyWith<$Res> {
  factory $FixedPaginationRuleCopyWith(FixedPaginationRule value, $Res Function(FixedPaginationRule) _then) = _$FixedPaginationRuleCopyWithImpl;
@useResult
$Res call({
 String variable, int initial, int step
});




}
/// @nodoc
class _$FixedPaginationRuleCopyWithImpl<$Res>
    implements $FixedPaginationRuleCopyWith<$Res> {
  _$FixedPaginationRuleCopyWithImpl(this._self, this._then);

  final FixedPaginationRule _self;
  final $Res Function(FixedPaginationRule) _then;

/// Create a copy of PaginationRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? variable = null,Object? initial = null,Object? step = null,}) {
  return _then(FixedPaginationRule(
variable: null == variable ? _self.variable : variable // ignore: cast_nullable_to_non_nullable
as String,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as int,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class VariablePaginationRule implements PaginationRule {
  const VariablePaginationRule({required this.variable, required this.initial, required this.step,  String? $type}): $type = $type ?? 'variable';
  factory VariablePaginationRule.fromJson(Map<String, dynamic> json) => _$VariablePaginationRuleFromJson(json);

 final  String variable;
 final  int initial;
 final  int step;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of PaginationRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VariablePaginationRuleCopyWith<VariablePaginationRule> get copyWith => _$VariablePaginationRuleCopyWithImpl<VariablePaginationRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VariablePaginationRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VariablePaginationRule&&(identical(other.variable, variable) || other.variable == variable)&&(identical(other.initial, initial) || other.initial == initial)&&(identical(other.step, step) || other.step == step));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,variable,initial,step);
}

@override
String toString() {
    return 'PaginationRule.variable(variable: $variable, initial: $initial, step: $step)';
}


}

/// @nodoc
abstract mixin class $VariablePaginationRuleCopyWith<$Res> implements $PaginationRuleCopyWith<$Res> {
  factory $VariablePaginationRuleCopyWith(VariablePaginationRule value, $Res Function(VariablePaginationRule) _then) = _$VariablePaginationRuleCopyWithImpl;
@useResult
$Res call({
 String variable, int initial, int step
});




}
/// @nodoc
class _$VariablePaginationRuleCopyWithImpl<$Res>
    implements $VariablePaginationRuleCopyWith<$Res> {
  _$VariablePaginationRuleCopyWithImpl(this._self, this._then);

  final VariablePaginationRule _self;
  final $Res Function(VariablePaginationRule) _then;

/// Create a copy of PaginationRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? variable = null,Object? initial = null,Object? step = null,}) {
  return _then(VariablePaginationRule(
variable: null == variable ? _self.variable : variable // ignore: cast_nullable_to_non_nullable
as String,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as int,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ContinuationPaginationRule implements PaginationRule {
  const ContinuationPaginationRule({required this.target, @JsonKey(includeIfNull: false) this.variable,  String? $type}): $type = $type ?? 'continuation';
  factory ContinuationPaginationRule.fromJson(Map<String, dynamic> json) => _$ContinuationPaginationRuleFromJson(json);

 final  ContinuationTarget target;
@JsonKey(includeIfNull: false) final  String? variable;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of PaginationRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContinuationPaginationRuleCopyWith<ContinuationPaginationRule> get copyWith => _$ContinuationPaginationRuleCopyWithImpl<ContinuationPaginationRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContinuationPaginationRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ContinuationPaginationRule&&(identical(other.target, target) || other.target == target)&&(identical(other.variable, variable) || other.variable == variable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,target,variable);
}

@override
String toString() {
    return 'PaginationRule.continuation(target: $target, variable: $variable)';
}


}

/// @nodoc
abstract mixin class $ContinuationPaginationRuleCopyWith<$Res> implements $PaginationRuleCopyWith<$Res> {
  factory $ContinuationPaginationRuleCopyWith(ContinuationPaginationRule value, $Res Function(ContinuationPaginationRule) _then) = _$ContinuationPaginationRuleCopyWithImpl;
@useResult
$Res call({
 ContinuationTarget target,@JsonKey(includeIfNull: false) String? variable
});




}
/// @nodoc
class _$ContinuationPaginationRuleCopyWithImpl<$Res>
    implements $ContinuationPaginationRuleCopyWith<$Res> {
  _$ContinuationPaginationRuleCopyWithImpl(this._self, this._then);

  final ContinuationPaginationRule _self;
  final $Res Function(ContinuationPaginationRule) _then;

/// Create a copy of PaginationRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? target = null,Object? variable = freezed,}) {
  return _then(ContinuationPaginationRule(
target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as ContinuationTarget,variable: freezed == variable ? _self.variable : variable // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
