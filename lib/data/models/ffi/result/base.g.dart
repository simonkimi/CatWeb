// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ImageResult _$ImageResultFromJson(Map<String, dynamic> json) => _ImageResult(
  url: json['url'] as String?,
  cacheKey: json['cacheKey'] as String?,
  transformerId: json['transformerId'] as String?,
  processingContext:
      json['processingContext'] as Map<String, dynamic>? ??
      const <String, Object?>{},
  width: (json['width'] as num?)?.toDouble(),
  height: (json['height'] as num?)?.toDouble(),
  x: (json['x'] as num?)?.toDouble(),
  y: (json['y'] as num?)?.toDouble(),
);

Map<String, dynamic> _$ImageResultToJson(_ImageResult instance) =>
    <String, dynamic>{
      'url': instance.url,
      'cacheKey': instance.cacheKey,
      'transformerId': instance.transformerId,
      'processingContext': instance.processingContext,
      'width': instance.width,
      'height': instance.height,
      'x': instance.x,
      'y': instance.y,
    };

_CommentResult _$CommentResultFromJson(Map<String, dynamic> json) =>
    _CommentResult(
      username: json['username'] == null
          ? null
          : StringResult.fromJson(json['username'] as Map<String, dynamic>),
      content: json['content'] == null
          ? null
          : StringResult.fromJson(json['content'] as Map<String, dynamic>),
      time: json['time'] == null
          ? null
          : StringResult.fromJson(json['time'] as Map<String, dynamic>),
      score: json['score'] == null
          ? null
          : StringResult.fromJson(json['score'] as Map<String, dynamic>),
      avatar: json['avatar'] == null
          ? null
          : ImageResult.fromJson(json['avatar'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CommentResultToJson(_CommentResult instance) =>
    <String, dynamic>{
      'username': instance.username?.toJson(),
      'content': instance.content?.toJson(),
      'time': instance.time?.toJson(),
      'score': instance.score?.toJson(),
      'avatar': instance.avatar?.toJson(),
    };

_TagResult _$TagResultFromJson(Map<String, dynamic> json) => _TagResult(
  text: json['text'] == null
      ? null
      : StringResult.fromJson(json['text'] as Map<String, dynamic>),
  color: json['color'] as String?,
  category: json['category'] == null
      ? null
      : StringResult.fromJson(json['category'] as Map<String, dynamic>),
);

Map<String, dynamic> _$TagResultToJson(_TagResult instance) =>
    <String, dynamic>{
      'text': instance.text?.toJson(),
      'color': instance.color,
      'category': instance.category?.toJson(),
    };

_EnvResult _$EnvResultFromJson(Map<String, dynamic> json) => _EnvResult(
  id: json['id'] as String?,
  lifetime: $enumDecodeNullable(_$VariableLifetimeEnumMap, json['lifetime']),
  value: json['value'] as String?,
);

Map<String, dynamic> _$EnvResultToJson(_EnvResult instance) =>
    <String, dynamic>{
      'id': instance.id,
      'lifetime': _$VariableLifetimeEnumMap[instance.lifetime],
      'value': instance.value,
    };

const _$VariableLifetimeEnumMap = {
  VariableLifetime.context: 'default',
  VariableLifetime.scope: 'scope',
  VariableLifetime.global: 'global',
};

_ParserError _$ParserErrorFromJson(Map<String, dynamic> json) => _ParserError(
  code: (json['code'] as num).toInt(),
  message: json['message'] as String,
);

Map<String, dynamic> _$ParserErrorToJson(_ParserError instance) =>
    <String, dynamic>{'code': instance.code, 'message': instance.message};
