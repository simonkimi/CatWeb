import 'dart:convert';
import 'dart:typed_data';

import 'package:catweb/data/database/cookie_jar_storage.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/network/runtime/mirror_router.dart';

import 'active_request_hosts.dart';
import 'json_values.dart';
import 'mirror_rules.dart';
import 'request_resolver.dart';
import 'runtime_contracts.dart';
import 'site_compiler.dart';
import 'site_definition.dart';
import 'site_variable_store.dart';
import 'variable_values.dart';

part 'action_executor.dart';

/// 一次站点业务操作的不可变输入。
///
/// 无前缀输入的覆盖顺序为：[context] < [inputs] < 分页变量。
/// extra/js 使用独立环境，分别保留其生命周期。
final class SiteOperation<T> {
  SiteOperation({
    required this.endpointId,
    RequestContext? context,
    Map<String, Object?> inputs = const {},
    this.pageRequest,
    this.cacheDirective = CacheDirective.normal,
    this.knownCountPerPage,
    this.knownTotalCount,
    this.knownPageCount,
  }) : context = context ?? RequestContext(),
       inputs = freezeScalarMap(inputs, path: r'$.operation.inputs');

  final String endpointId;
  final RequestContext context;
  final Map<String, Object?> inputs;
  final PageRequest? pageRequest;
  final CacheDirective cacheDirective;

  /// 固定分页在首页学到的每页数量。后续页可以不再返回。
  final int? knownCountPerPage;

  /// 固定分页在首页学到的总张数。后续页可以不再返回。
  final int? knownTotalCount;

  /// 页码分页在首页学到的总页数。后续页可以不再返回。
  final int? knownPageCount;
}

/// 站点操作成功后的业务结果。
///
/// 除 [data] 外还携带更新后的局部上下文、原始响应和统一分页元数据。
final class ExecutionResult<T> {
  const ExecutionResult({
    required this.data,
    required this.context,
    required this.response,
    required this.isLast,
    this.nextCursor,
    this.totalCount,
    this.countPerPage,
    this.pageCount,
    this.itemCount,
  });

  final T data;
  final RequestContext context;
  final RawResponse response;
  final PageCursor? nextCursor;
  final int? totalCount;
  final int? countPerPage;
  final int? pageCount;
  final int? itemCount;
  final bool isLast;
}

/// 统一执行声明式站点操作的接口。
abstract interface class SiteExecutor {
  /// 当前会话已经编译的站点。
  CompiledSite get site;

  /// 执行 [operation] 并传播 [cancellation]。
  Future<ExecutionResult<T>> execute<T>(
    SiteOperation<T> operation,
    CancellationScope cancellation,
  );
}

bool parserUsesLightTheme() => false;

Set<String>? _safeModeHosts(CompiledSite site, bool safeMode) {
  if (!safeMode) return null;
  return site.trustedHosts;
}

/// [SiteExecutor] 的标准流水线实现。
///
/// 执行顺序为：读取环境、合并变量、解析请求、HTTP 传输、解析响应、校验分页元数据、
/// 提交站点共享环境并返回 context。请求或解析失败时不会提交环境补丁。
final class DefaultSiteExecutor implements SiteExecutor, ActionExecutor {
  DefaultSiteExecutor({
    required this.site,
    required this.transport,
    required this.parser,
    required this.environment,
    this.resolver = const RequestResolver(),
    this.isDark = parserUsesLightTheme,
    this.readCookies,
    this.safeMode = false,
    this.mirrors,
    SiteVariableStore? variables,
  }) : variables = variables ?? SiteVariableStore(environment);

  @override
  final CompiledSite site;
  final HttpTransport transport;
  final ParserEngine parser;
  final EnvironmentStore environment;
  final SiteVariableStore variables;
  final RequestResolver resolver;
  final bool Function() isDark;
  final Future<List<StoredFetchCookie>> Function()? readCookies;

  /// Captured when the site session is created.
  final bool safeMode;
  final MirrorRouter? mirrors;

  Future<ParserRuntimeContext> _scriptRuntime(
    ParserRuntimeContext runtime,
    CancellationScope cancellation, {
    ParserConfig? parser,
  }) async {
    if (site.defaultMirrors.isEmpty) return runtime;
    if (parser == null || parserUsesMirrors(parser)) {
      await mirrors?.waitAll(cancellation);
    }
    return runtime.withMirrors(mirrors?.snapshot() ?? site.defaultMirrors);
  }

  Future<ParsedPayload<T>> _runScript<T>(
    EndpointRule endpoint,
    String source,
    ProcessorRequestContext processorContext,
    CancellationScope cancellation, {
    T Function(String)? decode,
  }) async {
    final runtime = processorContext.runtime;
    final storedCookies = readCookies == null
        ? const <StoredFetchCookie>[]
        : await readCookies!();
    cancellation.throwIfCancelled();
    final scriptRuntime = await _scriptRuntime(runtime, cancellation);
    final options = site.definition.options;
    return parser.runPage<T>(
      PageScriptJob<T>(
        endpoint: endpoint,
        source: source,
        decodeResult: decode,
        runtime: scriptRuntime,
        networkOptions: options.mirrorGroups.isEmpty
            ? options
            : options.copyWith(
                headers: [
                  for (final h in options.headers)
                    h.copyWith(
                      value: expandMirrors(h.value, scriptRuntime.mirrors),
                    ),
                ],
              ),
        processorContext: processorContext,
        pageUrl: site.baseUri.toString(),
        allowedDomain: safeMode ? site.trustedHosts.join('\n') : '',
        cookies: [
          for (final cookie in storedCookies)
            (
              name: cookie.name,
              value: cookie.value,
              domain: cookie.domain,
              path: cookie.path,
              secure: cookie.secure,
              hostOnly: cookie.hostOnly,
              expired: cookie.expired,
            ),
        ],
      ),
      cancellation,
    );
  }

  @override
  Future<ActionResult> runAction(
    ActionRequest request,
    CancellationScope cancellation,
  ) => _executeAction(this, request, cancellation);

  @override
  Future<ExecutionResult<T>> execute<T>(
    SiteOperation<T> operation,
    CancellationScope cancellation,
  ) async {
    cancellation.throwIfCancelled();
    final endpoint = site.endpoint(operation.endpointId);
    final snapshot = await _environmentSnapshot();
    cancellation.throwIfCancelled();

    final page = _resolvePage(endpoint.pagination, operation.pageRequest);
    final defaults = normalizeVariables({
      ...operation.context.variables,
      ...normalizeVariables(operation.inputs),
      ...normalizeVariables(page.variables),
    });
    final named = <String, Object?>{
      ...snapshot.global,
      ...snapshot.scope,
      ...operation.context.environment,
    };
    final runtime = ParserRuntimeContext(
      global: snapshot.global,
      scope: snapshot.scope,
      local: operation.context.environment,
      overrides: defaults,
      parent: operation.context.parent,
      dark: isDark(),
    );
    final processorContext = ProcessorRequestContext(
      runtime: runtime,
      onCommit: (patch) => variables.commit(patch, cancellation),
    );
    final RawResponse response;
    final ParsedPayload<T> payload;
    switch (endpoint.source) {
      case FetchEndpointSource(:final parserId, :final main, :final additional):
        final parserRule = site.parser(parserId);
        final group = CancellationScope.linked([cancellation]);
        final allowedHosts = _safeModeHosts(site, safeMode);
        final first = switch (operation.pageRequest) {
          null ||
          InitialPageRequest() ||
          IndexedPageRequest(pageIndex: 0) => true,
          _ => false,
        };
        final documents = <String, NamedResponse>{};
        final contexts = <ProcessorRequestContext>[];
        late RawResponse primary;
        (Object, StackTrace)? failure;
        void fail(Object error, StackTrace trace) {
          failure ??= (error, trace);
          group.cancel(error);
        }
        Future<void> send(String name, AdditionalRequestRule? rule) async {
          void record(RawResponse? value, String? error) {
            if (rule != null) {
              documents[name] = (
                format: rule.format,
                isRequired: rule.isRequired,
                response: value,
                error: error,
              );
            }
          }

          if (!first && rule?.timing == RequestTiming.firstPageOnly) {
            record(null, null);
            return;
          }
          final context = ProcessorRequestContext(
            runtime: runtime,
            onCommit: (patch) async {
              group.throwIfCancelled();
              try {
                await variables.commit(patch, group);
              } catch (e, stack) {
                if (rule != null) {
                  fail(e, stack);
                }
                rethrow;
              }
            },
          );
          contexts.add(context);
          try {
            group.throwIfCancelled();
            final request = resolver.resolve(
              baseUri: site.baseUri,
              mirrors: site.defaultMirrors,
              endpointId: endpoint.id,
              source: name,
              request: rule?.request ?? main.request,
              cachePolicy: rule?.cachePolicy ?? main.cachePolicy,
              variables: defaults,
              environment: named,
              parent: operation.context.parent,
              overrideUri: rule == null ? page.overrideUri : null,
              cacheDirective: operation.cacheDirective,
              processorContext: context,
            );
            if (allowedHosts != null) {
              ensureActiveRequestHost(request.uri, allowedHosts);
            }
            final result = await transport.send(request, group);
            if (rule == null) {
              primary = result;
            } else {
              record(result, null);
            }
          } catch (e, stack) {
            if (group.isCancelled) return;
            if (e is Error || e is CancellationException || rule == null) {
              fail(e, stack);
            } else if (rule.isRequired) {
              fail(
                SiteRuntimeException(
                  'source[$name]: request failed (${e.runtimeType})',
                ),
                stack,
              );
            } else {
              record(null, 'request failed (${e.runtimeType})');
            }
          }
        }
        try {
          await Future.wait([
            send('main', null),
            for (final entry in additional.entries)
              send(entry.key.toLowerCase(), entry.value),
          ]);
          cancellation.throwIfCancelled();
          if (failure case (final error, final trace)) {
            Error.throwWithStackTrace(error, trace);
          }
        } finally {
          group.unlink();
        }
        response = primary;
        for (final context in contexts) {
          processorContext.absorb(context.committed);
        }
        payload = await parser.parse<T>(
          ParseJob<T>(
            endpoint: endpoint,
            parser: parserRule,
            mainFormat: main.format,
            additional: documents,
            response: response,
            runtime: await _scriptRuntime(
              processorContext.runtime,
              cancellation,
              parser: parserRule.config,
            ),
          ),
          cancellation,
        );
      case DirectImageEndpointSource():
        throw const SiteRuntimeException('直接使用条目图片需要阅读器条目上下文');
      case ParentEndpointSource(:final parserId):
        final rule = site.parser(parserId);
        final fragment = operation.context.parentData;
        response = RawResponse(
          statusCode: 200,
          body: Uint8List.fromList(utf8.encode(fragment?.content ?? '')),
        );
        payload = await parser.parse<T>(
          ParseJob<T>(
            endpoint: endpoint,
            parser: rule,
            response: response,
            runtime: await _scriptRuntime(
              runtime,
              cancellation,
              parser: rule.config,
            ),
            isFragment: true,
            mainFormat: fragment?.format ?? DocumentFormat.html,
          ),
          cancellation,
        );
      case ScriptEndpointSource(:final source):
        response = RawResponse(statusCode: 200, body: Uint8List(0));
        payload = await _runScript<T>(
          endpoint,
          source,
          processorContext,
          cancellation,
        );
    }
    cancellation.throwIfCancelled();
    final itemCount =
        payload.itemCount ??
        (payload.data is List<Object?>
            ? (payload.data as List<Object?>).length
            : null);
    final countPerPage = operation.knownCountPerPage ?? payload.countPerPage;
    final totalCount = operation.knownTotalCount ?? payload.totalCount;
    final pageCount = _resolvedPageCount(
      pageCount: operation.knownPageCount ?? payload.pageCount,
      totalCount: totalCount,
      countPerPage: countPerPage,
    );
    _validatePayload(
      endpoint.pagination,
      payload,
      itemCount,
      countPerPage: countPerPage,
      totalCount: totalCount,
      pageCount: pageCount,
    );
    final pagination = _resolveResultPagination(
      endpoint.pagination,
      page,
      payload,
      pageCount: pageCount,
    );
    await variables.commit(payload.environment, cancellation);
    return ExecutionResult<T>(
      data: payload.data,
      context: operation.context
          .apply(operation.inputs)
          .applyEnvironment(processorContext.committed)
          .applyEnvironment(payload.environment),
      response: response,
      nextCursor: pagination.nextCursor,
      totalCount: totalCount,
      countPerPage: countPerPage,
      pageCount: pageCount,
      itemCount: itemCount,
      isLast: pagination.isLast,
    );
  }

  Future<({Map<String, Object?> global, Map<String, Object?> scope})>
  _environmentSnapshot() async {
    try {
      return await variables.snapshot();
    } catch (error) {
      if (error is PersistenceException) rethrow;
      throw PersistenceException('Failed to read site variables', error);
    }
  }

  void _validatePayload<T>(
    PaginationRule rule,
    ParsedPayload<T> payload,
    int? itemCount, {
    required int? countPerPage,
    required int? totalCount,
    required int? pageCount,
  }) {
    if (itemCount != null && itemCount < 0) {
      throw const SiteRuntimeException('Parser returned a negative itemCount');
    }
    if (totalCount case final total?) {
      if (total < 0) {
        throw const SiteRuntimeException(
          'Parser returned a negative totalCount',
        );
      }
      if (itemCount != null && itemCount > total) {
        throw const SiteRuntimeException('Page itemCount exceeds totalCount');
      }
    }
    if (payload.isLast == true) return;
    switch (rule) {
      case NoPaginationRule():
        break;
      case VariablePaginationRule():
        if (pageCount == null || pageCount < 1) {
          throw const SiteRuntimeException(
            'Variable pagination requires a positive pageCount from the parser',
          );
        }
      case FixedPaginationRule():
        if (pageCount == null || pageCount < 1) {
          throw const SiteRuntimeException(
            'Fixed pagination requires a positive pageCount from the parser',
          );
        }
        if (countPerPage == null || countPerPage < 1) {
          throw const SiteRuntimeException(
            'Fixed pagination requires a positive countPerPage from the parser',
          );
        }
        if (totalCount == null) {
          throw const SiteRuntimeException(
            'Fixed pagination requires totalCount from the parser',
          );
        }
        if (itemCount == null) {
          throw const SiteRuntimeException(
            'Fixed pagination requires itemCount from the parser',
          );
        }
        if (itemCount > countPerPage) {
          throw const SiteRuntimeException(
            'Page itemCount exceeds countPerPage',
          );
        }
      case ContinuationPaginationRule():
        if (payload.isLast == false &&
            (payload.continuation == null || payload.continuation!.isEmpty)) {
          throw const SiteRuntimeException(
            'Parser marked the page as non-final without a continuation',
          );
        }
    }
  }

  _ResolvedPage _resolvePage(PaginationRule rule, PageRequest? request) {
    switch (rule) {
      case NoPaginationRule():
        if (request != null && request is! InitialPageRequest) {
          throw const SiteRuntimeException('Endpoint is not paginated');
        }
        return const _ResolvedPage();
      case FixedPaginationRule(:final variable, :final initial, :final step) ||
          VariablePaginationRule(:final variable, :final initial, :final step):
        final pageNumber = switch (request) {
          null || InitialPageRequest() => initial,
          NextPageRequest(cursor: NumberPageCursor(:final value)) => value,
          IndexedPageRequest(:final pageIndex) => initial + pageIndex * step,
          _ => throw const SiteRuntimeException(
            'Page-number endpoint requires a numeric cursor',
          ),
        };
        return _ResolvedPage(
          variables: {variable: pageNumber},
          pageNumber: pageNumber,
        );
      case ContinuationPaginationRule(:final target, :final variable):
        switch (request) {
          case null || InitialPageRequest():
            return const _ResolvedPage();
          case NextPageRequest(:final cursor):
            final cursorValue = switch (cursor) {
              NumberPageCursor(:final value) => value.toString(),
              TokenPageCursor(:final value) => value,
              UriPageCursor(:final value) => value.toString(),
            };
            return switch (target) {
              ContinuationTarget.url => _ResolvedPage(
                overrideUri: Uri.parse(cursorValue),
              ),
              ContinuationTarget.variable => _ResolvedPage(
                variables: {variable!: cursorValue},
              ),
            };
          case IndexedPageRequest():
            throw const SiteRuntimeException(
              'Continuation endpoint does not support random access',
            );
        }
    }
  }

  _ResolvedPagination _resolveResultPagination<T>(
    PaginationRule rule,
    _ResolvedPage page,
    ParsedPayload<T> payload, {
    required int? pageCount,
  }) {
    if (payload.isLast == true) {
      return const _ResolvedPagination(isLast: true);
    }
    switch (rule) {
      case NoPaginationRule():
        return const _ResolvedPagination(isLast: true);
      case FixedPaginationRule(:final initial, :final step) ||
          VariablePaginationRule(:final initial, :final step):
        final pageIndex = (page.pageNumber! - initial) ~/ step;
        final isLast = pageIndex + 1 >= pageCount!;
        return _ResolvedPagination(
          nextCursor: isLast
              ? null
              : PageCursor.number(page.pageNumber! + step),
          isLast: isLast,
        );
      case ContinuationPaginationRule(:final target):
        final continuation = payload.continuation;
        if (continuation == null || continuation.isEmpty) {
          return const _ResolvedPagination(isLast: true);
        }
        return _ResolvedPagination(
          nextCursor: target == ContinuationTarget.url
              ? PageCursor.uri(
                  site.defaultMirrors.isEmpty
                      ? site.baseUri.resolve(continuation)
                      : Uri.parse(continuation),
                )
              : PageCursor.token(continuation),
          isLast: false,
        );
    }
  }
}

int? _resolvedPageCount({
  required int? pageCount,
  required int? totalCount,
  required int? countPerPage,
}) {
  if (pageCount != null) return pageCount;
  if (totalCount == null || countPerPage == null || countPerPage < 1) {
    return null;
  }
  if (totalCount <= 0) return 0;
  return (totalCount + countPerPage - 1) ~/ countPerPage;
}

final class _ResolvedPage {
  const _ResolvedPage({
    this.variables = const {},
    this.overrideUri,
    this.pageNumber,
  });

  final Map<String, Object?> variables;
  final Uri? overrideUri;
  final int? pageNumber;
}

final class _ResolvedPagination {
  const _ResolvedPagination({required this.isLast, this.nextCursor});
  final PageCursor? nextCursor;
  final bool isLast;
}
