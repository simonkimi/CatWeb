import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/paged_loader.dart';

import 'json_values.dart';
import 'runtime_contracts.dart';
import 'site_definition.dart';
import 'site_executor.dart';

/// 将解析 payload 转换为当前页面项目的函数。
typedef PageItemsDecoder<P, T> = List<T> Function(
  P payload,
  RequestContext context,
);

/// 页面 payload 成功解析后的观察回调。
typedef PagePayloadListener<P> = void Function(P payload);

/// 解析器直接返回 `List<T>` 时使用的页面数据源。
final class SitePageSource<T> extends MappedSitePageSource<List<T>, T> {
  SitePageSource({
    required super.executor,
    required super.endpointId,
    super.context,
    super.inputs,
  }) : super(itemsOf: _identity);

  static List<T> _identity<T>(List<T> items, RequestContext context) => items;
}

/// 将任意解析 payload 映射为分页项目的数据源。
///
/// 该类型把声明式 endpoint 适配为 [PageSource]，并在内部保存 continuation 对应的
/// 局部上下文和绝对起始索引。固定分页的每页数量在首页解析后才知道。
final class MappedSitePageSource<P, T>
    implements ForkablePageSource<T>, RefreshablePageSource {
  MappedSitePageSource({
    required this.executor,
    required this.endpointId,
    required this.itemsOf,
    this.onPayload,
    this.onContext,
    RequestContext? context,
    Map<String, Object?> inputs = const {},
  }) : _initialContext = context ?? RequestContext(),
       _inputs = freezeScalarMap(inputs, path: r'$.pageSource.inputs');

  final SiteExecutor executor;
  final String endpointId;
  final PageItemsDecoder<P, T> itemsOf;
  final PagePayloadListener<P>? onPayload;
  final void Function(RequestContext)? onContext;
  final RequestContext _initialContext;
  RequestContext get initialContext => _initialContext;
  Map<String, Object?> get inputs => _inputs;
  Map<String, Object?> _inputs;
  final Map<PageCursor, RequestContext> _cursorContexts = {};
  final Map<PageCursor, int> _cursorStartIndices = {};
  int? _countPerPage;
  int? _totalCount;
  int? _pageCount;
  bool _refreshPending = false;
  bool _windowReset = false;
  // After a variable-page jump the last visible index only counts the suffix.
  bool _startsAtFirstPage = true;
  bool get startsAtFirstPage => _startsAtFirstPage;

  @override
  MappedSitePageSource<P, T> fork() =>
      MappedSitePageSource<P, T>(
          executor: executor,
          endpointId: endpointId,
          itemsOf: itemsOf,
          context: _initialContext,
          inputs: _inputs,
        )
        .._startsAtFirstPage = _startsAtFirstPage
        .._countPerPage = _countPerPage
        .._totalCount = _totalCount
        .._pageCount = _pageCount
        .._cursorContexts.addAll(_cursorContexts)
        .._cursorStartIndices.addAll(_cursorStartIndices);

  @override
  PaginationCapabilities get capabilities {
    final pagination = executor.site.endpoint(endpointId).pagination;
    return switch (pagination) {
      FixedPaginationRule() => const PaginationCapabilities.indexed(),
      NoPaginationRule() ||
      VariablePaginationRule() ||
      ContinuationPaginationRule() => const PaginationCapabilities.sequential(),
    };
  }

  @override
  int? pageForItem(int itemIndex) {
    final size = _countPerPage;
    if (size == null || size < 1) return null;
    if (executor.site.endpoint(endpointId).pagination is! FixedPaginationRule) {
      return null;
    }
    return itemIndex ~/ size;
  }

  @override
  bool get canResetToPage =>
      executor.site.endpoint(endpointId).pagination is VariablePaginationRule;

  @override
  void preparePageReset() {
    _windowReset = true;
  }

  /// 替换后续请求使用的本次输入快照。
  ///
  /// 搜索和筛选更新输入后通常应立即调用 `PagedLoader.refresh`。
  void updateInputs(Map<String, Object?> inputs) {
    _inputs = freezeScalarMap(inputs, path: r'$.pageSource.inputs');
  }

  @override
  void beginRefresh() {
    _refreshPending = true;
  }

  @override
  Future<PageChunk<T>> load(
    PageRequest request,
    CancellationScope cancellation,
  ) async {
    final endpoint = executor.site.endpoint(endpointId);
    final resetWindow = _windowReset;
    if (request is InitialPageRequest || resetWindow) {
      _startsAtFirstPage =
          request is InitialPageRequest ||
          (request is IndexedPageRequest && request.pageIndex == 0);
      _cursorContexts.clear();
      _cursorStartIndices.clear();
      _windowReset = false;
    }
    if (request is InitialPageRequest) {
      _countPerPage = null;
      _totalCount = null;
      _pageCount = null;
    }
    final context = switch (request) {
      NextPageRequest(:final cursor) =>
        _cursorContexts[cursor] ?? _initialContext,
      _ => _initialContext,
    };
    final result = await executor.execute<P>(
      SiteOperation<P>(
        endpointId: endpointId,
        context: context,
        inputs: _inputs,
        pageRequest: request,
        cacheDirective: request is InitialPageRequest && _refreshPending
            ? CacheDirective.refresh
            : CacheDirective.normal,
        knownCountPerPage: _countPerPage,
        knownTotalCount: _totalCount,
        knownPageCount: _pageCount,
      ),
      cancellation,
    );
    cancellation.throwIfCancelled();
    if (request is InitialPageRequest) _refreshPending = false;
    _countPerPage ??= result.countPerPage;
    _totalCount ??= result.totalCount;
    _pageCount ??= result.pageCount;
    final items = List<T>.unmodifiable(itemsOf(result.data, result.context));
    onContext?.call(result.context);
    onPayload?.call(result.data);
    final startIndex = _startIndex(
      endpoint.pagination,
      request,
      resetWindow: resetWindow,
    );
    if (result.nextCursor case final cursor?) {
      _cursorContexts[cursor] = result.context;
      _cursorStartIndices[cursor] = startIndex + items.length;
    }
    return PageChunk<T>(
      startIndex: startIndex,
      items: items,
      nextCursor: result.nextCursor,
      totalCount: result.totalCount,
      isLast: result.isLast,
    );
  }

  int _startIndex(
    PaginationRule pagination,
    PageRequest request, {
    required bool resetWindow,
  }) {
    return switch ((pagination, request)) {
      (_, InitialPageRequest()) => 0,
      (VariablePaginationRule(), IndexedPageRequest()) when resetWindow => 0,
      (
        FixedPaginationRule(:final initial, :final step),
        NextPageRequest(cursor: NumberPageCursor(:final value)),
      ) =>
        ((value - initial) ~/ step) * _requireCountPerPage(),
      (FixedPaginationRule(), IndexedPageRequest(:final pageIndex)) =>
        pageIndex * _requireCountPerPage(),
      (_, NextPageRequest(:final cursor)) =>
        _cursorStartIndices[cursor] ??
            (throw const SiteRuntimeException('Unknown continuation cursor')),
      _ => throw const SiteRuntimeException('Invalid page request'),
    };
  }

  int _requireCountPerPage() {
    final size = _countPerPage;
    if (size == null || size < 1) {
      throw const SiteRuntimeException(
        'Fixed pagination requires countPerPage before addressing a page',
      );
    }
    return size;
  }
}
