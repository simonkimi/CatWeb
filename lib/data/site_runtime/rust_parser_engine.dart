import 'dart:convert';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/models/ffi/result/base.dart' as model;
import 'package:catweb/data/models/ffi/result/result.dart' as model;
import 'package:catweb/data/models/string_result.dart';
import 'package:catweb/src/rust/api/dictionary.dart' as native_dictionary;
import 'package:catweb/src/rust/api/parser.dart' as native_parser;
import 'package:catweb/src/rust/errors.dart' as native_error;
import 'package:catweb/src/rust/models/result.dart' as native_result;
import 'package:catweb/src/rust/models/runtime.dart' as native_runtime;
import 'package:catweb/src/rust/models/selector.dart' as native;
import 'package:catweb/src/rust/models/string_result.dart' as native_value;
import 'package:flutter/foundation.dart';

import 'page_script_result.dart';
import 'runtime_contracts.dart';
import 'site_definition.dart';

typedef NativeListParser = Future<native_result.ListParserResult> Function({
  required native.ParseDocuments documents,
  required native.ParserConfig config,
  native_runtime.ParserRuntimeContext? runtime,
  native_dictionary.Dictionary? dictionary,
});

typedef NativeGalleryParser =
    Future<native_result.GalleryParserResult> Function({
      required native.ParseDocuments documents,
      required native.ParserConfig config,
      native_runtime.ParserRuntimeContext? runtime,
      native_dictionary.Dictionary? dictionary,
    });

typedef NativeReaderParser = Future<native_result.ImageReaderResult> Function({
  required native.ParseDocuments documents,
  required native.ParserConfig config,
  native_runtime.ParserRuntimeContext? runtime,
  native_dictionary.Dictionary? dictionary,
});

typedef NativeAutoCompleteParser =
    Future<native_result.AutoCompleteResult> Function({
      required native.ParseDocuments documents,
      required native.ParserConfig config,
      native_runtime.ParserRuntimeContext? runtime,
      native_dictionary.Dictionary? dictionary,
    });

typedef NativePageScript = Future<native_runtime.PageScriptOutput> Function({
  required String source,
  native_runtime.ParserRuntimeContext? runtime,
  native_dictionary.Dictionary? dictionary,
  native_runtime.ParserFetchContext? fetch,
});

typedef NativeProcessorPageScript =
    Future<native_runtime.PageScriptOutput> Function({
      required String source,
      native_runtime.ParserRuntimeContext? runtime,
      native_dictionary.Dictionary? dictionary,
      native_runtime.ParserFetchContext? fetch,
      required String optionsJson,
      required String endpointId,
      required Future<String> Function(native_runtime.ParserEnvironmentPatch)
      onRequestCommit,
    });

/// 将列表、画廊、阅读器及 HTML／XML／JSON 自动补全规则和结果适配到 Rust。
/// 解析失败保留诊断并返回空值；站点显式失败仍抛出 ParserException。
final class RustParserEngine implements ParserEngine {
  const RustParserEngine({
    this.dictionary,
    this.listParser = native_parser.parseList,
    this.galleryParser = native_parser.parseGallery,
    this.readerParser = native_parser.parseReader,
    this.autoCompleteParser = native_parser.parseAutoComplete,
    this.pageScript = native_parser.runPageScript,
    this.processorPageScript = native_parser.runPageScriptWithProcessors,
  });

  final native_dictionary.Dictionary? dictionary;

  final NativeListParser listParser;
  final NativeGalleryParser galleryParser;
  final NativeReaderParser readerParser;
  final NativeAutoCompleteParser autoCompleteParser;
  final NativePageScript pageScript;
  final NativeProcessorPageScript processorPageScript;

  @override
  Future<ParsedPayload<T>> parse<T>(
    ParseJob<T> job,
    CancellationScope cancellation,
  ) async {
    cancellation.throwIfCancelled();
    if (job.endpoint.kind != job.parser.kind) {
      throw const SiteRuntimeException('Endpoint and parser kinds must match');
    }
    final config = _config(job.parser.config, job.mainFormat);
    final runtime =
        (toNativeRuntime(job.runtime) ??
                native_runtime.ParserRuntimeContext(
                  mirrors: const {},
                  isFragment: false,
                  dark: false,
                  parentJson: '{}',
                  scope: const {},
                  global: const {},
                  local: const {},
                  overrides: const {},
                ))
            .copyWith(isFragment: job.isFragment);
    final documents = native.ParseDocuments(
      main: native.DocumentFragment(
        format: config.format,
        content: job.response.bodyText,
      ),
      additional: job.additional.map(
        (name, doc) => MapEntry(
          name,
          native.NamedDocument(
            format: native.DocumentFormat.values.byName(doc.format.name),
            isRequired: doc.isRequired,
            content: doc.response?.bodyText,
            error: doc.error,
          ),
        ),
      ),
    );
    final bytes = job.response.body.length;
    final label = '${job.parser.kind.name}/${job.endpoint.id}';
    if (job.parser.kind == EndpointKind.autocomplete) {
      final result = await _invoke(
        () => autoCompleteParser(
          documents: documents,
          config: config,
          runtime: runtime,
          dictionary: dictionary,
        ),
        cancellation,
        label: label,
        bytes: bytes,
      );
      _validateResult(
        job.parser.config,
        result.isSuccess,
        result.failMessage,
        result.errors,
        result,
      );
      return _payload<T>(
        data: _autoCompleteResult(result),
        environment: result.environment,
        itemCount: result.items.length,
        isLast: true,
      );
    }
    if (job.parser.kind == EndpointKind.reader) {
      final result = await _invoke(
        () => readerParser(
          documents: documents,
          config: config,
          runtime: runtime,
          dictionary: dictionary,
        ),
        cancellation,
        label: label,
        bytes: bytes,
      );
      _validateResult(
        job.parser.config,
        result.isSuccess,
        result.failMessage,
        result.errors,
        result,
      );
      return _payload<T>(
        data: _readerResult(result),
        environment: result.environment,
        itemCount: 1,
        isLast: true,
      );
    }
    if (job.parser.kind == EndpointKind.gallery) {
      final result = await _invoke(
        () => galleryParser(
          documents: documents,
          config: config,
          runtime: runtime,
          dictionary: dictionary,
        ),
        cancellation,
        label: label,
        bytes: bytes,
      );
      _validateResult(
        job.parser.config,
        result.isSuccess,
        result.failMessage,
        result.errors,
        result,
      );
      final grouped = _hasNodes(
        job.parser.config.selectors[ParserSelectorKey.group],
      );
      final thumbnails = _hasNodes(
        job.parser.config.selectors[ParserSelectorKey.thumbnail],
      );
      final collection = grouped ? 'group' : 'thumbnail';
      final itemCount = grouped ? result.groups.length : result.previews.length;
      final empty = grouped ? result.groups.isEmpty : result.previews.isEmpty;
      return _payload<T>(
        data: _galleryResult(result),
        environment: result.environment,
        continuation: result.nextPage,
        itemCount: itemCount,
        totalCount: grouped || !thumbnails ? null : result.imageCount,
        countPerPage: grouped || thumbnails ? result.countPerPage : null,
        pageCount: grouped || thumbnails ? result.pageCount : null,
        isLast:
            _failedCollection(result.errors, collection) ||
                empty ||
                !(grouped || thumbnails)
            ? true
            : null,
      );
    }
    final result = await _invoke(
      () => listParser(
        documents: documents,
        config: config,
        runtime: runtime,
        dictionary: dictionary,
      ),
      cancellation,
      label: label,
      bytes: bytes,
    );
    _validateResult(
      job.parser.config,
      result.isSuccess,
      result.failMessage,
      result.errors,
      result,
    );
    return _payload<T>(
      data: _listResult(result),
      environment: result.environment,
      continuation: result.nextPage,
      itemCount: result.items.length,
      totalCount: result.totalCount,
      countPerPage: result.countPerPage,
      pageCount: result.pageCount,
      isLast: _failedCollection(result.errors, 'item') || result.items.isEmpty
          ? true
          : null,
    );
  }

  @override
  Future<ParsedPayload<T>> runPage<T>(
    PageScriptJob<T> job,
    CancellationScope cancellation,
  ) async {
    cancellation.throwIfCancelled();
    final output = await _invoke(
      () =>
          !job.networkOptions.requestProcessor.enabled &&
              !job.networkOptions.responseProcessor.enabled &&
              job.networkOptions.headers.isEmpty &&
              job.networkOptions.cookies.isEmpty
          ? pageScript(
              source: job.source,
              runtime: toNativeRuntime(job.runtime),
              dictionary: dictionary,
              fetch: _fetchContext(job),
            )
          : processorPageScript(
              source: job.source,
              runtime: toNativeRuntime(job.runtime),
              dictionary: dictionary,
              fetch: _fetchContext(job),
              optionsJson: jsonEncode(job.networkOptions.toJson()),
              endpointId: job.endpoint.id,
              onRequestCommit: (nativePatch) async {
                try {
                  cancellation.throwIfCancelled();
                  final patch = fromNativeEnvironment(nativePatch);
                  if (patch.isEmpty) return '';
                  if (job.processorContext == null) {
                    throw const SiteRuntimeException(
                      'Missing request processor variable commit context',
                    );
                  }
                  await job.processorContext!.commit(patch);
                  return '';
                } catch (error) {
                  return error.toString();
                }
              },
            ),
      cancellation,
      label: 'script/${job.endpoint.id}',
      bytes: job.source.length,
    );
    if (job.decodeResult case final decode?) {
      return ParsedPayload<T>(
        data: decode(output.json),
        environment: fromNativeEnvironment(output.environment),
      );
    }
    final decoded = decodePageScript(job.endpoint.kind, output.json);
    return _payload<T>(
      data: decoded.data,
      environment: output.environment,
      continuation: decoded.continuation,
      itemCount: decoded.itemCount,
      totalCount: decoded.totalCount,
      countPerPage: decoded.countPerPage,
      pageCount: decoded.pageCount,
      isLast: decoded.isLast,
    );
  }
}

Future<R> _invoke<R>(
  Future<R> Function() parse,
  CancellationScope cancellation, {
  required String label,
  required int bytes,
}) async {
  final watch = Stopwatch()..start();
  try {
    final result = await parse();
    _logRust(label, bytes, watch.elapsedMilliseconds);
    cancellation.throwIfCancelled();
    return result;
  } on native_error.ParseError catch (error) {
    _logRust(label, bytes, watch.elapsedMilliseconds, error: error.message);
    cancellation.throwIfCancelled();
    throw ParserException(error.message, error);
  } catch (error) {
    _logRust(label, bytes, watch.elapsedMilliseconds, error: '$error');
    cancellation.throwIfCancelled();
    if (error is CancellationException) rethrow;
    debugPrint('Rust 解析失败: $error');
    throw ParserException('Rust 解析失败', error);
  }
}

void _logRust(String label, int bytes, int elapsedMs, {String? error}) {
  if (!kDebugMode) return;
  final suffix = error == null ? '' : ' failed';
  debugPrint('[load] rust ${elapsedMs}ms $label ${bytes}B$suffix');
}

void _validateResult(
  ParserConfig config,
  bool? success,
  native_value.StringResult? failure,
  List<native_error.ParseError> errors,
  Object source,
) {
  if (failure != null) {
    throw ParserException(
      failure.raw().trim().isEmpty ? '页面返回失败标志' : failure.raw(),
      source,
      failure.toModel(),
    );
  }
  if (errors.any(
    (error) =>
        error.message.startsWith('document:') ||
        error.message.startsWith('success:'),
  )) {
    return;
  }
  if (success == false ||
      (_hasRule(config.selectors[ParserSelectorKey.success]) &&
          success != true)) {
    throw ParserException('未检测到请求成功标志', source);
  }
}

bool _failedCollection(
  List<native_error.ParseError> errors,
  String collection,
) => errors.any(
  (error) =>
      error.message.startsWith('document:') ||
      error.message.startsWith('$collection:'),
);

bool _hasNodes(SelectorRule? rule) =>
    rule != null &&
    (rule.queryType == SelectorQueryType.self ||
        rule.selector.trim().isNotEmpty);

ParsedPayload<T> _payload<T>({
  required Object data,
  required native_runtime.ParserEnvironmentPatch environment,
  String? continuation,
  required int itemCount,
  int? totalCount,
  int? countPerPage,
  int? pageCount,
  bool? isLast,
}) {
  if (data is! T) {
    throw SiteRuntimeException('解析器返回 ${data.runtimeType}，调用方请求的是 $T');
  }
  return ParsedPayload<T>(
    data: data as T,
    continuation: continuation,
    itemCount: itemCount,
    totalCount: totalCount,
    countPerPage: countPerPage,
    pageCount: pageCount,
    isLast: isLast,
    environment: fromNativeEnvironment(environment),
  );
}

native_runtime.ParserFetchContext? _fetchContext<T>(PageScriptJob<T> job) {
  if (job.pageUrl.isEmpty && job.cookies.isEmpty && job.allowedDomain.isEmpty) {
    return null;
  }
  return native_runtime.ParserFetchContext(
    pageUrl: job.pageUrl,
    allowedDomain: job.allowedDomain,
    cookies: [
      for (final cookie in job.cookies)
        native_runtime.ParserCookie(
          name: cookie.name,
          value: cookie.value,
          domain: cookie.domain,
          path: cookie.path,
          secure: cookie.secure,
          hostOnly: cookie.hostOnly,
          expired: cookie.expired,
        ),
    ],
  );
}

native_runtime.ParserRuntimeContext? toNativeRuntime(
  ParserRuntimeContext? runtime,
) => runtime == null
    ? null
    : native_runtime.ParserRuntimeContext(
        isFragment: false,
        mirrors: runtime.mirrors,
        dark: runtime.dark,
        parentJson: jsonEncode(runtime.parent),
        scope: runtime.scope.map((key, value) => MapEntry(key, _scalar(value))),
        global: runtime.global.map(
          (key, value) => MapEntry(key, _scalar(value)),
        ),
        local: runtime.local.map((key, value) => MapEntry(key, _scalar(value))),
        overrides: runtime.overrides.map(
          (key, value) => MapEntry(key, _scalar(value)),
        ),
      );

native_runtime.ParserScalar _scalar(Object? value) => switch (value) {
  null => const native_runtime.ParserScalar.null_(),
  bool value => native_runtime.ParserScalar.boolean(value),
  int value => native_runtime.ParserScalar.integer(value),
  double value when value.isFinite => native_runtime.ParserScalar.number(value),
  String value => native_runtime.ParserScalar.string(value),
  _ => throw const SiteRuntimeException('解析器变量必须是 JSON 标量，数字必须有限'),
};

Object? fromNativeScalar(native_runtime.ParserScalar value) => switch (value) {
  native_runtime.ParserScalar_Null() => null,
  native_runtime.ParserScalar_Boolean(:final field0) => field0,
  native_runtime.ParserScalar_Integer(:final field0) => field0,
  native_runtime.ParserScalar_Number(:final field0) when field0.isFinite =>
    field0,
  native_runtime.ParserScalar_String(:final field0) => field0,
  _ => throw const SiteRuntimeException('解析器返回了非有限变量值'),
};

native.ParserConfig _config(ParserConfig config, DocumentFormat format) =>
    native.ParserConfig(
      imageTransforms: config.imageTransforms,
      postProcessScript: config.postProcessScript,
      format: native.DocumentFormat.values.byName(format.name),
      selectors: config.selectors.map(
        (key, value) => MapEntry(key, _rule(value)),
      ),
      extras: config.extras
          .map(
            (extra) => native.ExtraSelectorRule(
              id: extra.id,
              lifetime: native_runtime.VariableLifetime.values.byName(
                extra.lifetime.name,
              ),
              selector: _rule(extra.selector),
            ),
          )
          .toList(growable: false),
    );

native.SelectorRule _rule(SelectorRule rule) => native.SelectorRule(
  source: rule.source,
  selector: rule.selector,
  queryType: switch (rule.queryType) {
    SelectorQueryType.self => native.SelectorQueryType.this_,
    SelectorQueryType.css => native.SelectorQueryType.css,
    SelectorQueryType.xpath => native.SelectorQueryType.xpath,
    SelectorQueryType.jsonPath => native.SelectorQueryType.jsonPath,
  },
  function: switch (rule.function) {
    SelectorFunctionType.text => native.SelectorFunctionType.text,
    SelectorFunctionType.attribute => native.SelectorFunctionType.attribute,
    SelectorFunctionType.raw => native.SelectorFunctionType.raw,
  },
  parameter: rule.parameter,
  regex: rule.regex,
  replace: rule.replace,
  defaultValue: rule.defaultValue,
  script: switch (rule.script) {
    OutputSelectorScript() => const native.SelectorScript.output(),
    ReplaceSelectorScript(:final values) => native.SelectorScript.replace(
      values: values,
    ),
    JavaScriptSelectorScript(:final source) => native.SelectorScript.javaScript(
      source: source,
    ),
  },
);

bool _hasRule(SelectorRule? rule) =>
    rule != null &&
    (rule.selector.trim().isNotEmpty ||
        rule.queryType == SelectorQueryType.self ||
        rule.queryType == SelectorQueryType.jsonPath ||
        rule.function != SelectorFunctionType.text ||
        rule.parameter.isNotEmpty ||
        rule.regex.isNotEmpty ||
        rule.defaultValue.isNotEmpty ||
        rule.script is! OutputSelectorScript);

model.ListParserResult _listResult(native_result.ListParserResult result) =>
    model.ListParserResult(
      items: result.items
          .map(
            (item) => model.ListParserResultItem(
              parentData: _fragment(item.parentData),
              title: item.title?.toModel(),
              subtitle: item.subtitle?.toModel(),
              uploadTime: item.uploadTime?.toModel(),
              star: item.star,
              imageCount: item.imageCount,
              previewImage: _image(item.previewImage),
              badges: item.badges.map(_tag).toList(growable: false),
              tags: item.tags.map(_tag).toList(growable: false),
              language: item.language?.toModel(),
              idCode: item.idCode,
              paper: item.paper?.toModel(),
            ),
          )
          .toList(growable: false),
      nextPage: result.nextPage,
      pageCount: result.pageCount,
      totalCount: result.totalCount,
      countPerPage: result.countPerPage,
      isSuccess: result.isSuccess,
      failMessage: result.failMessage?.toModel(),
      envs: result.envs
          .map(
            (env) => model.EnvResult(
              id: env.id,
              lifetime: VariableLifetime.values.byName(env.lifetime.name),
              value: env.value,
            ),
          )
          .toList(growable: false),
      errors: result.errors
          .map(
            (error) =>
                model.ParserError(code: error.code, message: error.message),
          )
          .toList(growable: false),
    );

model.TagResult _tag(native_result.TagResult tag) => model.TagResult(
  text: tag.text?.toModel(),
  color: tag.color,
  category: tag.category?.toModel(),
);

model.CommentResult _comment(native_result.CommentResult comment) =>
    model.CommentResult(
      username: comment.username?.toModel(),
      content: comment.content?.toModel(),
      time: comment.time?.toModel(),
      score: comment.score?.toModel(),
      avatar: _image(comment.avatar),
    );

model.ImageReaderResult _readerResult(native_result.ImageReaderResult result) =>
    model.ImageReaderResult(
      image: _image(result.image),
      largerImage: _image(result.largerImage),
      rawImage: _image(result.rawImage),
      uploadTime: result.uploadTime?.toModel(),
      source: result.source?.toModel(),
      rating: result.rating?.toModel(),
      score: result.score,
      tags: result.tags.map(_tag).toList(growable: false),
      badges: result.badges.map(_tag).toList(growable: false),
      comments: result.comments.map(_comment).toList(growable: false),
      isSuccess: result.isSuccess,
      failMessage: result.failMessage?.toModel(),
      envs: result.envs
          .map(
            (env) => model.EnvResult(
              id: env.id,
              lifetime: VariableLifetime.values.byName(env.lifetime.name),
              value: env.value,
            ),
          )
          .toList(growable: false),
      errors: result.errors
          .map(
            (error) =>
                model.ParserError(code: error.code, message: error.message),
          )
          .toList(growable: false),
    );

model.ImageResult? _image(native_result.ImageResult? image) => image == null
    ? null
    : model.ImageResult(
        transformerId: image.transformerId,
        url: image.url,
        cacheKey: image.cacheKey,
        processingContext: image.processingContext == null
            ? const {}
            : (jsonDecode(image.processingContext!) as Map)
                  .cast<String, Object?>(),
        width: image.width,
        height: image.height,
        x: image.x,
        y: image.y,
      );

model.DetailParserResult _galleryResult(
  native_result.GalleryParserResult result,
) => model.DetailParserResult(
  title: result.title?.toModel(),
  subtitle: result.subtitle?.toModel(),
  language: result.language?.toModel(),
  imageCount: result.imageCount,
  pageCount: result.pageCount,
  countPrePage: result.countPerPage,
  uploadTime: result.uploadTime?.toModel(),
  description: result.description?.toModel(),
  star: result.star,
  coverImage: _image(result.coverImage),
  previews: result.previews
      .map(
        (preview) => model.DetailPreviewItem(
          previewImage: _image(preview.previewImage),
          target: preview.target,
          parentData: _fragment(preview.parentData),
        ),
      )
      .toList(growable: false),
  groups: result.groups
      .map(
        (group) => model.DetailGroupItem(
          title: group.title?.toModel(),
          imageCount: group.imageCount,
          previewImage: _image(group.previewImage),
          target: group.target,
          parentData: _fragment(group.parentData),
        ),
      )
      .toList(growable: false),
  tags: result.tags.map(_tag).toList(growable: false),
  badges: result.badges.map(_tag).toList(growable: false),
  comments: result.comments.map(_comment).toList(growable: false),
  nextPage: result.nextPage,
  isSuccess: result.isSuccess,
  failMessage: result.failMessage?.toModel(),
  envs: result.envs
      .map(
        (env) => model.EnvResult(
          id: env.id,
          lifetime: VariableLifetime.values.byName(env.lifetime.name),
          value: env.value,
        ),
      )
      .toList(growable: false),
  errors: result.errors
      .map(
        (error) => model.ParserError(code: error.code, message: error.message),
      )
      .toList(growable: false),
);

model.AutoCompleteResult _autoCompleteResult(
  native_result.AutoCompleteResult result,
) => model.AutoCompleteResult(
  items: result.items
      .map(
        (item) => model.AutoCompleteResultItem(
          title: item.title,
          subtitle: item.subtitle,
          complete: item.complete,
        ),
      )
      .toList(growable: false),
  isSuccess: result.isSuccess,
  failMessage: result.failMessage?.toModel(),
  envs: result.envs
      .map(
        (env) => model.EnvResult(
          id: env.id,
          lifetime: VariableLifetime.values.byName(env.lifetime.name),
          value: env.value,
        ),
      )
      .toList(growable: false),
  errors: result.errors
      .map(
        (error) => model.ParserError(code: error.code, message: error.message),
      )
      .toList(growable: false),
);

DocumentFragment? _fragment(native.DocumentFragment? fragment) =>
    fragment == null
    ? null
    : DocumentFragment(
        format: DocumentFormat.values.byName(fragment.format.name),
        content: fragment.content,
      );

EnvironmentPatch fromNativeEnvironment(
  native_runtime.ParserEnvironmentPatch environment,
) => EnvironmentPatch(
  global: environment.global.map(
    (key, value) => MapEntry(key, fromNativeScalar(value)),
  ),
  scope: environment.scope.map(
    (key, value) => MapEntry(key, fromNativeScalar(value)),
  ),
  local: environment.local.map(
    (key, value) => MapEntry(key, fromNativeScalar(value)),
  ),
);
