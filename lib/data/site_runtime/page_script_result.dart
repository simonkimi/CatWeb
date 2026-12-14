import 'dart:convert';

import 'package:catweb/data/models/ffi/result/result.dart';

import 'runtime_contracts.dart';
import 'site_definition.dart';

const _documentStringResults = {
  'title',
  'subtitle',
  'language',
  'uploadTime',
  'description',
  'failMessage',
  'text',
  'category',
  'username',
  'content',
  'time',
  'score',
  'source',
  'rating',
  'paper',
};

const _autocompleteStringResults = {'failMessage'};

/// 页面脚本返回的业务数据和分页字段。
final class PageScriptData {
  const PageScriptData({
    required this.data,
    this.continuation,
    required this.itemCount,
    this.totalCount,
    this.countPerPage,
    this.pageCount,
    this.isLast,
  });

  final Object data;
  final String? continuation;
  final int itemCount;
  final int? totalCount;
  final int? countPerPage;
  final int? pageCount;
  final bool? isLast;
}

/// 把页面脚本的 JSON 收成对应页面模型。纯字符串的文本字段会收成 [StringResult]。
PageScriptData decodePageScript(EndpointKind kind, String jsonText) {
  final decoded = jsonDecode(jsonText);
  if (decoded is! Map) {
    throw const ParserException('页面脚本必须返回对象');
  }
  final keys = kind == EndpointKind.autocomplete
      ? _autocompleteStringResults
      : _documentStringResults;
  final coerced = _coerce(decoded, keys);
  if (coerced is! Map) {
    throw const ParserException('页面脚本必须返回对象');
  }
  final json = Map<String, dynamic>.from(coerced);
  json.putIfAbsent('envs', () => const <Object?>[]);
  json.putIfAbsent('errors', () => const <Object?>[]);
  switch (kind) {
    case EndpointKind.list:
      final result = ListParserResult.fromJson(json);
      _rejectFailure(result.isSuccess, result.failMessage);
      return PageScriptData(
        data: result,
        continuation: result.nextPage,
        itemCount: result.items?.length ?? 0,
        totalCount: result.totalCount,
        countPerPage: result.countPerPage,
        pageCount: result.pageCount,
      );
    case EndpointKind.gallery:
      final result = DetailParserResult.fromJson(json);
      _rejectFailure(result.isSuccess, result.failMessage);
      return PageScriptData(
        data: result,
        continuation: result.nextPage,
        itemCount: result.groups.isNotEmpty
            ? result.groups.length
            : result.previews?.length ?? 0,
        totalCount: result.imageCount,
        countPerPage: result.countPrePage,
        pageCount: result.pageCount,
      );
    case EndpointKind.reader:
      final result = ImageReaderResult.fromJson(json);
      _rejectFailure(result.isSuccess, result.failMessage);
      if (![
        result.image,
        result.largerImage,
        result.rawImage,
      ].any((image) => image?.url?.trim().isNotEmpty == true)) {
        throw ParserException('阅读页未解析到可用图片地址', result);
      }
      return PageScriptData(data: result, itemCount: 1, isLast: true);
    case EndpointKind.autocomplete:
      final result = AutoCompleteResult.fromJson(json);
      _rejectFailure(result.isSuccess, result.failMessage);
      return PageScriptData(
        data: result,
        itemCount: result.items?.length ?? 0,
        isLast: true,
      );
  }
}

Object? _coerce(Object? value, Set<String> stringResults) {
  switch (value) {
    case List values:
      return [for (final item in values) _coerce(item, stringResults)];
    case Map values:
      return {
        for (final entry in values.entries)
          entry.key.toString():
              entry.key == 'parentData' || entry.key == 'processingContext'
              ? entry.value
              : entry.value is String &&
                    stringResults.contains(entry.key.toString())
              ? {'rawValue': entry.value}
              : _coerce(entry.value, stringResults),
      };
    default:
      return value;
  }
}

void _rejectFailure(bool? success, StringResult? failure) {
  if (failure != null) {
    final message = failure.raw().trim();
    throw ParserException(
      message.isEmpty ? '页面返回失败标志' : message,
      null,
      failure,
    );
  }
  if (success == false) {
    throw const ParserException('未检测到请求成功标志');
  }
}
