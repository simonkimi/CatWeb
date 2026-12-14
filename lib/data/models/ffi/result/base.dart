import 'package:catweb/data/models/string_result.dart';
import 'package:catweb/data/site_runtime/site_definition.dart'
    show VariableLifetime;
export 'package:catweb/data/models/string_result.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';

part 'base.freezed.dart';

part 'base.g.dart';

@freezed
sealed class ImageResult with _$ImageResult {
  @JsonSerializable(explicitToJson: true)
  const factory ImageResult({
    String? url,
    String? cacheKey,
    String? transformerId,
    @Default(<String, Object?>{}) Map<String, Object?> processingContext,
    double? width,
    double? height,
    double? x,
    double? y,
  }) = _ImageResult;

  factory ImageResult.fromJson(Map<String, dynamic> json) =>
      _$ImageResultFromJson(json);
}

@freezed
sealed class CommentResult with _$CommentResult {
  @JsonSerializable(explicitToJson: true)
  const factory CommentResult({
    StringResult? username,
    StringResult? content,
    StringResult? time,
    StringResult? score,
    ImageResult? avatar,
  }) = _CommentResult;

  factory CommentResult.fromJson(Map<String, dynamic> json) =>
      _$CommentResultFromJson(json);
}

@freezed
sealed class TagResult with _$TagResult {
  @JsonSerializable(explicitToJson: true)
  const factory TagResult({
    StringResult? text,
    String? color,
    StringResult? category,
  }) = _TagResult;

  factory TagResult.fromJson(Map<String, dynamic> json) =>
      _$TagResultFromJson(json);
}

@freezed
sealed class EnvResult with _$EnvResult {
  @JsonSerializable(explicitToJson: true)
  const factory EnvResult({
    String? id,
    VariableLifetime? lifetime,
    String? value,
  }) = _EnvResult;

  factory EnvResult.fromJson(Map<String, dynamic> json) =>
      _$EnvResultFromJson(json);
}

@freezed
sealed class ParserError with _$ParserError {
  @JsonSerializable(explicitToJson: true)
  const factory ParserError({required int code, required String message}) =
      _ParserError;

  factory ParserError.fromJson(Map<String, dynamic> json) =>
      _$ParserErrorFromJson(json);
}
