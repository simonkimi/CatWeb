import 'dart:convert';
import 'dart:typed_data';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/load_failure.dart';
import 'package:catweb/data/models/string_result.dart';

import 'json_values.dart';
import 'site_definition.dart';
import 'variable_values.dart';

/// 单个页面或路由范围内的不可变变量上下文。
final class RequestContext {
  RequestContext([
    Map<String, Object?> variables = const {},
    this.parentData,
    Map<String, Object?> environment = const {},
  ]) : variables = normalizeVariables(variables),
       environment = normalizeEnvironment(environment);

  final Map<String, Object?> variables;
  final Map<String, Object?> environment;
  final DocumentFragment? parentData;

  /// 导航携带的原始 JSON 对象快照，供 `${parent:xxx}` 读取。
  /// HTML/XML 片段及非对象 JSON 没有可引用的对象属性。
  late final Map<String, Object?> parent = _decodeParent();

  Map<String, Object?> _decodeParent() {
    final data = parentData;
    if (data == null || data.format != DocumentFormat.json) return const {};
    final Object? value;
    try {
      value = jsonDecode(data.content);
    } on FormatException {
      throw const SiteRuntimeException('Parent data is not valid JSON');
    }
    return value is Map<String, Object?>
        ? freezeJsonMap(value, path: r'$.parent')
        : const {};
  }

  /// 合并局部补丁并返回新上下文；原对象不变。
  RequestContext apply(Map<String, Object?> patch) => RequestContext(
    {...variables, ...normalizeVariables(patch)},
    parentData,
    environment,
  );

  /// Derive the selected child's page identity without mutating the source page.
  RequestContext forItem(String? idCode, DocumentFragment? data) =>
      apply({'idCode': idCode}).withParentData(data);

  RequestContext applyEnvironment(EnvironmentPatch patch) =>
      RequestContext(variables, parentData, {
        for (final entry in environment.entries)
          if (!patch.keys.contains(entry.key)) entry.key: entry.value,
        ...patch.local,
      });

  RequestContext withParentData(DocumentFragment? data) =>
      RequestContext(variables, data, environment);
}

/// 解析器在成功后请求提交的环境更新。
///
/// [global] 写入站点持久环境，[local] 只传递给当前业务流程的后续请求。
final class EnvironmentPatch {
  EnvironmentPatch({
    Map<String, Object?> global = const {},
    Map<String, Object?> local = const {},
    Map<String, Object?> scope = const {},
  }) : global = normalizeEnvironment(global),
       local = normalizeEnvironment(local),
       scope = normalizeEnvironment(scope) {
    if (keys.length != global.length + local.length + scope.length) {
      throw ArgumentError('A variable patch must have one lifetime per key');
    }
  }

  final Map<String, Object?> global;
  final Map<String, Object?> local;

  final Map<String, Object?> scope;
  Set<String> get keys => {...global.keys, ...local.keys, ...scope.keys};
  bool get isEmpty => keys.isEmpty;
}

/// 站点全局环境的持久化接口。
abstract interface class EnvironmentStore {
  /// 最近一次写入后的内存快照，不等待仍在进行的持久化。
  Map<String, Object?> get current;

  /// 返回当前环境的不可变快照。
  Future<Map<String, Object?>> snapshot();

  /// 原子应用补丁；失败时不得静默吞掉持久化异常。
  Future<void> apply(
    Map<String, Object?> patch, {
    Set<String> remove = const {},
  });
}

/// 供测试和临时会话使用的内存环境存储。
final class InMemoryEnvironmentStore implements EnvironmentStore {
  InMemoryEnvironmentStore([Map<String, Object?> initial = const {}])
    : _values = Map<String, Object?>.of(normalizeEnvironment(initial));

  Map<String, Object?> _values;

  @override
  Map<String, Object?> get current =>
      Map<String, Object?>.unmodifiable(_values);

  @override
  Future<Map<String, Object?>> snapshot() async =>
      Map<String, Object?>.unmodifiable(_values);

  @override
  Future<void> apply(
    Map<String, Object?> patch, {
    Set<String> remove = const {},
  }) async {
    final frozen = normalizeEnvironment(patch);
    _values = {..._values}..removeWhere((key, _) => remove.contains(key));
    _values.addAll(frozen);
  }
}

/// 单次请求对 endpoint 默认缓存策略的覆盖指令。
enum CacheDirective { normal, refresh }

/// 解析完成后的结构化请求体。
sealed class ResolvedRequestBody {
  const ResolvedRequestBody();

  const factory ResolvedRequestBody.none() = NoResolvedRequestBody;
  const factory ResolvedRequestBody.json(Object? value) =
      JsonResolvedRequestBody;
  const factory ResolvedRequestBody.form(Map<String, Object?> fields) =
      FormResolvedRequestBody;
  const factory ResolvedRequestBody.text(String value) =
      TextResolvedRequestBody;
}

/// 无请求体。
final class NoResolvedRequestBody extends ResolvedRequestBody {
  const NoResolvedRequestBody();
}

/// JSON 请求体。
final class JsonResolvedRequestBody extends ResolvedRequestBody {
  const JsonResolvedRequestBody(this.value);
  final Object? value;
}

/// 表单请求体。
final class FormResolvedRequestBody extends ResolvedRequestBody {
  const FormResolvedRequestBody(this.fields);
  final Map<String, Object?> fields;
}

/// 纯文本请求体。
final class TextResolvedRequestBody extends ResolvedRequestBody {
  const TextResolvedRequestBody(this.value);
  final String value;
}

/// 已完成变量解析、可直接交给传输层的请求。
final class ResolvedRequest {
  final String? mirrorGroup;
  ResolvedRequest({
    this.mirrorGroup,
    required this.method,
    required this.uri,
    required Map<String, String> headers,
    required this.body,
    required this.cachePolicy,
    required this.cacheDirective,
    required this.canRetryAutomatically,
    this.processorContext,
    this.endpointId,
    this.source,
  }) : headers = Map<String, String>.unmodifiable(headers);

  final RequestMethod method;
  final Uri uri;
  final Map<String, String> headers;
  final ResolvedRequestBody body;
  final EndpointCachePolicy cachePolicy;
  final CacheDirective cacheDirective;
  final bool canRetryAutomatically;
  final String? endpointId;
  final String? source;
  final ProcessorRequestContext? processorContext;
}

/// 与具体 HTTP 客户端无关的原始响应。
final class RawResponse {
  RawResponse({
    required this.statusCode,
    required Uint8List body,
    Map<String, List<String>> headers = const {},
  }) : body = Uint8List.fromList(body),
       headers = Map<String, List<String>>.unmodifiable(
         headers.map(
           (key, value) => MapEntry(key, List<String>.unmodifiable(value)),
         ),
       );

  final int statusCode;
  final Uint8List body;
  final Map<String, List<String>> headers;

  /// 以 UTF-8 解码响应体；非法字节会被替换而不是抛错。
  String get bodyText => utf8.decode(body, allowMalformed: true);
}

/// 结构化 HTTP 传输接口。
abstract interface class HttpTransport {
  /// 发送 [request]，并传播 [cancellation]。
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  );
}

/// 解析器读取的请求时变量快照；overrides 为请求输入与分页变量的合并值。
final class ParserRuntimeContext {
  final Map<String, String> mirrors;
  ParserRuntimeContext withMirrors(Map<String, String> values) =>
      ParserRuntimeContext(
        mirrors: values,
        global: global,
        local: local,
        overrides: overrides,
        scope: scope,
        parent: parent,
        dark: dark,
      );
  ParserRuntimeContext({
    this.mirrors = const {},
    Map<String, Object?> global = const {},
    Map<String, Object?> local = const {},
    Map<String, Object?> overrides = const {},
    Map<String, Object?> scope = const {},
    Map<String, Object?> parent = const {},
    this.dark = false,
  }) : global = normalizeEnvironment(global),
       local = normalizeEnvironment(local),
       scope = normalizeEnvironment(scope),
       parent = freezeJsonMap(parent),
       overrides = normalizeVariables(overrides);

  final Map<String, Object?> global;
  final Map<String, Object?> local;
  final Map<String, Object?> overrides;
  final Map<String, Object?> scope;
  final Map<String, Object?> parent;

  /// 本次解析开始时界面是否为深色模式。脚本通过 `$isDark()` 读取。
  final bool dark;
}

/// One site cookie copied into a parse. `$fetch` does not write it back.
typedef ParserFetchCookie = ({
  String name,
  String value,
  String domain,
  String path,
  bool secure,
  bool hostOnly,
  bool expired,
});

/// Operation-local request processor writes are visible to parsing without committing them twice.
final class ProcessorRequestContext {
  ProcessorRequestContext({required this.runtime, required this.onCommit});

  ParserRuntimeContext runtime;
  final Future<void> Function(EnvironmentPatch patch) onCommit;
  EnvironmentPatch committed = EnvironmentPatch();

  Future<void> commit(EnvironmentPatch patch) async {
    await onCommit(patch);
    absorb(patch);
  }

  void absorb(EnvironmentPatch patch) {
    Map<String, Object?> merge(
      Map<String, Object?> old,
      Map<String, Object?> next,
    ) => {
      for (final entry in old.entries)
        if (!patch.keys.contains(entry.key)) entry.key: entry.value,
      ...next,
    };
    runtime = ParserRuntimeContext(
      global: merge(runtime.global, patch.global),
      scope: merge(runtime.scope, patch.scope),
      local: merge(runtime.local, patch.local),
      overrides: runtime.overrides,
      parent: runtime.parent,
      mirrors: runtime.mirrors,
      dark: runtime.dark,
    );
    committed = EnvironmentPatch(
      global: merge(committed.global, patch.global),
      scope: merge(committed.scope, patch.scope),
      local: merge(committed.local, patch.local),
    );
  }
}

const processorRequestContextKey = 'catweb.processorRequestContext';

typedef NamedResponse = ({
  DocumentFormat format,
  bool isRequired,
  RawResponse? response,
  String? error,
});

/// 传递给解析器的一次解析任务。
final class ParseJob<T> {
  const ParseJob({
    required this.endpoint,
    required this.parser,
    required this.response,
    this.runtime,
    required this.mainFormat,
    this.isFragment = false,
    this.additional = const {},
  });

  final DocumentFormat mainFormat;
  final bool isFragment;
  final Map<String, NamedResponse> additional;
  final EndpointRule endpoint;
  final ParserRule parser;
  final RawResponse response;
  final ParserRuntimeContext? runtime;
}

/// 一次页面脚本执行。脚本自己请求和解析，不经过外层 HTTP。
final class PageScriptJob<T> {
  const PageScriptJob({
    this.decodeResult,
    required this.endpoint,
    required this.source,
    this.runtime,
    this.pageUrl = '',
    this.cookies = const [],
    this.allowedDomain = '',
    this.networkOptions = const SiteOptions(),
    this.processorContext,
  });

  final EndpointRule endpoint;
  final String source;
  final ParserRuntimeContext? runtime;

  /// 动作等非分页脚本使用自己的返回协议。
  final T Function(String)? decodeResult;
  final String pageUrl;
  final List<ParserFetchCookie> cookies;

  /// Newline-separated exact hosts. Empty when safe mode is off, so `$fetch`
  /// may use any host.
  final String allowedDomain;
  final SiteOptions networkOptions;
  final ProcessorRequestContext? processorContext;
}

/// 解析器成功返回的业务数据、分页元数据和环境补丁。
final class ParsedPayload<T> {
  ParsedPayload({
    required this.data,
    this.continuation,
    this.totalCount,
    this.countPerPage,
    this.pageCount,
    this.isLast,
    this.itemCount,
    EnvironmentPatch? environment,
  }) : environment = environment ?? EnvironmentPatch();

  final T data;
  final String? continuation;
  final int? totalCount;
  final int? countPerPage;
  final int? pageCount;
  final bool? isLast;
  final int? itemCount;
  final EnvironmentPatch environment;
}

/// 可独立注入的页面解析引擎接口。
///
/// CSS、XPath、JSONPath 或 JS 等具体实现不属于加载核心。
abstract interface class ParserEngine {
  /// 根据 endpoint 和 parser 规则解析响应。
  Future<ParsedPayload<T>> parse<T>(
    ParseJob<T> job,
    CancellationScope cancellation,
  );

  /// 执行页面脚本并解码成该页的结果。
  Future<ParsedPayload<T>> runPage<T>(
    PageScriptJob<T> job,
    CancellationScope cancellation,
  );
}

/// 解析失败的基础异常。
class ParserException implements Exception, DisplayableError {
  const ParserException(this.message, [this.cause, this.result]);

  final StringResult? result;
  @override
  String get displayMessage {
    final text = result?.display();
    return text?.trim().isNotEmpty == true ? text! : message;
  }

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

/// 尚未注入具体解析引擎时抛出的明确异常。
final class ParserUnavailableException extends ParserException {
  const ParserUnavailableException() : super('No parser engine is registered');

  @override
  String toString() => message;
}

/// 环境读取或原子提交失败。
final class PersistenceException implements Exception {
  const PersistenceException(this.message, this.cause);

  final String message;
  final Object cause;

  @override
  String toString() => '$message: $cause';
}

/// 明确表示当前构建没有可用解析器的占位实现。
///
/// 它不会返回空数据，以免把配置缺失伪装成成功响应。
final class UnavailableParserEngine implements ParserEngine {
  const UnavailableParserEngine();

  @override
  Future<ParsedPayload<T>> parse<T>(
    ParseJob<T> job,
    CancellationScope cancellation,
  ) async {
    cancellation.throwIfCancelled();
    throw const ParserUnavailableException();
  }

  @override
  Future<ParsedPayload<T>> runPage<T>(
    PageScriptJob<T> job,
    CancellationScope cancellation,
  ) async {
    cancellation.throwIfCancelled();
    throw const ParserUnavailableException();
  }
}

/// 站点规则在执行阶段违反运行时约束。
final class SiteRuntimeException implements Exception {
  const SiteRuntimeException(this.message);
  final String message;

  @override
  String toString() => message;
}
