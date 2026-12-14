import 'dart:async';

import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/site_render_model.dart';
import 'package:catweb/data/models/subpage_models.dart';
import 'package:catweb/data/site_runtime/request_resolver.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_page_source.dart';
import 'package:catweb/data/site_runtime/subpage_variables.dart';
import 'package:catweb/network/runtime/dio_http_transport.dart';
import 'package:catweb/ui/pages/view_page/image/controller/reader_load_notifier.dart';
import 'package:catweb/ui/state/paged_loader_notifier.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

/// 列表页面的 Flutter 控制器。
///
/// 分页和请求行为由纯 Dart 加载器处理，本类只持有滚动/刷新控件并桥接快照。
class SubListNotifier extends ChangeNotifier
    with PagedLoaderNotifier<ListItemModel>
    implements ReaderInfo<ListItemModel> {
  SubListNotifier({
    required this.endpoint,
    required this.website,
    required this.requestContext,
  }) {
    searchKeywords = requestContext.variables['search']?.toString() ?? '';
    _latestContext = requestContext;
    _source = MappedSitePageSource<ListParserResult, ListItemModel>(
      executor: website.session.executor,
      endpointId: endpoint.id,
      context: requestContext,
      itemsOf: (payload, context) {
        return (payload.items ?? const [])
            .map((item) => ListItemModel(item, context))
            .toList(growable: false);
      },
      onContext: (context) {
        _latestContext = context;
      },
    );
    _updateInputs();
    _subpageLabels = _labelsFor(website.session.variables.current);
    bindPageLoader(
      PagedLoader<ListItemModel>(
        source: _source,
        failureMapper: const SiteRuntimeFailureMapper(),
      ),
    );
    _labelSubscription = pageLoader.states.listen((_) {
      _publishLabels(website.session.variables.current);
    });
  }

  static const _labelResolver = RequestResolver();

  final EndpointRule endpoint;
  final SiteRenderConfigModel website;
  final RequestContext requestContext;
  late RequestContext _latestContext;
  late final MappedSitePageSource<ListParserResult, ListItemModel> _source;

  final ScrollController scrollController = ScrollController();
  final RefreshController refreshController = RefreshController();

  String searchKeywords = '';
  Map<String, String> currentFilter = const {};
  int _subpageIndex = 0;
  bool _disposed = false;
  List<String> _subpageLabels = const [];
  StreamSubscription<PagedSnapshot<ListItemModel>>? _labelSubscription;

  int get subpageIndex => _subpageIndex;

  List<String> get subpageLabels => _subpageLabels;

  List<EndpointSubpage> get _subpages => switch (endpoint.config) {
    ListEndpointConfig(:final subpages) => subpages,
    _ => const [],
  };

  Future<void> selectSubpage(int index) async {
    final pages = _subpages;
    if (pages.isEmpty) return;
    final next = index.clamp(0, pages.length - 1);
    if (next == _subpageIndex) return;
    _subpageIndex = next;
    _updateInputs();
    if (!_disposed) notifyListeners();
    await refresh();
  }

  Future<void> setNewFilter(
    List<String> filterKeys,
    Map<String, String> filter,
  ) async {
    currentFilter = Map<String, String>.unmodifiable(filter);
    _updateInputs();
    await refresh();
  }

  Future<void> onNewSearch(String keywords) async {
    searchKeywords = keywords.trim();
    _updateInputs();
    await refresh();
  }

  void _publishLabels(Map<String, Object?> variables) {
    final labels = _labelsFor(variables);
    if (_sameLabels(_subpageLabels, labels)) return;
    _subpageLabels = labels;
    if (!_disposed) notifyListeners();
  }

  List<String> _labelsFor(Map<String, Object?> variables) {
    return [for (final page in _subpages) _resolveLabel(page.name, variables)];
  }

  String _resolveLabel(String name, Map<String, Object?> variables) {
    try {
      return _labelResolver.resolveText(
        name,
        _latestContext.variables,
        environment: {...variables, ..._latestContext.environment},
        parent: _latestContext.parent,
      );
    } on SiteRuntimeException {
      return name;
    }
  }

  bool _sameLabels(List<String> left, List<String> right) {
    if (left.length != right.length) return false;
    for (var index = 0; index < left.length; index++) {
      if (left[index] != right[index]) return false;
    }
    return true;
  }

  void _updateInputs() {
    _source.updateInputs({
      ...subpageRequestVariables(_subpages, _subpageIndex),
      ...currentFilter,
      'search': searchKeywords,
    });
  }

  Future<void> requireFirstLoad() async {
    if (pageSnapshot.loadedCount == 0 && !pageSnapshot.isLoading) {
      await loadInitial();
    }
  }

  /// 滚轮不会武装库的上拉判断，接近底部时由页脚进入加载。
  bool autoLoadMore = false;
  bool _loadMoreScheduled = false;

  void loadMoreIfAtEnd() {
    if (!autoLoadMore || _disposed || _loadMoreScheduled) return;
    if (!scrollController.hasClients || refreshController.position == null) {
      return;
    }
    final position = scrollController.position;
    if (!position.hasContentDimensions || position.extentAfter > 80) return;
    if (!pageSnapshot.hasNext ||
        pageSnapshot.isLoading ||
        pageSnapshot.failure != null) {
      return;
    }
    final footer = refreshController.footerStatus;
    if (footer == LoadStatus.loading ||
        footer == LoadStatus.failed ||
        footer == LoadStatus.noMore) {
      return;
    }
    _loadMoreScheduled = true;
    final pending = refreshController.requestLoading(needMove: false);
    if (pending == null) {
      _loadMoreScheduled = false;
      return;
    }
    unawaited(
      pending.whenComplete(() {
        if (_disposed || pageSnapshot.isLoading) return;
        _loadMoreScheduled = false;
      }),
    );
  }

  void retryLoadMore() {
    if (_disposed || refreshController.isLoading) return;
    if (refreshController.position == null) {
      unawaited(loadNextPage());
      return;
    }
    refreshController.requestLoading(needMove: false);
  }

  @override
  Future<void> loadNextPage() async {
    try {
      if (pageSnapshot.failure != null) {
        await pageLoader.retry();
      } else {
        await pageLoader.loadNext();
      }
    } finally {
      _loadMoreScheduled = false;
      if (!_disposed) _finishLoadMore();
    }
  }

  @override
  Future<void> refresh() async {
    refreshController.resetNoData();
    await pageLoader.refresh();
    if (_disposed) return;
    _finishLoadMore();
  }

  void _finishLoadMore() {
    if (pageSnapshot.failure != null) {
      refreshController.loadFailed();
    } else if (!pageSnapshot.hasNext) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
  }

  bool get isFullScreenLoading => loadedItems.isEmpty && pageSnapshot.isLoading;
  bool get isFullScreenError =>
      loadedItems.isEmpty && pageSnapshot.failure != null;

  @override
  ListItemModel? itemAt(int index) => pageSnapshot.itemAt(index);

  @override
  Future<void> loadIndexModel(int index) => loadIndex(index);

  @override
  Future<int> loadBeforeStart() async => 0;

  @override
  String? chapterTitleAt(int index) => null;

  @override
  List<ReaderChapter> get chapters => const [];

  @override
  Future<int> openChapter(int index) async => 0;

  @override
  int get itemCount => pageSnapshot.visibleLength;

  @override
  int get loadedCount => pageSnapshot.loadedCount;

  @override
  bool get hasNext => pageSnapshot.hasNext;

  @override
  bool get hasFailure => pageSnapshot.failure != null;

  @override
  int? get startReadIndex => _startReadIndex;

  int? _startReadIndex;

  void setStartReadIndex(int index) => _startReadIndex = index;

  @override
  ImageRepository get previewRepository => website.imageRepository;

  @override
  void dispose() {
    _disposed = true;
    unawaited(_labelSubscription?.cancel());
    disposePageLoader();
    scrollController.dispose();
    refreshController.dispose();
    super.dispose();
  }
}
