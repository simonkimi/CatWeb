export 'package:catweb/data/models/string_result.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:catweb/data/site_runtime/site_definition.dart'
    show DocumentFragment, $DocumentFragmentCopyWith;
import 'package:flutter/foundation.dart';

part 'result.freezed.dart';

part 'result.g.dart';

@freezed
sealed class DetailPreviewItem with _$DetailPreviewItem {
  @JsonSerializable(explicitToJson: true)
  const factory DetailPreviewItem({
    ImageResult? previewImage,
    String? target,
    DocumentFragment? parentData,
  }) = _PreviewItem;

  factory DetailPreviewItem.fromJson(Map<String, dynamic> json) =>
      _$DetailPreviewItemFromJson(json);
}

@freezed
sealed class DetailGroupItem with _$DetailGroupItem {
  @JsonSerializable(explicitToJson: true)
  const factory DetailGroupItem({
    StringResult? title,
    int? imageCount,
    ImageResult? previewImage,
    String? target,
    DocumentFragment? parentData,
  }) = _DetailGroupItem;

  factory DetailGroupItem.fromJson(Map<String, dynamic> json) =>
      _$DetailGroupItemFromJson(json);
}

@freezed
sealed class DetailParserResult with _$DetailParserResult {
  @JsonSerializable(explicitToJson: true)
  const factory DetailParserResult({
    StringResult? title,
    StringResult? subtitle,
    StringResult? language,
    int? imageCount,
    StringResult? uploadTime,
    int? countPrePage,
    int? pageCount,
    StringResult? description,
    double? star,
    List<DetailPreviewItem>? previews,
    @Default(<DetailGroupItem>[]) List<DetailGroupItem> groups,
    ImageResult? coverImage,
    List<TagResult>? badges,
    List<TagResult>? tags,
    List<CommentResult>? comments,
    String? nextPage,
    bool? isSuccess,
    StringResult? failMessage,
    required List<EnvResult> envs,
    required List<ParserError> errors,
  }) = _DetailParserResult;

  factory DetailParserResult.fromJson(Map<String, dynamic> json) =>
      _$DetailParserResultFromJson(json);
}

@freezed
sealed class AutoCompleteResultItem with _$AutoCompleteResultItem {
  @JsonSerializable(explicitToJson: true)
  const factory AutoCompleteResultItem({
    String? title,
    String? subtitle,
    String? complete,
  }) = _AutoCompleteResultItem;

  factory AutoCompleteResultItem.fromJson(Map<String, dynamic> json) =>
      _$AutoCompleteResultItemFromJson(json);
}

@freezed
sealed class AutoCompleteResult with _$AutoCompleteResult {
  @JsonSerializable(explicitToJson: true)
  const factory AutoCompleteResult({
    List<AutoCompleteResultItem>? items,
    bool? isSuccess,
    StringResult? failMessage,
    required List<EnvResult> envs,
    required List<ParserError> errors,
  }) = _AutoCompleteResult;

  factory AutoCompleteResult.fromJson(Map<String, dynamic> json) =>
      _$AutoCompleteResultFromJson(json);
}

@freezed
sealed class ImageReaderResult with _$ImageReaderResult {
  @JsonSerializable(explicitToJson: true)
  const factory ImageReaderResult({
    ImageResult? image,
    ImageResult? largerImage,
    ImageResult? rawImage,
    StringResult? uploadTime,
    StringResult? source,
    StringResult? rating,
    double? score,
    List<TagResult>? badges,
    List<TagResult>? tags,
    List<CommentResult>? comments,
    bool? isSuccess,
    StringResult? failMessage,
    required List<EnvResult> envs,
    required List<ParserError> errors,
  }) = _ImageReaderResult;

  factory ImageReaderResult.fromJson(Map<String, dynamic> json) =>
      _$ImageReaderResultFromJson(json);
}

@freezed
sealed class ListParserResultItem with _$ListParserResultItem {
  @JsonSerializable(explicitToJson: true)
  const factory ListParserResultItem({
    DocumentFragment? parentData,
    StringResult? title,
    StringResult? subtitle,
    StringResult? uploadTime,
    double? star,
    int? imageCount,
    ImageResult? previewImage,
    List<TagResult>? badges,
    List<TagResult>? tags,
    String? idCode,
    StringResult? language,
    StringResult? paper,
  }) = _ListParserResultItem;

  factory ListParserResultItem.fromJson(Map<String, dynamic> json) =>
      _$ListParserResultItemFromJson(json);
}

@freezed
sealed class ListParserResult with _$ListParserResult {
  @JsonSerializable(explicitToJson: true)
  const factory ListParserResult({
    List<ListParserResultItem>? items,
    String? nextPage,
    int? pageCount,
    int? totalCount,
    int? countPerPage,
    bool? isSuccess,
    StringResult? failMessage,
    required List<EnvResult> envs,
    required List<ParserError> errors,
  }) = _ListParserResult;

  factory ListParserResult.fromJson(Map<String, dynamic> json) =>
      _$ListParserResultFromJson(json);
}
