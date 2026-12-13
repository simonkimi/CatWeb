// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PreviewItem _$PreviewItemFromJson(Map<String, dynamic> json) => _PreviewItem(
  previewImage: json['previewImage'] == null
      ? null
      : ImageResult.fromJson(json['previewImage'] as Map<String, dynamic>),
  target: json['target'] as String?,
  parentData: json['parentData'] == null
      ? null
      : DocumentFragment.fromJson(json['parentData'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PreviewItemToJson(_PreviewItem instance) =>
    <String, dynamic>{
      'previewImage': instance.previewImage?.toJson(),
      'target': instance.target,
      'parentData': instance.parentData?.toJson(),
    };

_DetailGroupItem _$DetailGroupItemFromJson(Map<String, dynamic> json) =>
    _DetailGroupItem(
      title: json['title'] == null
          ? null
          : StringResult.fromJson(json['title'] as Map<String, dynamic>),
      imageCount: (json['imageCount'] as num?)?.toInt(),
      previewImage: json['previewImage'] == null
          ? null
          : ImageResult.fromJson(json['previewImage'] as Map<String, dynamic>),
      target: json['target'] as String?,
      parentData: json['parentData'] == null
          ? null
          : DocumentFragment.fromJson(
              json['parentData'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$DetailGroupItemToJson(_DetailGroupItem instance) =>
    <String, dynamic>{
      'title': instance.title?.toJson(),
      'imageCount': instance.imageCount,
      'previewImage': instance.previewImage?.toJson(),
      'target': instance.target,
      'parentData': instance.parentData?.toJson(),
    };

_DetailParserResult _$DetailParserResultFromJson(Map<String, dynamic> json) =>
    _DetailParserResult(
      title: json['title'] == null
          ? null
          : StringResult.fromJson(json['title'] as Map<String, dynamic>),
      subtitle: json['subtitle'] == null
          ? null
          : StringResult.fromJson(json['subtitle'] as Map<String, dynamic>),
      language: json['language'] == null
          ? null
          : StringResult.fromJson(json['language'] as Map<String, dynamic>),
      imageCount: (json['imageCount'] as num?)?.toInt(),
      uploadTime: json['uploadTime'] == null
          ? null
          : StringResult.fromJson(json['uploadTime'] as Map<String, dynamic>),
      countPrePage: (json['countPrePage'] as num?)?.toInt(),
      pageCount: (json['pageCount'] as num?)?.toInt(),
      description: json['description'] == null
          ? null
          : StringResult.fromJson(json['description'] as Map<String, dynamic>),
      star: (json['star'] as num?)?.toDouble(),
      previews: (json['previews'] as List<dynamic>?)
          ?.map((e) => DetailPreviewItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      groups:
          (json['groups'] as List<dynamic>?)
              ?.map((e) => DetailGroupItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DetailGroupItem>[],
      coverImage: json['coverImage'] == null
          ? null
          : ImageResult.fromJson(json['coverImage'] as Map<String, dynamic>),
      badges: (json['badges'] as List<dynamic>?)
          ?.map((e) => TagResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      tags: (json['tags'] as List<dynamic>?)
          ?.map((e) => TagResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      comments: (json['comments'] as List<dynamic>?)
          ?.map((e) => CommentResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextPage: json['nextPage'] as String?,
      isSuccess: json['isSuccess'] as bool?,
      failMessage: json['failMessage'] == null
          ? null
          : StringResult.fromJson(json['failMessage'] as Map<String, dynamic>),
      envs: (json['envs'] as List<dynamic>)
          .map((e) => EnvResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      errors: (json['errors'] as List<dynamic>)
          .map((e) => ParserError.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$DetailParserResultToJson(_DetailParserResult instance) =>
    <String, dynamic>{
      'title': instance.title?.toJson(),
      'subtitle': instance.subtitle?.toJson(),
      'language': instance.language?.toJson(),
      'imageCount': instance.imageCount,
      'uploadTime': instance.uploadTime?.toJson(),
      'countPrePage': instance.countPrePage,
      'pageCount': instance.pageCount,
      'description': instance.description?.toJson(),
      'star': instance.star,
      'previews': instance.previews?.map((e) => e.toJson()).toList(),
      'groups': instance.groups.map((e) => e.toJson()).toList(),
      'coverImage': instance.coverImage?.toJson(),
      'badges': instance.badges?.map((e) => e.toJson()).toList(),
      'tags': instance.tags?.map((e) => e.toJson()).toList(),
      'comments': instance.comments?.map((e) => e.toJson()).toList(),
      'nextPage': instance.nextPage,
      'isSuccess': instance.isSuccess,
      'failMessage': instance.failMessage?.toJson(),
      'envs': instance.envs.map((e) => e.toJson()).toList(),
      'errors': instance.errors.map((e) => e.toJson()).toList(),
    };

_AutoCompleteResultItem _$AutoCompleteResultItemFromJson(
  Map<String, dynamic> json,
) => _AutoCompleteResultItem(
  title: json['title'] as String?,
  subtitle: json['subtitle'] as String?,
  complete: json['complete'] as String?,
);

Map<String, dynamic> _$AutoCompleteResultItemToJson(
  _AutoCompleteResultItem instance,
) => <String, dynamic>{
  'title': instance.title,
  'subtitle': instance.subtitle,
  'complete': instance.complete,
};

_AutoCompleteResult _$AutoCompleteResultFromJson(Map<String, dynamic> json) =>
    _AutoCompleteResult(
      items: (json['items'] as List<dynamic>?)
          ?.map(
            (e) => AutoCompleteResultItem.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      isSuccess: json['isSuccess'] as bool?,
      failMessage: json['failMessage'] == null
          ? null
          : StringResult.fromJson(json['failMessage'] as Map<String, dynamic>),
      envs: (json['envs'] as List<dynamic>)
          .map((e) => EnvResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      errors: (json['errors'] as List<dynamic>)
          .map((e) => ParserError.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AutoCompleteResultToJson(_AutoCompleteResult instance) =>
    <String, dynamic>{
      'items': instance.items?.map((e) => e.toJson()).toList(),
      'isSuccess': instance.isSuccess,
      'failMessage': instance.failMessage?.toJson(),
      'envs': instance.envs.map((e) => e.toJson()).toList(),
      'errors': instance.errors.map((e) => e.toJson()).toList(),
    };

_ImageReaderResult _$ImageReaderResultFromJson(Map<String, dynamic> json) =>
    _ImageReaderResult(
      image: json['image'] == null
          ? null
          : ImageResult.fromJson(json['image'] as Map<String, dynamic>),
      largerImage: json['largerImage'] == null
          ? null
          : ImageResult.fromJson(json['largerImage'] as Map<String, dynamic>),
      rawImage: json['rawImage'] == null
          ? null
          : ImageResult.fromJson(json['rawImage'] as Map<String, dynamic>),
      uploadTime: json['uploadTime'] == null
          ? null
          : StringResult.fromJson(json['uploadTime'] as Map<String, dynamic>),
      source: json['source'] == null
          ? null
          : StringResult.fromJson(json['source'] as Map<String, dynamic>),
      rating: json['rating'] == null
          ? null
          : StringResult.fromJson(json['rating'] as Map<String, dynamic>),
      score: (json['score'] as num?)?.toDouble(),
      badges: (json['badges'] as List<dynamic>?)
          ?.map((e) => TagResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      tags: (json['tags'] as List<dynamic>?)
          ?.map((e) => TagResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      comments: (json['comments'] as List<dynamic>?)
          ?.map((e) => CommentResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      isSuccess: json['isSuccess'] as bool?,
      failMessage: json['failMessage'] == null
          ? null
          : StringResult.fromJson(json['failMessage'] as Map<String, dynamic>),
      envs: (json['envs'] as List<dynamic>)
          .map((e) => EnvResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      errors: (json['errors'] as List<dynamic>)
          .map((e) => ParserError.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ImageReaderResultToJson(_ImageReaderResult instance) =>
    <String, dynamic>{
      'image': instance.image?.toJson(),
      'largerImage': instance.largerImage?.toJson(),
      'rawImage': instance.rawImage?.toJson(),
      'uploadTime': instance.uploadTime?.toJson(),
      'source': instance.source?.toJson(),
      'rating': instance.rating?.toJson(),
      'score': instance.score,
      'badges': instance.badges?.map((e) => e.toJson()).toList(),
      'tags': instance.tags?.map((e) => e.toJson()).toList(),
      'comments': instance.comments?.map((e) => e.toJson()).toList(),
      'isSuccess': instance.isSuccess,
      'failMessage': instance.failMessage?.toJson(),
      'envs': instance.envs.map((e) => e.toJson()).toList(),
      'errors': instance.errors.map((e) => e.toJson()).toList(),
    };

_ListParserResultItem _$ListParserResultItemFromJson(
  Map<String, dynamic> json,
) => _ListParserResultItem(
  parentData: json['parentData'] == null
      ? null
      : DocumentFragment.fromJson(json['parentData'] as Map<String, dynamic>),
  title: json['title'] == null
      ? null
      : StringResult.fromJson(json['title'] as Map<String, dynamic>),
  subtitle: json['subtitle'] == null
      ? null
      : StringResult.fromJson(json['subtitle'] as Map<String, dynamic>),
  uploadTime: json['uploadTime'] == null
      ? null
      : StringResult.fromJson(json['uploadTime'] as Map<String, dynamic>),
  star: (json['star'] as num?)?.toDouble(),
  imageCount: (json['imageCount'] as num?)?.toInt(),
  previewImage: json['previewImage'] == null
      ? null
      : ImageResult.fromJson(json['previewImage'] as Map<String, dynamic>),
  badges: (json['badges'] as List<dynamic>?)
      ?.map((e) => TagResult.fromJson(e as Map<String, dynamic>))
      .toList(),
  tags: (json['tags'] as List<dynamic>?)
      ?.map((e) => TagResult.fromJson(e as Map<String, dynamic>))
      .toList(),
  idCode: json['idCode'] as String?,
  language: json['language'] == null
      ? null
      : StringResult.fromJson(json['language'] as Map<String, dynamic>),
  paper: json['paper'] == null
      ? null
      : StringResult.fromJson(json['paper'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ListParserResultItemToJson(
  _ListParserResultItem instance,
) => <String, dynamic>{
  'parentData': instance.parentData?.toJson(),
  'title': instance.title?.toJson(),
  'subtitle': instance.subtitle?.toJson(),
  'uploadTime': instance.uploadTime?.toJson(),
  'star': instance.star,
  'imageCount': instance.imageCount,
  'previewImage': instance.previewImage?.toJson(),
  'badges': instance.badges?.map((e) => e.toJson()).toList(),
  'tags': instance.tags?.map((e) => e.toJson()).toList(),
  'idCode': instance.idCode,
  'language': instance.language?.toJson(),
  'paper': instance.paper?.toJson(),
};

_ListParserResult _$ListParserResultFromJson(Map<String, dynamic> json) =>
    _ListParserResult(
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => ListParserResultItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextPage: json['nextPage'] as String?,
      pageCount: (json['pageCount'] as num?)?.toInt(),
      totalCount: (json['totalCount'] as num?)?.toInt(),
      countPerPage: (json['countPerPage'] as num?)?.toInt(),
      isSuccess: json['isSuccess'] as bool?,
      failMessage: json['failMessage'] == null
          ? null
          : StringResult.fromJson(json['failMessage'] as Map<String, dynamic>),
      envs: (json['envs'] as List<dynamic>)
          .map((e) => EnvResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      errors: (json['errors'] as List<dynamic>)
          .map((e) => ParserError.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ListParserResultToJson(_ListParserResult instance) =>
    <String, dynamic>{
      'items': instance.items?.map((e) => e.toJson()).toList(),
      'nextPage': instance.nextPage,
      'pageCount': instance.pageCount,
      'totalCount': instance.totalCount,
      'countPerPage': instance.countPerPage,
      'isSuccess': instance.isSuccess,
      'failMessage': instance.failMessage?.toJson(),
      'envs': instance.envs.map((e) => e.toJson()).toList(),
      'errors': instance.errors.map((e) => e.toJson()).toList(),
    };
