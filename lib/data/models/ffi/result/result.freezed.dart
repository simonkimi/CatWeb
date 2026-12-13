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
DetailPreviewItem _$DetailPreviewItemFromJson(
  Map<String, dynamic> json
) {
    return _PreviewItem.fromJson(
      json
    );
}

/// @nodoc
mixin _$DetailPreviewItem implements DiagnosticableTreeMixin {

 ImageResult? get previewImage; String? get target; DocumentFragment? get parentData;
/// Create a copy of DetailPreviewItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DetailPreviewItemCopyWith<DetailPreviewItem> get copyWith => _$DetailPreviewItemCopyWithImpl<DetailPreviewItem>(this as DetailPreviewItem, _$identity);

  /// Serializes this DetailPreviewItem to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as DetailPreviewItem;
  properties
    ..add(DiagnosticsProperty('type', 'DetailPreviewItem'))
    ..add(DiagnosticsProperty('previewImage', _this.previewImage))..add(DiagnosticsProperty('target', _this.target))..add(DiagnosticsProperty('parentData', _this.parentData));
}

@override
bool operator ==(Object other) {
  final _this = this as DetailPreviewItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DetailPreviewItem&&(identical(other.previewImage, _this.previewImage) || other.previewImage == _this.previewImage)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.parentData, _this.parentData) || other.parentData == _this.parentData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DetailPreviewItem;
  return Object.hash(runtimeType,_this.previewImage,_this.target,_this.parentData);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as DetailPreviewItem;
  return 'DetailPreviewItem(previewImage: ${_this.previewImage}, target: ${_this.target}, parentData: ${_this.parentData})';
}


}

/// @nodoc
abstract mixin class $DetailPreviewItemCopyWith<$Res>  {
  factory $DetailPreviewItemCopyWith(DetailPreviewItem value, $Res Function(DetailPreviewItem) _then) = _$DetailPreviewItemCopyWithImpl;
@useResult
$Res call({
 ImageResult? previewImage, String? target, DocumentFragment? parentData
});


$ImageResultCopyWith<$Res>? get previewImage;$DocumentFragmentCopyWith<$Res>? get parentData;

}
/// @nodoc
class _$DetailPreviewItemCopyWithImpl<$Res>
    implements $DetailPreviewItemCopyWith<$Res> {
  _$DetailPreviewItemCopyWithImpl(this._self, this._then);

  final DetailPreviewItem _self;
  final $Res Function(DetailPreviewItem) _then;

/// Create a copy of DetailPreviewItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? previewImage = freezed,Object? target = freezed,Object? parentData = freezed,}) {
  return _then(DetailPreviewItem(
previewImage: freezed == previewImage ? _self.previewImage : previewImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String?,parentData: freezed == parentData ? _self.parentData : parentData // ignore: cast_nullable_to_non_nullable
as DocumentFragment?,
  ));
}
/// Create a copy of DetailPreviewItem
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
}/// Create a copy of DetailPreviewItem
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
}
}


/// Adds pattern-matching-related methods to [DetailPreviewItem].
extension DetailPreviewItemPatterns on DetailPreviewItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PreviewItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PreviewItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PreviewItem value)  $default,){
final _that = this;
switch (_that) {
case _PreviewItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PreviewItem value)?  $default,){
final _that = this;
switch (_that) {
case _PreviewItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ImageResult? previewImage,  String? target,  DocumentFragment? parentData)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PreviewItem() when $default != null:
return $default(_that.previewImage,_that.target,_that.parentData);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ImageResult? previewImage,  String? target,  DocumentFragment? parentData)  $default,) {final _that = this;
switch (_that) {
case _PreviewItem():
return $default(_that.previewImage,_that.target,_that.parentData);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ImageResult? previewImage,  String? target,  DocumentFragment? parentData)?  $default,) {final _that = this;
switch (_that) {
case _PreviewItem() when $default != null:
return $default(_that.previewImage,_that.target,_that.parentData);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _PreviewItem with DiagnosticableTreeMixin implements DetailPreviewItem {
  const _PreviewItem({this.previewImage, this.target, this.parentData});
  factory _PreviewItem.fromJson(Map<String, dynamic> json) => _$PreviewItemFromJson(json);

@override final  ImageResult? previewImage;
@override final  String? target;
@override final  DocumentFragment? parentData;

/// Create a copy of DetailPreviewItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PreviewItemCopyWith<_PreviewItem> get copyWith => __$PreviewItemCopyWithImpl<_PreviewItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PreviewItemToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'DetailPreviewItem'))
    ..add(DiagnosticsProperty('previewImage', previewImage))..add(DiagnosticsProperty('target', target))..add(DiagnosticsProperty('parentData', parentData));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PreviewItem&&(identical(other.previewImage, previewImage) || other.previewImage == previewImage)&&(identical(other.target, target) || other.target == target)&&(identical(other.parentData, parentData) || other.parentData == parentData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,previewImage,target,parentData);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'DetailPreviewItem(previewImage: $previewImage, target: $target, parentData: $parentData)';
}


}

/// @nodoc
abstract mixin class _$PreviewItemCopyWith<$Res> implements $DetailPreviewItemCopyWith<$Res> {
  factory _$PreviewItemCopyWith(_PreviewItem value, $Res Function(_PreviewItem) _then) = __$PreviewItemCopyWithImpl;
@override @useResult
$Res call({
 ImageResult? previewImage, String? target, DocumentFragment? parentData
});


@override $ImageResultCopyWith<$Res>? get previewImage;@override $DocumentFragmentCopyWith<$Res>? get parentData;

}
/// @nodoc
class __$PreviewItemCopyWithImpl<$Res>
    implements _$PreviewItemCopyWith<$Res> {
  __$PreviewItemCopyWithImpl(this._self, this._then);

  final _PreviewItem _self;
  final $Res Function(_PreviewItem) _then;

/// Create a copy of DetailPreviewItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? previewImage = freezed,Object? target = freezed,Object? parentData = freezed,}) {
  return _then(_PreviewItem(
previewImage: freezed == previewImage ? _self.previewImage : previewImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String?,parentData: freezed == parentData ? _self.parentData : parentData // ignore: cast_nullable_to_non_nullable
as DocumentFragment?,
  ));
}

/// Create a copy of DetailPreviewItem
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
}/// Create a copy of DetailPreviewItem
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
}
}


/// @nodoc
mixin _$DetailGroupItem implements DiagnosticableTreeMixin {

 StringResult? get title; int? get imageCount; ImageResult? get previewImage; String? get target; DocumentFragment? get parentData;
/// Create a copy of DetailGroupItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DetailGroupItemCopyWith<DetailGroupItem> get copyWith => _$DetailGroupItemCopyWithImpl<DetailGroupItem>(this as DetailGroupItem, _$identity);

  /// Serializes this DetailGroupItem to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as DetailGroupItem;
  properties
    ..add(DiagnosticsProperty('type', 'DetailGroupItem'))
    ..add(DiagnosticsProperty('title', _this.title))..add(DiagnosticsProperty('imageCount', _this.imageCount))..add(DiagnosticsProperty('previewImage', _this.previewImage))..add(DiagnosticsProperty('target', _this.target))..add(DiagnosticsProperty('parentData', _this.parentData));
}

@override
bool operator ==(Object other) {
  final _this = this as DetailGroupItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DetailGroupItem&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.previewImage, _this.previewImage) || other.previewImage == _this.previewImage)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.parentData, _this.parentData) || other.parentData == _this.parentData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DetailGroupItem;
  return Object.hash(runtimeType,_this.title,_this.imageCount,_this.previewImage,_this.target,_this.parentData);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as DetailGroupItem;
  return 'DetailGroupItem(title: ${_this.title}, imageCount: ${_this.imageCount}, previewImage: ${_this.previewImage}, target: ${_this.target}, parentData: ${_this.parentData})';
}


}

/// @nodoc
abstract mixin class $DetailGroupItemCopyWith<$Res>  {
  factory $DetailGroupItemCopyWith(DetailGroupItem value, $Res Function(DetailGroupItem) _then) = _$DetailGroupItemCopyWithImpl;
@useResult
$Res call({
 StringResult? title, int? imageCount, ImageResult? previewImage, String? target, DocumentFragment? parentData
});


$StringResultCopyWith<$Res>? get title;$ImageResultCopyWith<$Res>? get previewImage;$DocumentFragmentCopyWith<$Res>? get parentData;

}
/// @nodoc
class _$DetailGroupItemCopyWithImpl<$Res>
    implements $DetailGroupItemCopyWith<$Res> {
  _$DetailGroupItemCopyWithImpl(this._self, this._then);

  final DetailGroupItem _self;
  final $Res Function(DetailGroupItem) _then;

/// Create a copy of DetailGroupItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? imageCount = freezed,Object? previewImage = freezed,Object? target = freezed,Object? parentData = freezed,}) {
  return _then(DetailGroupItem(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringResult?,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,previewImage: freezed == previewImage ? _self.previewImage : previewImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String?,parentData: freezed == parentData ? _self.parentData : parentData // ignore: cast_nullable_to_non_nullable
as DocumentFragment?,
  ));
}
/// Create a copy of DetailGroupItem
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
}/// Create a copy of DetailGroupItem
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
}/// Create a copy of DetailGroupItem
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
}
}


/// Adds pattern-matching-related methods to [DetailGroupItem].
extension DetailGroupItemPatterns on DetailGroupItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DetailGroupItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DetailGroupItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DetailGroupItem value)  $default,){
final _that = this;
switch (_that) {
case _DetailGroupItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DetailGroupItem value)?  $default,){
final _that = this;
switch (_that) {
case _DetailGroupItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StringResult? title,  int? imageCount,  ImageResult? previewImage,  String? target,  DocumentFragment? parentData)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DetailGroupItem() when $default != null:
return $default(_that.title,_that.imageCount,_that.previewImage,_that.target,_that.parentData);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StringResult? title,  int? imageCount,  ImageResult? previewImage,  String? target,  DocumentFragment? parentData)  $default,) {final _that = this;
switch (_that) {
case _DetailGroupItem():
return $default(_that.title,_that.imageCount,_that.previewImage,_that.target,_that.parentData);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StringResult? title,  int? imageCount,  ImageResult? previewImage,  String? target,  DocumentFragment? parentData)?  $default,) {final _that = this;
switch (_that) {
case _DetailGroupItem() when $default != null:
return $default(_that.title,_that.imageCount,_that.previewImage,_that.target,_that.parentData);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _DetailGroupItem with DiagnosticableTreeMixin implements DetailGroupItem {
  const _DetailGroupItem({this.title, this.imageCount, this.previewImage, this.target, this.parentData});
  factory _DetailGroupItem.fromJson(Map<String, dynamic> json) => _$DetailGroupItemFromJson(json);

@override final  StringResult? title;
@override final  int? imageCount;
@override final  ImageResult? previewImage;
@override final  String? target;
@override final  DocumentFragment? parentData;

/// Create a copy of DetailGroupItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DetailGroupItemCopyWith<_DetailGroupItem> get copyWith => __$DetailGroupItemCopyWithImpl<_DetailGroupItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DetailGroupItemToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'DetailGroupItem'))
    ..add(DiagnosticsProperty('title', title))..add(DiagnosticsProperty('imageCount', imageCount))..add(DiagnosticsProperty('previewImage', previewImage))..add(DiagnosticsProperty('target', target))..add(DiagnosticsProperty('parentData', parentData));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DetailGroupItem&&(identical(other.title, title) || other.title == title)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.previewImage, previewImage) || other.previewImage == previewImage)&&(identical(other.target, target) || other.target == target)&&(identical(other.parentData, parentData) || other.parentData == parentData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,imageCount,previewImage,target,parentData);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'DetailGroupItem(title: $title, imageCount: $imageCount, previewImage: $previewImage, target: $target, parentData: $parentData)';
}


}

/// @nodoc
abstract mixin class _$DetailGroupItemCopyWith<$Res> implements $DetailGroupItemCopyWith<$Res> {
  factory _$DetailGroupItemCopyWith(_DetailGroupItem value, $Res Function(_DetailGroupItem) _then) = __$DetailGroupItemCopyWithImpl;
@override @useResult
$Res call({
 StringResult? title, int? imageCount, ImageResult? previewImage, String? target, DocumentFragment? parentData
});


@override $StringResultCopyWith<$Res>? get title;@override $ImageResultCopyWith<$Res>? get previewImage;@override $DocumentFragmentCopyWith<$Res>? get parentData;

}
/// @nodoc
class __$DetailGroupItemCopyWithImpl<$Res>
    implements _$DetailGroupItemCopyWith<$Res> {
  __$DetailGroupItemCopyWithImpl(this._self, this._then);

  final _DetailGroupItem _self;
  final $Res Function(_DetailGroupItem) _then;

/// Create a copy of DetailGroupItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? imageCount = freezed,Object? previewImage = freezed,Object? target = freezed,Object? parentData = freezed,}) {
  return _then(_DetailGroupItem(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringResult?,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,previewImage: freezed == previewImage ? _self.previewImage : previewImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String?,parentData: freezed == parentData ? _self.parentData : parentData // ignore: cast_nullable_to_non_nullable
as DocumentFragment?,
  ));
}

/// Create a copy of DetailGroupItem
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
}/// Create a copy of DetailGroupItem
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
}/// Create a copy of DetailGroupItem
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
}
}


/// @nodoc
mixin _$DetailParserResult implements DiagnosticableTreeMixin {

 StringResult? get title; StringResult? get subtitle; StringResult? get language; int? get imageCount; StringResult? get uploadTime; int? get countPrePage; int? get pageCount; StringResult? get description; double? get star; List<DetailPreviewItem>? get previews; List<DetailGroupItem> get groups; ImageResult? get coverImage; List<TagResult>? get badges; List<TagResult>? get tags; List<CommentResult>? get comments; String? get nextPage; bool? get isSuccess; StringResult? get failMessage; List<EnvResult> get envs; List<ParserError> get errors;
/// Create a copy of DetailParserResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DetailParserResultCopyWith<DetailParserResult> get copyWith => _$DetailParserResultCopyWithImpl<DetailParserResult>(this as DetailParserResult, _$identity);

  /// Serializes this DetailParserResult to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as DetailParserResult;
  properties
    ..add(DiagnosticsProperty('type', 'DetailParserResult'))
    ..add(DiagnosticsProperty('title', _this.title))..add(DiagnosticsProperty('subtitle', _this.subtitle))..add(DiagnosticsProperty('language', _this.language))..add(DiagnosticsProperty('imageCount', _this.imageCount))..add(DiagnosticsProperty('uploadTime', _this.uploadTime))..add(DiagnosticsProperty('countPrePage', _this.countPrePage))..add(DiagnosticsProperty('pageCount', _this.pageCount))..add(DiagnosticsProperty('description', _this.description))..add(DiagnosticsProperty('star', _this.star))..add(DiagnosticsProperty('previews', _this.previews))..add(DiagnosticsProperty('groups', _this.groups))..add(DiagnosticsProperty('coverImage', _this.coverImage))..add(DiagnosticsProperty('badges', _this.badges))..add(DiagnosticsProperty('tags', _this.tags))..add(DiagnosticsProperty('comments', _this.comments))..add(DiagnosticsProperty('nextPage', _this.nextPage))..add(DiagnosticsProperty('isSuccess', _this.isSuccess))..add(DiagnosticsProperty('failMessage', _this.failMessage))..add(DiagnosticsProperty('envs', _this.envs))..add(DiagnosticsProperty('errors', _this.errors));
}

@override
bool operator ==(Object other) {
  final _this = this as DetailParserResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DetailParserResult&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.uploadTime, _this.uploadTime) || other.uploadTime == _this.uploadTime)&&(identical(other.countPrePage, _this.countPrePage) || other.countPrePage == _this.countPrePage)&&(identical(other.pageCount, _this.pageCount) || other.pageCount == _this.pageCount)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.star, _this.star) || other.star == _this.star)&&const DeepCollectionEquality().equals(other.previews, _this.previews)&&const DeepCollectionEquality().equals(other.groups, _this.groups)&&(identical(other.coverImage, _this.coverImage) || other.coverImage == _this.coverImage)&&const DeepCollectionEquality().equals(other.badges, _this.badges)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&const DeepCollectionEquality().equals(other.comments, _this.comments)&&(identical(other.nextPage, _this.nextPage) || other.nextPage == _this.nextPage)&&(identical(other.isSuccess, _this.isSuccess) || other.isSuccess == _this.isSuccess)&&(identical(other.failMessage, _this.failMessage) || other.failMessage == _this.failMessage)&&const DeepCollectionEquality().equals(other.envs, _this.envs)&&const DeepCollectionEquality().equals(other.errors, _this.errors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DetailParserResult;
  return Object.hashAll([runtimeType,_this.title,_this.subtitle,_this.language,_this.imageCount,_this.uploadTime,_this.countPrePage,_this.pageCount,_this.description,_this.star,const DeepCollectionEquality().hash(_this.previews),const DeepCollectionEquality().hash(_this.groups),_this.coverImage,const DeepCollectionEquality().hash(_this.badges),const DeepCollectionEquality().hash(_this.tags),const DeepCollectionEquality().hash(_this.comments),_this.nextPage,_this.isSuccess,_this.failMessage,const DeepCollectionEquality().hash(_this.envs),const DeepCollectionEquality().hash(_this.errors)]);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as DetailParserResult;
  return 'DetailParserResult(title: ${_this.title}, subtitle: ${_this.subtitle}, language: ${_this.language}, imageCount: ${_this.imageCount}, uploadTime: ${_this.uploadTime}, countPrePage: ${_this.countPrePage}, pageCount: ${_this.pageCount}, description: ${_this.description}, star: ${_this.star}, previews: ${_this.previews}, groups: ${_this.groups}, coverImage: ${_this.coverImage}, badges: ${_this.badges}, tags: ${_this.tags}, comments: ${_this.comments}, nextPage: ${_this.nextPage}, isSuccess: ${_this.isSuccess}, failMessage: ${_this.failMessage}, envs: ${_this.envs}, errors: ${_this.errors})';
}


}

/// @nodoc
abstract mixin class $DetailParserResultCopyWith<$Res>  {
  factory $DetailParserResultCopyWith(DetailParserResult value, $Res Function(DetailParserResult) _then) = _$DetailParserResultCopyWithImpl;
@useResult
$Res call({
 StringResult? title, StringResult? subtitle, StringResult? language, int? imageCount, StringResult? uploadTime, int? countPrePage, int? pageCount, StringResult? description, double? star, List<DetailPreviewItem>? previews, List<DetailGroupItem> groups, ImageResult? coverImage, List<TagResult>? badges, List<TagResult>? tags, List<CommentResult>? comments, String? nextPage, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, List<ParserError> errors
});


$StringResultCopyWith<$Res>? get title;$StringResultCopyWith<$Res>? get subtitle;$StringResultCopyWith<$Res>? get language;$StringResultCopyWith<$Res>? get uploadTime;$StringResultCopyWith<$Res>? get description;$ImageResultCopyWith<$Res>? get coverImage;$StringResultCopyWith<$Res>? get failMessage;

}
/// @nodoc
class _$DetailParserResultCopyWithImpl<$Res>
    implements $DetailParserResultCopyWith<$Res> {
  _$DetailParserResultCopyWithImpl(this._self, this._then);

  final DetailParserResult _self;
  final $Res Function(DetailParserResult) _then;

/// Create a copy of DetailParserResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? subtitle = freezed,Object? language = freezed,Object? imageCount = freezed,Object? uploadTime = freezed,Object? countPrePage = freezed,Object? pageCount = freezed,Object? description = freezed,Object? star = freezed,Object? previews = freezed,Object? groups = null,Object? coverImage = freezed,Object? badges = freezed,Object? tags = freezed,Object? comments = freezed,Object? nextPage = freezed,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? errors = null,}) {
  return _then(DetailParserResult(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringResult?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as StringResult?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as StringResult?,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,uploadTime: freezed == uploadTime ? _self.uploadTime : uploadTime // ignore: cast_nullable_to_non_nullable
as StringResult?,countPrePage: freezed == countPrePage ? _self.countPrePage : countPrePage // ignore: cast_nullable_to_non_nullable
as int?,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as StringResult?,star: freezed == star ? _self.star : star // ignore: cast_nullable_to_non_nullable
as double?,previews: freezed == previews ? _self.previews : previews // ignore: cast_nullable_to_non_nullable
as List<DetailPreviewItem>?,groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<DetailGroupItem>,coverImage: freezed == coverImage ? _self.coverImage : coverImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,badges: freezed == badges ? _self.badges : badges // ignore: cast_nullable_to_non_nullable
as List<TagResult>?,tags: freezed == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<TagResult>?,comments: freezed == comments ? _self.comments : comments // ignore: cast_nullable_to_non_nullable
as List<CommentResult>?,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as String?,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self.envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParserError>,
  ));
}
/// Create a copy of DetailParserResult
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
}/// Create a copy of DetailParserResult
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
}/// Create a copy of DetailParserResult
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
}/// Create a copy of DetailParserResult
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
}/// Create a copy of DetailParserResult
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
}/// Create a copy of DetailParserResult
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
}/// Create a copy of DetailParserResult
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
}
}


/// Adds pattern-matching-related methods to [DetailParserResult].
extension DetailParserResultPatterns on DetailParserResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DetailParserResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DetailParserResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DetailParserResult value)  $default,){
final _that = this;
switch (_that) {
case _DetailParserResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DetailParserResult value)?  $default,){
final _that = this;
switch (_that) {
case _DetailParserResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StringResult? title,  StringResult? subtitle,  StringResult? language,  int? imageCount,  StringResult? uploadTime,  int? countPrePage,  int? pageCount,  StringResult? description,  double? star,  List<DetailPreviewItem>? previews,  List<DetailGroupItem> groups,  ImageResult? coverImage,  List<TagResult>? badges,  List<TagResult>? tags,  List<CommentResult>? comments,  String? nextPage,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  List<ParserError> errors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DetailParserResult() when $default != null:
return $default(_that.title,_that.subtitle,_that.language,_that.imageCount,_that.uploadTime,_that.countPrePage,_that.pageCount,_that.description,_that.star,_that.previews,_that.groups,_that.coverImage,_that.badges,_that.tags,_that.comments,_that.nextPage,_that.isSuccess,_that.failMessage,_that.envs,_that.errors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StringResult? title,  StringResult? subtitle,  StringResult? language,  int? imageCount,  StringResult? uploadTime,  int? countPrePage,  int? pageCount,  StringResult? description,  double? star,  List<DetailPreviewItem>? previews,  List<DetailGroupItem> groups,  ImageResult? coverImage,  List<TagResult>? badges,  List<TagResult>? tags,  List<CommentResult>? comments,  String? nextPage,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  List<ParserError> errors)  $default,) {final _that = this;
switch (_that) {
case _DetailParserResult():
return $default(_that.title,_that.subtitle,_that.language,_that.imageCount,_that.uploadTime,_that.countPrePage,_that.pageCount,_that.description,_that.star,_that.previews,_that.groups,_that.coverImage,_that.badges,_that.tags,_that.comments,_that.nextPage,_that.isSuccess,_that.failMessage,_that.envs,_that.errors);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StringResult? title,  StringResult? subtitle,  StringResult? language,  int? imageCount,  StringResult? uploadTime,  int? countPrePage,  int? pageCount,  StringResult? description,  double? star,  List<DetailPreviewItem>? previews,  List<DetailGroupItem> groups,  ImageResult? coverImage,  List<TagResult>? badges,  List<TagResult>? tags,  List<CommentResult>? comments,  String? nextPage,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  List<ParserError> errors)?  $default,) {final _that = this;
switch (_that) {
case _DetailParserResult() when $default != null:
return $default(_that.title,_that.subtitle,_that.language,_that.imageCount,_that.uploadTime,_that.countPrePage,_that.pageCount,_that.description,_that.star,_that.previews,_that.groups,_that.coverImage,_that.badges,_that.tags,_that.comments,_that.nextPage,_that.isSuccess,_that.failMessage,_that.envs,_that.errors);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _DetailParserResult with DiagnosticableTreeMixin implements DetailParserResult {
  const _DetailParserResult({this.title, this.subtitle, this.language, this.imageCount, this.uploadTime, this.countPrePage, this.pageCount, this.description, this.star,  List<DetailPreviewItem>? previews,  List<DetailGroupItem> groups = const <DetailGroupItem>[], this.coverImage,  List<TagResult>? badges,  List<TagResult>? tags,  List<CommentResult>? comments, this.nextPage, this.isSuccess, this.failMessage, required  List<EnvResult> envs, required  List<ParserError> errors}): _previews = previews,_groups = groups,_badges = badges,_tags = tags,_comments = comments,_envs = envs,_errors = errors;
  factory _DetailParserResult.fromJson(Map<String, dynamic> json) => _$DetailParserResultFromJson(json);

@override final  StringResult? title;
@override final  StringResult? subtitle;
@override final  StringResult? language;
@override final  int? imageCount;
@override final  StringResult? uploadTime;
@override final  int? countPrePage;
@override final  int? pageCount;
@override final  StringResult? description;
@override final  double? star;
 final  List<DetailPreviewItem>? _previews;
@override List<DetailPreviewItem>? get previews {
  final value = _previews;
  if (value == null) return null;
  if (_previews is EqualUnmodifiableListView) return _previews;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<DetailGroupItem> _groups;
@override@JsonKey() List<DetailGroupItem> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}

@override final  ImageResult? coverImage;
 final  List<TagResult>? _badges;
@override List<TagResult>? get badges {
  final value = _badges;
  if (value == null) return null;
  if (_badges is EqualUnmodifiableListView) return _badges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<TagResult>? _tags;
@override List<TagResult>? get tags {
  final value = _tags;
  if (value == null) return null;
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<CommentResult>? _comments;
@override List<CommentResult>? get comments {
  final value = _comments;
  if (value == null) return null;
  if (_comments is EqualUnmodifiableListView) return _comments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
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

 final  List<ParserError> _errors;
@override List<ParserError> get errors {
  if (_errors is EqualUnmodifiableListView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_errors);
}


/// Create a copy of DetailParserResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DetailParserResultCopyWith<_DetailParserResult> get copyWith => __$DetailParserResultCopyWithImpl<_DetailParserResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DetailParserResultToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'DetailParserResult'))
    ..add(DiagnosticsProperty('title', title))..add(DiagnosticsProperty('subtitle', subtitle))..add(DiagnosticsProperty('language', language))..add(DiagnosticsProperty('imageCount', imageCount))..add(DiagnosticsProperty('uploadTime', uploadTime))..add(DiagnosticsProperty('countPrePage', countPrePage))..add(DiagnosticsProperty('pageCount', pageCount))..add(DiagnosticsProperty('description', description))..add(DiagnosticsProperty('star', star))..add(DiagnosticsProperty('previews', previews))..add(DiagnosticsProperty('groups', groups))..add(DiagnosticsProperty('coverImage', coverImage))..add(DiagnosticsProperty('badges', badges))..add(DiagnosticsProperty('tags', tags))..add(DiagnosticsProperty('comments', comments))..add(DiagnosticsProperty('nextPage', nextPage))..add(DiagnosticsProperty('isSuccess', isSuccess))..add(DiagnosticsProperty('failMessage', failMessage))..add(DiagnosticsProperty('envs', envs))..add(DiagnosticsProperty('errors', errors));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DetailParserResult&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.language, language) || other.language == language)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.uploadTime, uploadTime) || other.uploadTime == uploadTime)&&(identical(other.countPrePage, countPrePage) || other.countPrePage == countPrePage)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount)&&(identical(other.description, description) || other.description == description)&&(identical(other.star, star) || other.star == star)&&const DeepCollectionEquality().equals(other.previews, _previews)&&const DeepCollectionEquality().equals(other.groups, _groups)&&(identical(other.coverImage, coverImage) || other.coverImage == coverImage)&&const DeepCollectionEquality().equals(other.badges, _badges)&&const DeepCollectionEquality().equals(other.tags, _tags)&&const DeepCollectionEquality().equals(other.comments, _comments)&&(identical(other.nextPage, nextPage) || other.nextPage == nextPage)&&(identical(other.isSuccess, isSuccess) || other.isSuccess == isSuccess)&&(identical(other.failMessage, failMessage) || other.failMessage == failMessage)&&const DeepCollectionEquality().equals(other.envs, _envs)&&const DeepCollectionEquality().equals(other.errors, _errors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,title,subtitle,language,imageCount,uploadTime,countPrePage,pageCount,description,star,const DeepCollectionEquality().hash(_previews),const DeepCollectionEquality().hash(_groups),coverImage,const DeepCollectionEquality().hash(_badges),const DeepCollectionEquality().hash(_tags),const DeepCollectionEquality().hash(_comments),nextPage,isSuccess,failMessage,const DeepCollectionEquality().hash(_envs),const DeepCollectionEquality().hash(_errors)]);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'DetailParserResult(title: $title, subtitle: $subtitle, language: $language, imageCount: $imageCount, uploadTime: $uploadTime, countPrePage: $countPrePage, pageCount: $pageCount, description: $description, star: $star, previews: $previews, groups: $groups, coverImage: $coverImage, badges: $badges, tags: $tags, comments: $comments, nextPage: $nextPage, isSuccess: $isSuccess, failMessage: $failMessage, envs: $envs, errors: $errors)';
}


}

/// @nodoc
abstract mixin class _$DetailParserResultCopyWith<$Res> implements $DetailParserResultCopyWith<$Res> {
  factory _$DetailParserResultCopyWith(_DetailParserResult value, $Res Function(_DetailParserResult) _then) = __$DetailParserResultCopyWithImpl;
@override @useResult
$Res call({
 StringResult? title, StringResult? subtitle, StringResult? language, int? imageCount, StringResult? uploadTime, int? countPrePage, int? pageCount, StringResult? description, double? star, List<DetailPreviewItem>? previews, List<DetailGroupItem> groups, ImageResult? coverImage, List<TagResult>? badges, List<TagResult>? tags, List<CommentResult>? comments, String? nextPage, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, List<ParserError> errors
});


@override $StringResultCopyWith<$Res>? get title;@override $StringResultCopyWith<$Res>? get subtitle;@override $StringResultCopyWith<$Res>? get language;@override $StringResultCopyWith<$Res>? get uploadTime;@override $StringResultCopyWith<$Res>? get description;@override $ImageResultCopyWith<$Res>? get coverImage;@override $StringResultCopyWith<$Res>? get failMessage;

}
/// @nodoc
class __$DetailParserResultCopyWithImpl<$Res>
    implements _$DetailParserResultCopyWith<$Res> {
  __$DetailParserResultCopyWithImpl(this._self, this._then);

  final _DetailParserResult _self;
  final $Res Function(_DetailParserResult) _then;

/// Create a copy of DetailParserResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? subtitle = freezed,Object? language = freezed,Object? imageCount = freezed,Object? uploadTime = freezed,Object? countPrePage = freezed,Object? pageCount = freezed,Object? description = freezed,Object? star = freezed,Object? previews = freezed,Object? groups = null,Object? coverImage = freezed,Object? badges = freezed,Object? tags = freezed,Object? comments = freezed,Object? nextPage = freezed,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? errors = null,}) {
  return _then(_DetailParserResult(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringResult?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as StringResult?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as StringResult?,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,uploadTime: freezed == uploadTime ? _self.uploadTime : uploadTime // ignore: cast_nullable_to_non_nullable
as StringResult?,countPrePage: freezed == countPrePage ? _self.countPrePage : countPrePage // ignore: cast_nullable_to_non_nullable
as int?,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as StringResult?,star: freezed == star ? _self.star : star // ignore: cast_nullable_to_non_nullable
as double?,previews: freezed == previews ? _self._previews : previews // ignore: cast_nullable_to_non_nullable
as List<DetailPreviewItem>?,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<DetailGroupItem>,coverImage: freezed == coverImage ? _self.coverImage : coverImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,badges: freezed == badges ? _self._badges : badges // ignore: cast_nullable_to_non_nullable
as List<TagResult>?,tags: freezed == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<TagResult>?,comments: freezed == comments ? _self._comments : comments // ignore: cast_nullable_to_non_nullable
as List<CommentResult>?,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as String?,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self._envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParserError>,
  ));
}

/// Create a copy of DetailParserResult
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
}/// Create a copy of DetailParserResult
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
}/// Create a copy of DetailParserResult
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
}/// Create a copy of DetailParserResult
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
}/// Create a copy of DetailParserResult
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
}/// Create a copy of DetailParserResult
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
}/// Create a copy of DetailParserResult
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
}
}


/// @nodoc
mixin _$AutoCompleteResultItem implements DiagnosticableTreeMixin {

 String? get title; String? get subtitle; String? get complete;
/// Create a copy of AutoCompleteResultItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutoCompleteResultItemCopyWith<AutoCompleteResultItem> get copyWith => _$AutoCompleteResultItemCopyWithImpl<AutoCompleteResultItem>(this as AutoCompleteResultItem, _$identity);

  /// Serializes this AutoCompleteResultItem to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as AutoCompleteResultItem;
  properties
    ..add(DiagnosticsProperty('type', 'AutoCompleteResultItem'))
    ..add(DiagnosticsProperty('title', _this.title))..add(DiagnosticsProperty('subtitle', _this.subtitle))..add(DiagnosticsProperty('complete', _this.complete));
}

@override
bool operator ==(Object other) {
  final _this = this as AutoCompleteResultItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutoCompleteResultItem&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.complete, _this.complete) || other.complete == _this.complete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AutoCompleteResultItem;
  return Object.hash(runtimeType,_this.title,_this.subtitle,_this.complete);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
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

@JsonSerializable(explicitToJson: true)
class _AutoCompleteResultItem with DiagnosticableTreeMixin implements AutoCompleteResultItem {
  const _AutoCompleteResultItem({this.title, this.subtitle, this.complete});
  factory _AutoCompleteResultItem.fromJson(Map<String, dynamic> json) => _$AutoCompleteResultItemFromJson(json);

@override final  String? title;
@override final  String? subtitle;
@override final  String? complete;

/// Create a copy of AutoCompleteResultItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutoCompleteResultItemCopyWith<_AutoCompleteResultItem> get copyWith => __$AutoCompleteResultItemCopyWithImpl<_AutoCompleteResultItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AutoCompleteResultItemToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'AutoCompleteResultItem'))
    ..add(DiagnosticsProperty('title', title))..add(DiagnosticsProperty('subtitle', subtitle))..add(DiagnosticsProperty('complete', complete));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutoCompleteResultItem&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.complete, complete) || other.complete == complete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,subtitle,complete);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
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
mixin _$AutoCompleteResult implements DiagnosticableTreeMixin {

 List<AutoCompleteResultItem>? get items; bool? get isSuccess; StringResult? get failMessage; List<EnvResult> get envs; List<ParserError> get errors;
/// Create a copy of AutoCompleteResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutoCompleteResultCopyWith<AutoCompleteResult> get copyWith => _$AutoCompleteResultCopyWithImpl<AutoCompleteResult>(this as AutoCompleteResult, _$identity);

  /// Serializes this AutoCompleteResult to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as AutoCompleteResult;
  properties
    ..add(DiagnosticsProperty('type', 'AutoCompleteResult'))
    ..add(DiagnosticsProperty('items', _this.items))..add(DiagnosticsProperty('isSuccess', _this.isSuccess))..add(DiagnosticsProperty('failMessage', _this.failMessage))..add(DiagnosticsProperty('envs', _this.envs))..add(DiagnosticsProperty('errors', _this.errors));
}

@override
bool operator ==(Object other) {
  final _this = this as AutoCompleteResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutoCompleteResult&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.isSuccess, _this.isSuccess) || other.isSuccess == _this.isSuccess)&&(identical(other.failMessage, _this.failMessage) || other.failMessage == _this.failMessage)&&const DeepCollectionEquality().equals(other.envs, _this.envs)&&const DeepCollectionEquality().equals(other.errors, _this.errors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AutoCompleteResult;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.isSuccess,_this.failMessage,const DeepCollectionEquality().hash(_this.envs),const DeepCollectionEquality().hash(_this.errors));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as AutoCompleteResult;
  return 'AutoCompleteResult(items: ${_this.items}, isSuccess: ${_this.isSuccess}, failMessage: ${_this.failMessage}, envs: ${_this.envs}, errors: ${_this.errors})';
}


}

/// @nodoc
abstract mixin class $AutoCompleteResultCopyWith<$Res>  {
  factory $AutoCompleteResultCopyWith(AutoCompleteResult value, $Res Function(AutoCompleteResult) _then) = _$AutoCompleteResultCopyWithImpl;
@useResult
$Res call({
 List<AutoCompleteResultItem>? items, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, List<ParserError> errors
});


$StringResultCopyWith<$Res>? get failMessage;

}
/// @nodoc
class _$AutoCompleteResultCopyWithImpl<$Res>
    implements $AutoCompleteResultCopyWith<$Res> {
  _$AutoCompleteResultCopyWithImpl(this._self, this._then);

  final AutoCompleteResult _self;
  final $Res Function(AutoCompleteResult) _then;

/// Create a copy of AutoCompleteResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = freezed,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? errors = null,}) {
  return _then(AutoCompleteResult(
items: freezed == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<AutoCompleteResultItem>?,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self.envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParserError>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AutoCompleteResultItem>? items,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  List<ParserError> errors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AutoCompleteResult() when $default != null:
return $default(_that.items,_that.isSuccess,_that.failMessage,_that.envs,_that.errors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AutoCompleteResultItem>? items,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  List<ParserError> errors)  $default,) {final _that = this;
switch (_that) {
case _AutoCompleteResult():
return $default(_that.items,_that.isSuccess,_that.failMessage,_that.envs,_that.errors);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AutoCompleteResultItem>? items,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  List<ParserError> errors)?  $default,) {final _that = this;
switch (_that) {
case _AutoCompleteResult() when $default != null:
return $default(_that.items,_that.isSuccess,_that.failMessage,_that.envs,_that.errors);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _AutoCompleteResult with DiagnosticableTreeMixin implements AutoCompleteResult {
  const _AutoCompleteResult({ List<AutoCompleteResultItem>? items, this.isSuccess, this.failMessage, required  List<EnvResult> envs, required  List<ParserError> errors}): _items = items,_envs = envs,_errors = errors;
  factory _AutoCompleteResult.fromJson(Map<String, dynamic> json) => _$AutoCompleteResultFromJson(json);

 final  List<AutoCompleteResultItem>? _items;
@override List<AutoCompleteResultItem>? get items {
  final value = _items;
  if (value == null) return null;
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  bool? isSuccess;
@override final  StringResult? failMessage;
 final  List<EnvResult> _envs;
@override List<EnvResult> get envs {
  if (_envs is EqualUnmodifiableListView) return _envs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_envs);
}

 final  List<ParserError> _errors;
@override List<ParserError> get errors {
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
Map<String, dynamic> toJson() {
  return _$AutoCompleteResultToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'AutoCompleteResult'))
    ..add(DiagnosticsProperty('items', items))..add(DiagnosticsProperty('isSuccess', isSuccess))..add(DiagnosticsProperty('failMessage', failMessage))..add(DiagnosticsProperty('envs', envs))..add(DiagnosticsProperty('errors', errors));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutoCompleteResult&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.isSuccess, isSuccess) || other.isSuccess == isSuccess)&&(identical(other.failMessage, failMessage) || other.failMessage == failMessage)&&const DeepCollectionEquality().equals(other.envs, _envs)&&const DeepCollectionEquality().equals(other.errors, _errors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),isSuccess,failMessage,const DeepCollectionEquality().hash(_envs),const DeepCollectionEquality().hash(_errors));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'AutoCompleteResult(items: $items, isSuccess: $isSuccess, failMessage: $failMessage, envs: $envs, errors: $errors)';
}


}

/// @nodoc
abstract mixin class _$AutoCompleteResultCopyWith<$Res> implements $AutoCompleteResultCopyWith<$Res> {
  factory _$AutoCompleteResultCopyWith(_AutoCompleteResult value, $Res Function(_AutoCompleteResult) _then) = __$AutoCompleteResultCopyWithImpl;
@override @useResult
$Res call({
 List<AutoCompleteResultItem>? items, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, List<ParserError> errors
});


@override $StringResultCopyWith<$Res>? get failMessage;

}
/// @nodoc
class __$AutoCompleteResultCopyWithImpl<$Res>
    implements _$AutoCompleteResultCopyWith<$Res> {
  __$AutoCompleteResultCopyWithImpl(this._self, this._then);

  final _AutoCompleteResult _self;
  final $Res Function(_AutoCompleteResult) _then;

/// Create a copy of AutoCompleteResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = freezed,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? errors = null,}) {
  return _then(_AutoCompleteResult(
items: freezed == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<AutoCompleteResultItem>?,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self._envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParserError>,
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
}
}


/// @nodoc
mixin _$ImageReaderResult implements DiagnosticableTreeMixin {

 ImageResult? get image; ImageResult? get largerImage; ImageResult? get rawImage; StringResult? get uploadTime; StringResult? get source; StringResult? get rating; double? get score; List<TagResult>? get badges; List<TagResult>? get tags; List<CommentResult>? get comments; bool? get isSuccess; StringResult? get failMessage; List<EnvResult> get envs; List<ParserError> get errors;
/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageReaderResultCopyWith<ImageReaderResult> get copyWith => _$ImageReaderResultCopyWithImpl<ImageReaderResult>(this as ImageReaderResult, _$identity);

  /// Serializes this ImageReaderResult to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as ImageReaderResult;
  properties
    ..add(DiagnosticsProperty('type', 'ImageReaderResult'))
    ..add(DiagnosticsProperty('image', _this.image))..add(DiagnosticsProperty('largerImage', _this.largerImage))..add(DiagnosticsProperty('rawImage', _this.rawImage))..add(DiagnosticsProperty('uploadTime', _this.uploadTime))..add(DiagnosticsProperty('source', _this.source))..add(DiagnosticsProperty('rating', _this.rating))..add(DiagnosticsProperty('score', _this.score))..add(DiagnosticsProperty('badges', _this.badges))..add(DiagnosticsProperty('tags', _this.tags))..add(DiagnosticsProperty('comments', _this.comments))..add(DiagnosticsProperty('isSuccess', _this.isSuccess))..add(DiagnosticsProperty('failMessage', _this.failMessage))..add(DiagnosticsProperty('envs', _this.envs))..add(DiagnosticsProperty('errors', _this.errors));
}

@override
bool operator ==(Object other) {
  final _this = this as ImageReaderResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageReaderResult&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.largerImage, _this.largerImage) || other.largerImage == _this.largerImage)&&(identical(other.rawImage, _this.rawImage) || other.rawImage == _this.rawImage)&&(identical(other.uploadTime, _this.uploadTime) || other.uploadTime == _this.uploadTime)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.score, _this.score) || other.score == _this.score)&&const DeepCollectionEquality().equals(other.badges, _this.badges)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&const DeepCollectionEquality().equals(other.comments, _this.comments)&&(identical(other.isSuccess, _this.isSuccess) || other.isSuccess == _this.isSuccess)&&(identical(other.failMessage, _this.failMessage) || other.failMessage == _this.failMessage)&&const DeepCollectionEquality().equals(other.envs, _this.envs)&&const DeepCollectionEquality().equals(other.errors, _this.errors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ImageReaderResult;
  return Object.hash(runtimeType,_this.image,_this.largerImage,_this.rawImage,_this.uploadTime,_this.source,_this.rating,_this.score,const DeepCollectionEquality().hash(_this.badges),const DeepCollectionEquality().hash(_this.tags),const DeepCollectionEquality().hash(_this.comments),_this.isSuccess,_this.failMessage,const DeepCollectionEquality().hash(_this.envs),const DeepCollectionEquality().hash(_this.errors));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as ImageReaderResult;
  return 'ImageReaderResult(image: ${_this.image}, largerImage: ${_this.largerImage}, rawImage: ${_this.rawImage}, uploadTime: ${_this.uploadTime}, source: ${_this.source}, rating: ${_this.rating}, score: ${_this.score}, badges: ${_this.badges}, tags: ${_this.tags}, comments: ${_this.comments}, isSuccess: ${_this.isSuccess}, failMessage: ${_this.failMessage}, envs: ${_this.envs}, errors: ${_this.errors})';
}


}

/// @nodoc
abstract mixin class $ImageReaderResultCopyWith<$Res>  {
  factory $ImageReaderResultCopyWith(ImageReaderResult value, $Res Function(ImageReaderResult) _then) = _$ImageReaderResultCopyWithImpl;
@useResult
$Res call({
 ImageResult? image, ImageResult? largerImage, ImageResult? rawImage, StringResult? uploadTime, StringResult? source, StringResult? rating, double? score, List<TagResult>? badges, List<TagResult>? tags, List<CommentResult>? comments, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, List<ParserError> errors
});


$ImageResultCopyWith<$Res>? get image;$ImageResultCopyWith<$Res>? get largerImage;$ImageResultCopyWith<$Res>? get rawImage;$StringResultCopyWith<$Res>? get uploadTime;$StringResultCopyWith<$Res>? get source;$StringResultCopyWith<$Res>? get rating;$StringResultCopyWith<$Res>? get failMessage;

}
/// @nodoc
class _$ImageReaderResultCopyWithImpl<$Res>
    implements $ImageReaderResultCopyWith<$Res> {
  _$ImageReaderResultCopyWithImpl(this._self, this._then);

  final ImageReaderResult _self;
  final $Res Function(ImageReaderResult) _then;

/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? image = freezed,Object? largerImage = freezed,Object? rawImage = freezed,Object? uploadTime = freezed,Object? source = freezed,Object? rating = freezed,Object? score = freezed,Object? badges = freezed,Object? tags = freezed,Object? comments = freezed,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? errors = null,}) {
  return _then(ImageReaderResult(
image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as ImageResult?,largerImage: freezed == largerImage ? _self.largerImage : largerImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,rawImage: freezed == rawImage ? _self.rawImage : rawImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,uploadTime: freezed == uploadTime ? _self.uploadTime : uploadTime // ignore: cast_nullable_to_non_nullable
as StringResult?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as StringResult?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as StringResult?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double?,badges: freezed == badges ? _self.badges : badges // ignore: cast_nullable_to_non_nullable
as List<TagResult>?,tags: freezed == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<TagResult>?,comments: freezed == comments ? _self.comments : comments // ignore: cast_nullable_to_non_nullable
as List<CommentResult>?,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self.envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParserError>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ImageResult? image,  ImageResult? largerImage,  ImageResult? rawImage,  StringResult? uploadTime,  StringResult? source,  StringResult? rating,  double? score,  List<TagResult>? badges,  List<TagResult>? tags,  List<CommentResult>? comments,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  List<ParserError> errors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageReaderResult() when $default != null:
return $default(_that.image,_that.largerImage,_that.rawImage,_that.uploadTime,_that.source,_that.rating,_that.score,_that.badges,_that.tags,_that.comments,_that.isSuccess,_that.failMessage,_that.envs,_that.errors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ImageResult? image,  ImageResult? largerImage,  ImageResult? rawImage,  StringResult? uploadTime,  StringResult? source,  StringResult? rating,  double? score,  List<TagResult>? badges,  List<TagResult>? tags,  List<CommentResult>? comments,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  List<ParserError> errors)  $default,) {final _that = this;
switch (_that) {
case _ImageReaderResult():
return $default(_that.image,_that.largerImage,_that.rawImage,_that.uploadTime,_that.source,_that.rating,_that.score,_that.badges,_that.tags,_that.comments,_that.isSuccess,_that.failMessage,_that.envs,_that.errors);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ImageResult? image,  ImageResult? largerImage,  ImageResult? rawImage,  StringResult? uploadTime,  StringResult? source,  StringResult? rating,  double? score,  List<TagResult>? badges,  List<TagResult>? tags,  List<CommentResult>? comments,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  List<ParserError> errors)?  $default,) {final _that = this;
switch (_that) {
case _ImageReaderResult() when $default != null:
return $default(_that.image,_that.largerImage,_that.rawImage,_that.uploadTime,_that.source,_that.rating,_that.score,_that.badges,_that.tags,_that.comments,_that.isSuccess,_that.failMessage,_that.envs,_that.errors);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ImageReaderResult with DiagnosticableTreeMixin implements ImageReaderResult {
  const _ImageReaderResult({this.image, this.largerImage, this.rawImage, this.uploadTime, this.source, this.rating, this.score,  List<TagResult>? badges,  List<TagResult>? tags,  List<CommentResult>? comments, this.isSuccess, this.failMessage, required  List<EnvResult> envs, required  List<ParserError> errors}): _badges = badges,_tags = tags,_comments = comments,_envs = envs,_errors = errors;
  factory _ImageReaderResult.fromJson(Map<String, dynamic> json) => _$ImageReaderResultFromJson(json);

@override final  ImageResult? image;
@override final  ImageResult? largerImage;
@override final  ImageResult? rawImage;
@override final  StringResult? uploadTime;
@override final  StringResult? source;
@override final  StringResult? rating;
@override final  double? score;
 final  List<TagResult>? _badges;
@override List<TagResult>? get badges {
  final value = _badges;
  if (value == null) return null;
  if (_badges is EqualUnmodifiableListView) return _badges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<TagResult>? _tags;
@override List<TagResult>? get tags {
  final value = _tags;
  if (value == null) return null;
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<CommentResult>? _comments;
@override List<CommentResult>? get comments {
  final value = _comments;
  if (value == null) return null;
  if (_comments is EqualUnmodifiableListView) return _comments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  bool? isSuccess;
@override final  StringResult? failMessage;
 final  List<EnvResult> _envs;
@override List<EnvResult> get envs {
  if (_envs is EqualUnmodifiableListView) return _envs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_envs);
}

 final  List<ParserError> _errors;
@override List<ParserError> get errors {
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
Map<String, dynamic> toJson() {
  return _$ImageReaderResultToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImageReaderResult'))
    ..add(DiagnosticsProperty('image', image))..add(DiagnosticsProperty('largerImage', largerImage))..add(DiagnosticsProperty('rawImage', rawImage))..add(DiagnosticsProperty('uploadTime', uploadTime))..add(DiagnosticsProperty('source', source))..add(DiagnosticsProperty('rating', rating))..add(DiagnosticsProperty('score', score))..add(DiagnosticsProperty('badges', badges))..add(DiagnosticsProperty('tags', tags))..add(DiagnosticsProperty('comments', comments))..add(DiagnosticsProperty('isSuccess', isSuccess))..add(DiagnosticsProperty('failMessage', failMessage))..add(DiagnosticsProperty('envs', envs))..add(DiagnosticsProperty('errors', errors));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageReaderResult&&(identical(other.image, image) || other.image == image)&&(identical(other.largerImage, largerImage) || other.largerImage == largerImage)&&(identical(other.rawImage, rawImage) || other.rawImage == rawImage)&&(identical(other.uploadTime, uploadTime) || other.uploadTime == uploadTime)&&(identical(other.source, source) || other.source == source)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.score, score) || other.score == score)&&const DeepCollectionEquality().equals(other.badges, _badges)&&const DeepCollectionEquality().equals(other.tags, _tags)&&const DeepCollectionEquality().equals(other.comments, _comments)&&(identical(other.isSuccess, isSuccess) || other.isSuccess == isSuccess)&&(identical(other.failMessage, failMessage) || other.failMessage == failMessage)&&const DeepCollectionEquality().equals(other.envs, _envs)&&const DeepCollectionEquality().equals(other.errors, _errors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,image,largerImage,rawImage,uploadTime,source,rating,score,const DeepCollectionEquality().hash(_badges),const DeepCollectionEquality().hash(_tags),const DeepCollectionEquality().hash(_comments),isSuccess,failMessage,const DeepCollectionEquality().hash(_envs),const DeepCollectionEquality().hash(_errors));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImageReaderResult(image: $image, largerImage: $largerImage, rawImage: $rawImage, uploadTime: $uploadTime, source: $source, rating: $rating, score: $score, badges: $badges, tags: $tags, comments: $comments, isSuccess: $isSuccess, failMessage: $failMessage, envs: $envs, errors: $errors)';
}


}

/// @nodoc
abstract mixin class _$ImageReaderResultCopyWith<$Res> implements $ImageReaderResultCopyWith<$Res> {
  factory _$ImageReaderResultCopyWith(_ImageReaderResult value, $Res Function(_ImageReaderResult) _then) = __$ImageReaderResultCopyWithImpl;
@override @useResult
$Res call({
 ImageResult? image, ImageResult? largerImage, ImageResult? rawImage, StringResult? uploadTime, StringResult? source, StringResult? rating, double? score, List<TagResult>? badges, List<TagResult>? tags, List<CommentResult>? comments, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, List<ParserError> errors
});


@override $ImageResultCopyWith<$Res>? get image;@override $ImageResultCopyWith<$Res>? get largerImage;@override $ImageResultCopyWith<$Res>? get rawImage;@override $StringResultCopyWith<$Res>? get uploadTime;@override $StringResultCopyWith<$Res>? get source;@override $StringResultCopyWith<$Res>? get rating;@override $StringResultCopyWith<$Res>? get failMessage;

}
/// @nodoc
class __$ImageReaderResultCopyWithImpl<$Res>
    implements _$ImageReaderResultCopyWith<$Res> {
  __$ImageReaderResultCopyWithImpl(this._self, this._then);

  final _ImageReaderResult _self;
  final $Res Function(_ImageReaderResult) _then;

/// Create a copy of ImageReaderResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? image = freezed,Object? largerImage = freezed,Object? rawImage = freezed,Object? uploadTime = freezed,Object? source = freezed,Object? rating = freezed,Object? score = freezed,Object? badges = freezed,Object? tags = freezed,Object? comments = freezed,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? errors = null,}) {
  return _then(_ImageReaderResult(
image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as ImageResult?,largerImage: freezed == largerImage ? _self.largerImage : largerImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,rawImage: freezed == rawImage ? _self.rawImage : rawImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,uploadTime: freezed == uploadTime ? _self.uploadTime : uploadTime // ignore: cast_nullable_to_non_nullable
as StringResult?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as StringResult?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as StringResult?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double?,badges: freezed == badges ? _self._badges : badges // ignore: cast_nullable_to_non_nullable
as List<TagResult>?,tags: freezed == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<TagResult>?,comments: freezed == comments ? _self._comments : comments // ignore: cast_nullable_to_non_nullable
as List<CommentResult>?,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self._envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParserError>,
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
}
}


/// @nodoc
mixin _$ListParserResultItem implements DiagnosticableTreeMixin {

 DocumentFragment? get parentData; StringResult? get title; StringResult? get subtitle; StringResult? get uploadTime; double? get star; int? get imageCount; ImageResult? get previewImage; List<TagResult>? get badges; List<TagResult>? get tags; String? get idCode; StringResult? get language; StringResult? get paper;
/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListParserResultItemCopyWith<ListParserResultItem> get copyWith => _$ListParserResultItemCopyWithImpl<ListParserResultItem>(this as ListParserResultItem, _$identity);

  /// Serializes this ListParserResultItem to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as ListParserResultItem;
  properties
    ..add(DiagnosticsProperty('type', 'ListParserResultItem'))
    ..add(DiagnosticsProperty('parentData', _this.parentData))..add(DiagnosticsProperty('title', _this.title))..add(DiagnosticsProperty('subtitle', _this.subtitle))..add(DiagnosticsProperty('uploadTime', _this.uploadTime))..add(DiagnosticsProperty('star', _this.star))..add(DiagnosticsProperty('imageCount', _this.imageCount))..add(DiagnosticsProperty('previewImage', _this.previewImage))..add(DiagnosticsProperty('badges', _this.badges))..add(DiagnosticsProperty('tags', _this.tags))..add(DiagnosticsProperty('idCode', _this.idCode))..add(DiagnosticsProperty('language', _this.language))..add(DiagnosticsProperty('paper', _this.paper));
}

@override
bool operator ==(Object other) {
  final _this = this as ListParserResultItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListParserResultItem&&(identical(other.parentData, _this.parentData) || other.parentData == _this.parentData)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.uploadTime, _this.uploadTime) || other.uploadTime == _this.uploadTime)&&(identical(other.star, _this.star) || other.star == _this.star)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.previewImage, _this.previewImage) || other.previewImage == _this.previewImage)&&const DeepCollectionEquality().equals(other.badges, _this.badges)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.idCode, _this.idCode) || other.idCode == _this.idCode)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.paper, _this.paper) || other.paper == _this.paper));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ListParserResultItem;
  return Object.hash(runtimeType,_this.parentData,_this.title,_this.subtitle,_this.uploadTime,_this.star,_this.imageCount,_this.previewImage,const DeepCollectionEquality().hash(_this.badges),const DeepCollectionEquality().hash(_this.tags),_this.idCode,_this.language,_this.paper);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as ListParserResultItem;
  return 'ListParserResultItem(parentData: ${_this.parentData}, title: ${_this.title}, subtitle: ${_this.subtitle}, uploadTime: ${_this.uploadTime}, star: ${_this.star}, imageCount: ${_this.imageCount}, previewImage: ${_this.previewImage}, badges: ${_this.badges}, tags: ${_this.tags}, idCode: ${_this.idCode}, language: ${_this.language}, paper: ${_this.paper})';
}


}

/// @nodoc
abstract mixin class $ListParserResultItemCopyWith<$Res>  {
  factory $ListParserResultItemCopyWith(ListParserResultItem value, $Res Function(ListParserResultItem) _then) = _$ListParserResultItemCopyWithImpl;
@useResult
$Res call({
 DocumentFragment? parentData, StringResult? title, StringResult? subtitle, StringResult? uploadTime, double? star, int? imageCount, ImageResult? previewImage, List<TagResult>? badges, List<TagResult>? tags, String? idCode, StringResult? language, StringResult? paper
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
@pragma('vm:prefer-inline') @override $Res call({Object? parentData = freezed,Object? title = freezed,Object? subtitle = freezed,Object? uploadTime = freezed,Object? star = freezed,Object? imageCount = freezed,Object? previewImage = freezed,Object? badges = freezed,Object? tags = freezed,Object? idCode = freezed,Object? language = freezed,Object? paper = freezed,}) {
  return _then(ListParserResultItem(
parentData: freezed == parentData ? _self.parentData : parentData // ignore: cast_nullable_to_non_nullable
as DocumentFragment?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringResult?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as StringResult?,uploadTime: freezed == uploadTime ? _self.uploadTime : uploadTime // ignore: cast_nullable_to_non_nullable
as StringResult?,star: freezed == star ? _self.star : star // ignore: cast_nullable_to_non_nullable
as double?,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,previewImage: freezed == previewImage ? _self.previewImage : previewImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,badges: freezed == badges ? _self.badges : badges // ignore: cast_nullable_to_non_nullable
as List<TagResult>?,tags: freezed == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<TagResult>?,idCode: freezed == idCode ? _self.idCode : idCode // ignore: cast_nullable_to_non_nullable
as String?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as StringResult?,paper: freezed == paper ? _self.paper : paper // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentFragment? parentData,  StringResult? title,  StringResult? subtitle,  StringResult? uploadTime,  double? star,  int? imageCount,  ImageResult? previewImage,  List<TagResult>? badges,  List<TagResult>? tags,  String? idCode,  StringResult? language,  StringResult? paper)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListParserResultItem() when $default != null:
return $default(_that.parentData,_that.title,_that.subtitle,_that.uploadTime,_that.star,_that.imageCount,_that.previewImage,_that.badges,_that.tags,_that.idCode,_that.language,_that.paper);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentFragment? parentData,  StringResult? title,  StringResult? subtitle,  StringResult? uploadTime,  double? star,  int? imageCount,  ImageResult? previewImage,  List<TagResult>? badges,  List<TagResult>? tags,  String? idCode,  StringResult? language,  StringResult? paper)  $default,) {final _that = this;
switch (_that) {
case _ListParserResultItem():
return $default(_that.parentData,_that.title,_that.subtitle,_that.uploadTime,_that.star,_that.imageCount,_that.previewImage,_that.badges,_that.tags,_that.idCode,_that.language,_that.paper);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentFragment? parentData,  StringResult? title,  StringResult? subtitle,  StringResult? uploadTime,  double? star,  int? imageCount,  ImageResult? previewImage,  List<TagResult>? badges,  List<TagResult>? tags,  String? idCode,  StringResult? language,  StringResult? paper)?  $default,) {final _that = this;
switch (_that) {
case _ListParserResultItem() when $default != null:
return $default(_that.parentData,_that.title,_that.subtitle,_that.uploadTime,_that.star,_that.imageCount,_that.previewImage,_that.badges,_that.tags,_that.idCode,_that.language,_that.paper);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ListParserResultItem with DiagnosticableTreeMixin implements ListParserResultItem {
  const _ListParserResultItem({this.parentData, this.title, this.subtitle, this.uploadTime, this.star, this.imageCount, this.previewImage,  List<TagResult>? badges,  List<TagResult>? tags, this.idCode, this.language, this.paper}): _badges = badges,_tags = tags;
  factory _ListParserResultItem.fromJson(Map<String, dynamic> json) => _$ListParserResultItemFromJson(json);

@override final  DocumentFragment? parentData;
@override final  StringResult? title;
@override final  StringResult? subtitle;
@override final  StringResult? uploadTime;
@override final  double? star;
@override final  int? imageCount;
@override final  ImageResult? previewImage;
 final  List<TagResult>? _badges;
@override List<TagResult>? get badges {
  final value = _badges;
  if (value == null) return null;
  if (_badges is EqualUnmodifiableListView) return _badges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<TagResult>? _tags;
@override List<TagResult>? get tags {
  final value = _tags;
  if (value == null) return null;
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? idCode;
@override final  StringResult? language;
@override final  StringResult? paper;

/// Create a copy of ListParserResultItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListParserResultItemCopyWith<_ListParserResultItem> get copyWith => __$ListParserResultItemCopyWithImpl<_ListParserResultItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListParserResultItemToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ListParserResultItem'))
    ..add(DiagnosticsProperty('parentData', parentData))..add(DiagnosticsProperty('title', title))..add(DiagnosticsProperty('subtitle', subtitle))..add(DiagnosticsProperty('uploadTime', uploadTime))..add(DiagnosticsProperty('star', star))..add(DiagnosticsProperty('imageCount', imageCount))..add(DiagnosticsProperty('previewImage', previewImage))..add(DiagnosticsProperty('badges', badges))..add(DiagnosticsProperty('tags', tags))..add(DiagnosticsProperty('idCode', idCode))..add(DiagnosticsProperty('language', language))..add(DiagnosticsProperty('paper', paper));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListParserResultItem&&(identical(other.parentData, parentData) || other.parentData == parentData)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.uploadTime, uploadTime) || other.uploadTime == uploadTime)&&(identical(other.star, star) || other.star == star)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.previewImage, previewImage) || other.previewImage == previewImage)&&const DeepCollectionEquality().equals(other.badges, _badges)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.idCode, idCode) || other.idCode == idCode)&&(identical(other.language, language) || other.language == language)&&(identical(other.paper, paper) || other.paper == paper));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,parentData,title,subtitle,uploadTime,star,imageCount,previewImage,const DeepCollectionEquality().hash(_badges),const DeepCollectionEquality().hash(_tags),idCode,language,paper);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ListParserResultItem(parentData: $parentData, title: $title, subtitle: $subtitle, uploadTime: $uploadTime, star: $star, imageCount: $imageCount, previewImage: $previewImage, badges: $badges, tags: $tags, idCode: $idCode, language: $language, paper: $paper)';
}


}

/// @nodoc
abstract mixin class _$ListParserResultItemCopyWith<$Res> implements $ListParserResultItemCopyWith<$Res> {
  factory _$ListParserResultItemCopyWith(_ListParserResultItem value, $Res Function(_ListParserResultItem) _then) = __$ListParserResultItemCopyWithImpl;
@override @useResult
$Res call({
 DocumentFragment? parentData, StringResult? title, StringResult? subtitle, StringResult? uploadTime, double? star, int? imageCount, ImageResult? previewImage, List<TagResult>? badges, List<TagResult>? tags, String? idCode, StringResult? language, StringResult? paper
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
@override @pragma('vm:prefer-inline') $Res call({Object? parentData = freezed,Object? title = freezed,Object? subtitle = freezed,Object? uploadTime = freezed,Object? star = freezed,Object? imageCount = freezed,Object? previewImage = freezed,Object? badges = freezed,Object? tags = freezed,Object? idCode = freezed,Object? language = freezed,Object? paper = freezed,}) {
  return _then(_ListParserResultItem(
parentData: freezed == parentData ? _self.parentData : parentData // ignore: cast_nullable_to_non_nullable
as DocumentFragment?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringResult?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as StringResult?,uploadTime: freezed == uploadTime ? _self.uploadTime : uploadTime // ignore: cast_nullable_to_non_nullable
as StringResult?,star: freezed == star ? _self.star : star // ignore: cast_nullable_to_non_nullable
as double?,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,previewImage: freezed == previewImage ? _self.previewImage : previewImage // ignore: cast_nullable_to_non_nullable
as ImageResult?,badges: freezed == badges ? _self._badges : badges // ignore: cast_nullable_to_non_nullable
as List<TagResult>?,tags: freezed == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<TagResult>?,idCode: freezed == idCode ? _self.idCode : idCode // ignore: cast_nullable_to_non_nullable
as String?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as StringResult?,paper: freezed == paper ? _self.paper : paper // ignore: cast_nullable_to_non_nullable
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
mixin _$ListParserResult implements DiagnosticableTreeMixin {

 List<ListParserResultItem>? get items; String? get nextPage; int? get pageCount; int? get totalCount; int? get countPerPage; bool? get isSuccess; StringResult? get failMessage; List<EnvResult> get envs; List<ParserError> get errors;
/// Create a copy of ListParserResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListParserResultCopyWith<ListParserResult> get copyWith => _$ListParserResultCopyWithImpl<ListParserResult>(this as ListParserResult, _$identity);

  /// Serializes this ListParserResult to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as ListParserResult;
  properties
    ..add(DiagnosticsProperty('type', 'ListParserResult'))
    ..add(DiagnosticsProperty('items', _this.items))..add(DiagnosticsProperty('nextPage', _this.nextPage))..add(DiagnosticsProperty('pageCount', _this.pageCount))..add(DiagnosticsProperty('totalCount', _this.totalCount))..add(DiagnosticsProperty('countPerPage', _this.countPerPage))..add(DiagnosticsProperty('isSuccess', _this.isSuccess))..add(DiagnosticsProperty('failMessage', _this.failMessage))..add(DiagnosticsProperty('envs', _this.envs))..add(DiagnosticsProperty('errors', _this.errors));
}

@override
bool operator ==(Object other) {
  final _this = this as ListParserResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListParserResult&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextPage, _this.nextPage) || other.nextPage == _this.nextPage)&&(identical(other.pageCount, _this.pageCount) || other.pageCount == _this.pageCount)&&(identical(other.totalCount, _this.totalCount) || other.totalCount == _this.totalCount)&&(identical(other.countPerPage, _this.countPerPage) || other.countPerPage == _this.countPerPage)&&(identical(other.isSuccess, _this.isSuccess) || other.isSuccess == _this.isSuccess)&&(identical(other.failMessage, _this.failMessage) || other.failMessage == _this.failMessage)&&const DeepCollectionEquality().equals(other.envs, _this.envs)&&const DeepCollectionEquality().equals(other.errors, _this.errors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ListParserResult;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.nextPage,_this.pageCount,_this.totalCount,_this.countPerPage,_this.isSuccess,_this.failMessage,const DeepCollectionEquality().hash(_this.envs),const DeepCollectionEquality().hash(_this.errors));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as ListParserResult;
  return 'ListParserResult(items: ${_this.items}, nextPage: ${_this.nextPage}, pageCount: ${_this.pageCount}, totalCount: ${_this.totalCount}, countPerPage: ${_this.countPerPage}, isSuccess: ${_this.isSuccess}, failMessage: ${_this.failMessage}, envs: ${_this.envs}, errors: ${_this.errors})';
}


}

/// @nodoc
abstract mixin class $ListParserResultCopyWith<$Res>  {
  factory $ListParserResultCopyWith(ListParserResult value, $Res Function(ListParserResult) _then) = _$ListParserResultCopyWithImpl;
@useResult
$Res call({
 List<ListParserResultItem>? items, String? nextPage, int? pageCount, int? totalCount, int? countPerPage, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, List<ParserError> errors
});


$StringResultCopyWith<$Res>? get failMessage;

}
/// @nodoc
class _$ListParserResultCopyWithImpl<$Res>
    implements $ListParserResultCopyWith<$Res> {
  _$ListParserResultCopyWithImpl(this._self, this._then);

  final ListParserResult _self;
  final $Res Function(ListParserResult) _then;

/// Create a copy of ListParserResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = freezed,Object? nextPage = freezed,Object? pageCount = freezed,Object? totalCount = freezed,Object? countPerPage = freezed,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? errors = null,}) {
  return _then(ListParserResult(
items: freezed == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ListParserResultItem>?,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as String?,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,totalCount: freezed == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int?,countPerPage: freezed == countPerPage ? _self.countPerPage : countPerPage // ignore: cast_nullable_to_non_nullable
as int?,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self.envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParserError>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ListParserResultItem>? items,  String? nextPage,  int? pageCount,  int? totalCount,  int? countPerPage,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  List<ParserError> errors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListParserResult() when $default != null:
return $default(_that.items,_that.nextPage,_that.pageCount,_that.totalCount,_that.countPerPage,_that.isSuccess,_that.failMessage,_that.envs,_that.errors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ListParserResultItem>? items,  String? nextPage,  int? pageCount,  int? totalCount,  int? countPerPage,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  List<ParserError> errors)  $default,) {final _that = this;
switch (_that) {
case _ListParserResult():
return $default(_that.items,_that.nextPage,_that.pageCount,_that.totalCount,_that.countPerPage,_that.isSuccess,_that.failMessage,_that.envs,_that.errors);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ListParserResultItem>? items,  String? nextPage,  int? pageCount,  int? totalCount,  int? countPerPage,  bool? isSuccess,  StringResult? failMessage,  List<EnvResult> envs,  List<ParserError> errors)?  $default,) {final _that = this;
switch (_that) {
case _ListParserResult() when $default != null:
return $default(_that.items,_that.nextPage,_that.pageCount,_that.totalCount,_that.countPerPage,_that.isSuccess,_that.failMessage,_that.envs,_that.errors);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ListParserResult with DiagnosticableTreeMixin implements ListParserResult {
  const _ListParserResult({ List<ListParserResultItem>? items, this.nextPage, this.pageCount, this.totalCount, this.countPerPage, this.isSuccess, this.failMessage, required  List<EnvResult> envs, required  List<ParserError> errors}): _items = items,_envs = envs,_errors = errors;
  factory _ListParserResult.fromJson(Map<String, dynamic> json) => _$ListParserResultFromJson(json);

 final  List<ListParserResultItem>? _items;
@override List<ListParserResultItem>? get items {
  final value = _items;
  if (value == null) return null;
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? nextPage;
@override final  int? pageCount;
@override final  int? totalCount;
@override final  int? countPerPage;
@override final  bool? isSuccess;
@override final  StringResult? failMessage;
 final  List<EnvResult> _envs;
@override List<EnvResult> get envs {
  if (_envs is EqualUnmodifiableListView) return _envs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_envs);
}

 final  List<ParserError> _errors;
@override List<ParserError> get errors {
  if (_errors is EqualUnmodifiableListView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_errors);
}


/// Create a copy of ListParserResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListParserResultCopyWith<_ListParserResult> get copyWith => __$ListParserResultCopyWithImpl<_ListParserResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListParserResultToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ListParserResult'))
    ..add(DiagnosticsProperty('items', items))..add(DiagnosticsProperty('nextPage', nextPage))..add(DiagnosticsProperty('pageCount', pageCount))..add(DiagnosticsProperty('totalCount', totalCount))..add(DiagnosticsProperty('countPerPage', countPerPage))..add(DiagnosticsProperty('isSuccess', isSuccess))..add(DiagnosticsProperty('failMessage', failMessage))..add(DiagnosticsProperty('envs', envs))..add(DiagnosticsProperty('errors', errors));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListParserResult&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextPage, nextPage) || other.nextPage == nextPage)&&(identical(other.pageCount, pageCount) || other.pageCount == pageCount)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.countPerPage, countPerPage) || other.countPerPage == countPerPage)&&(identical(other.isSuccess, isSuccess) || other.isSuccess == isSuccess)&&(identical(other.failMessage, failMessage) || other.failMessage == failMessage)&&const DeepCollectionEquality().equals(other.envs, _envs)&&const DeepCollectionEquality().equals(other.errors, _errors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextPage,pageCount,totalCount,countPerPage,isSuccess,failMessage,const DeepCollectionEquality().hash(_envs),const DeepCollectionEquality().hash(_errors));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ListParserResult(items: $items, nextPage: $nextPage, pageCount: $pageCount, totalCount: $totalCount, countPerPage: $countPerPage, isSuccess: $isSuccess, failMessage: $failMessage, envs: $envs, errors: $errors)';
}


}

/// @nodoc
abstract mixin class _$ListParserResultCopyWith<$Res> implements $ListParserResultCopyWith<$Res> {
  factory _$ListParserResultCopyWith(_ListParserResult value, $Res Function(_ListParserResult) _then) = __$ListParserResultCopyWithImpl;
@override @useResult
$Res call({
 List<ListParserResultItem>? items, String? nextPage, int? pageCount, int? totalCount, int? countPerPage, bool? isSuccess, StringResult? failMessage, List<EnvResult> envs, List<ParserError> errors
});


@override $StringResultCopyWith<$Res>? get failMessage;

}
/// @nodoc
class __$ListParserResultCopyWithImpl<$Res>
    implements _$ListParserResultCopyWith<$Res> {
  __$ListParserResultCopyWithImpl(this._self, this._then);

  final _ListParserResult _self;
  final $Res Function(_ListParserResult) _then;

/// Create a copy of ListParserResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = freezed,Object? nextPage = freezed,Object? pageCount = freezed,Object? totalCount = freezed,Object? countPerPage = freezed,Object? isSuccess = freezed,Object? failMessage = freezed,Object? envs = null,Object? errors = null,}) {
  return _then(_ListParserResult(
items: freezed == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ListParserResultItem>?,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as String?,pageCount: freezed == pageCount ? _self.pageCount : pageCount // ignore: cast_nullable_to_non_nullable
as int?,totalCount: freezed == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int?,countPerPage: freezed == countPerPage ? _self.countPerPage : countPerPage // ignore: cast_nullable_to_non_nullable
as int?,isSuccess: freezed == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool?,failMessage: freezed == failMessage ? _self.failMessage : failMessage // ignore: cast_nullable_to_non_nullable
as StringResult?,envs: null == envs ? _self._envs : envs // ignore: cast_nullable_to_non_nullable
as List<EnvResult>,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as List<ParserError>,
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
}
}

// dart format on
