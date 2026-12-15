import 'dart:async';

import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/gallery_models.dart';
import 'package:catweb/data/models/site_render_model.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_page_source.dart';
import 'package:catweb/network/runtime/dio_http_transport.dart';
import 'package:catweb/ui/state/paged_loader_notifier.dart';
import 'package:flutter/foundation.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

/// 图库详情页的 Flutter 控制器。
///
/// 详情 payload 通过映射页面源拆分为页面元数据和可分页的预览项目。
class ViewerGalleryNotifier extends ChangeNotifier
    with PagedLoaderNotifier<GalleryEntry> {
  ViewerGalleryNotifier({
    required this.endpoint,
    required this.website,
    required this.requestContext,
  }) {
    final groups = showsGroups;
    bindPageLoader(
      PagedLoader<GalleryEntry>(
        source: MappedSitePageSource<DetailParserResult, GalleryEntry>(
          executor: website.session.executor,
          endpointId: endpoint.id,
          context: requestContext,
          itemsOf: (payload, context) {
            final page = GalleryPageModel(payload, context);
            return groups ? page.groups : page.items;
          },
          onContext: (context) => firstContext ??= context,
          onPayload: (payload) {
            firstPage ??= GalleryPageModel(payload);
            if (!_disposed) notifyListeners();
          },
        ),
        failureMapper: const SiteRuntimeFailureMapper(),
      ),
    );
  }

  final EndpointRule endpoint;
  final SiteRenderConfigModel website;
  final RequestContext requestContext;
  GalleryPageModel? firstPage;
  RequestContext? firstContext;
  bool _disposed = false;

  final RefreshController refreshController = RefreshController();

  bool get showsGroups => switch (endpoint.config) {
    GalleryEndpointConfig(:final group) =>
      group != null && group.trim().isNotEmpty,
    _ => false,
  };

  ImageRepository get imageRepository => website.imageRepository;
  List<GalleryEntry> get successiveItems => loadedItems.toList();
  List<int> get loadedPreviewIndices =>
      pageSnapshot.items.keys.toList()..sort();

  bool get fillRemaining =>
      firstPage == null &&
      (pageSnapshot.isLoading || pageSnapshot.failure != null);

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
      if (!_disposed) _finishLoadMore();
    }
  }

  @override
  Future<void> refresh() async {
    firstPage = null;
    firstContext = null;
    refreshController.resetNoData();
    notifyListeners();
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

  @override
  void dispose() {
    _disposed = true;
    disposePageLoader();
    refreshController.dispose();
    super.dispose();
  }
}
