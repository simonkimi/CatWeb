import 'dart:async';

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/load_failure.dart';
import 'package:catweb/data/loading/resource_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/image_with_preview.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/network/runtime/dio_http_transport.dart';
import 'package:catweb/network/runtime/site_session.dart';
import 'package:flutter/foundation.dart';

/// 阅读器访问分页预览项所需的最小接口。
abstract interface class ReaderInfo<T extends ImageWithPreviewModel>
    implements Listenable {
  T? itemAt(int index);
  int get itemCount;
  int get loadedCount;
  bool get hasNext;
  bool get hasFailure;
  Future<void> loadIndexModel(int index);

  /// 在第一页之前插入内容，返回插入的图片数。普通画廊返回 0。
  Future<int> loadBeforeStart();

  /// 当前图片所属章节名。没有章节时返回 null。
  String? chapterTitleAt(int index);

  List<ReaderChapter> get chapters;

  /// 清空已加载图片，从指定章节重新开始，返回新的阅读下标。
  Future<int> openChapter(int index);

  int? get startReadIndex;
  ImageRepository get previewRepository;
}

/// 阅读器目录里的一章。
final class ReaderChapter {
  const ReaderChapter({required this.index, required this.title});

  final int index;
  final String title;
}

/// 协调阅读页解析请求和预加载资源优先级的控制器。
///
/// 当前页优先级最高；移动方向变化时会重新计算窗口并释放窗口外 handle。
final class ReaderLoaderNotifier extends ChangeNotifier {
  ReaderLoaderNotifier({
    required this.readerInfo,
    required this.endpoint,
    required this.requestContext,
    required this.session,
    required this.settingService,
    required this.siteSettings,
  }) {
    _source = _ReaderImageSource(
      readerInfo: readerInfo,
      endpoint: endpoint,
      requestContext: requestContext,
      session: session,
      quality: () => settingService.imageQuality.value,
    );
    _loader = ResourceLoader<int, ImageResult>(
      source: _source,
      maxConcurrency: 1,
      retention: ResourceRetention.memory,
      failureMapper: const _ReaderFailureMapper(),
    );
  }

  final ReaderInfo<ImageWithPreviewModel> readerInfo;
  final EndpointRule endpoint;
  final RequestContext requestContext;
  final SiteSession session;
  final SettingService settingService;
  final ValueListenable<SiteSettings> siteSettings;
  late final _ReaderImageSource _source;
  late final ResourceLoader<int, ImageResult> _loader;
  final Map<int, ResourceHandle<int, ImageResult>> _handles = {};
  final Map<int, StreamSubscription<ResourceSnapshot<ImageResult>>>
  _subscriptions = {};
  final Map<int, ResourceSnapshot<ImageResult>> _states = {};

  bool readerIsForward = true;
  int currentIndex = 0;
  bool _disposed = false;

  ResourceSnapshot<ImageResult> stateAt(int index) =>
      _states[index] ?? const ResourceSnapshot.idle();

  ImageResult? imageAt(int index) => switch (stateAt(index)) {
    ResourceSuccess<ImageResult>(:final value) => value,
    _ => null,
  };

  /// Wait for the chosen quality and share its active image download.
  Future<({Uint8List bytes, String? url})> loadImage(
    int index, {
    ImageResult? image,
  }) async {
    if (_disposed) throw StateError('Reader is disposed');
    var selected = image ?? imageAt(index);
    if (selected == null) {
      // Saving owns a separate reference so page navigation cannot cancel it.
      final metadata = _loader.acquire(index, priority: 0);
      try {
        selected = await metadata.result;
      } finally {
        await metadata.release();
      }
    }
    if (_disposed) throw StateError('Reader is disposed');
    if (selected.url?.trim().isNotEmpty != true) {
      throw StateError('Image is unavailable');
    }
    final handle = readerInfo.previewRepository.acquire(
      ImageResourceDescriptor.fromUrl(
        selected.url!,
        processingContext: selected.processingContext,
        cacheKey: '${selected.cacheKey ?? selected.url}:${selected.url}',
      ),
      variant: ImageResourceVariant.reader,
    );
    try {
      return (bytes: await handle.result, url: selected.url);
    } finally {
      await handle.release();
    }
  }

  bool canLoadQuality(int index, ImageQuality quality) =>
      _source.canLoadQuality(index, quality);

  void loadQuality(int index, ImageQuality quality) {
    if (_disposed || !canLoadQuality(index, quality)) return;
    _source.selectedQualities[index] = quality;
    _states[index] = ResourceSnapshot.success(_source.selectedImage(index));
    notifyListeners();
  }

  void refresh(int index) {
    if (_disposed || !_handles.containsKey(index)) return;
    _source.refresh(index);
    _loader.refresh(index);
  }

  ResourceSnapshot<ImageResult> _selectedState(
    int index,
    ResourceSnapshot<ImageResult> state,
  ) => state is ResourceSuccess<ImageResult>
      ? ResourceSnapshot.success(_source.selectedImage(index))
      : state;

  Future<void> onIndexChanged(int index, bool isForward) async {
    if (_disposed) return;
    readerIsForward = isForward;
    currentIndex = index;
    final singlePage =
        siteSettings.value.direction(settingService) == ReaderDirection.ttb ||
        settingService.displayType.value == ReaderDisplayType.single ||
        (settingService.displayType.value == ReaderDisplayType.doubleCover &&
            index == 0);
    final visibleCount = singlePage ? 1 : 2;
    if (isForward) {
      var guard = 0;
      while (!_disposed &&
          readerInfo.hasNext &&
          !readerInfo.hasFailure &&
          readerInfo.loadedCount == readerInfo.itemCount &&
          currentIndex + visibleCount + preloadCount >= readerInfo.itemCount &&
          guard < 8) {
        guard++;
        final loaded = readerInfo.itemCount;
        await readerInfo.loadIndexModel(loaded);
        if (readerInfo.itemCount == loaded) break;
      }
      if (_disposed) return;
    }
    final direction = isForward ? 1 : -1;
    final requiredIndices = <int>{
      for (var offset = 0; offset < visibleCount; offset++)
        if (currentIndex + offset < readerInfo.itemCount) currentIndex + offset,
    };
    for (var distance = 0; distance <= preloadCount; distance++) {
      final target = currentIndex + direction * distance;
      if (target >= 0 && target < readerInfo.itemCount) {
        requiredIndices.add(target);
      }
    }

    for (final entry in _handles.entries.toList(growable: false)) {
      if (!requiredIndices.contains(entry.key)) {
        await _subscriptions.remove(entry.key)?.cancel();
        await entry.value.release();
        if (_disposed) return;
        _handles.remove(entry.key);
      }
    }

    for (final target in requiredIndices) {
      final distance = (target - currentIndex).abs();
      final existing = _handles[target];
      if (existing != null) {
        existing.reprioritize(distance);
        continue;
      }
      final handle = _loader.acquire(target, priority: distance);
      _handles[target] = handle;
      _states[target] = _selectedState(target, handle.state);
      _subscriptions[target] = handle.states.listen((state) {
        if (_disposed) return;
        _states[target] = _selectedState(target, state);
        notifyListeners();
      });
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> discardAll() async {
    if (_disposed) return;
    for (final subscription in _subscriptions.values) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    for (final handle in _handles.values) {
      await handle.release();
    }
    _handles.clear();
    _states.clear();
    _source.clear();
    await _loader.forgetAll();
    if (!_disposed) notifyListeners();
  }

  void retry(int index) {
    if (_disposed || !_handles.containsKey(index)) return;
    if (_states[index] case ResourceFailure<ImageResult>(:final failure)
        when failure.retryable) {
      _source.refresh(index);
      _handles[index]!.retry();
    }
  }

  int get preloadCount => siteSettings.value.preload(settingService);

  @override
  void dispose() {
    _disposed = true;
    for (final subscription in _subscriptions.values) {
      unawaited(subscription.cancel());
    }
    for (final handle in _handles.values) {
      unawaited(handle.release());
    }
    unawaited(_loader.dispose());
    super.dispose();
  }
}

/// Reader pages can temporarily return a failure document or omit image URLs.
/// Allow the existing manual retry action to fetch and parse the page again.
final class _ReaderFailureMapper implements LoadFailureMapper {
  const _ReaderFailureMapper();

  @override
  LoadFailure map(Object error, StackTrace stackTrace) {
    final failure = const SiteRuntimeFailureMapper().map(error, stackTrace);
    if (error is ParserException && error is! ParserUnavailableException) {
      return LoadFailure(
        kind: failure.kind,
        error: error,
        stackTrace: stackTrace,
        retryable: true,
      );
    }
    return failure;
  }
}

final class _ReaderImageSource implements ResourceSource<int, ImageResult> {
  _ReaderImageSource({
    required this.readerInfo,
    required this.endpoint,
    required this.requestContext,
    required this.session,
    required this.quality,
  });

  final ReaderInfo<ImageWithPreviewModel> readerInfo;
  final EndpointRule endpoint;
  final RequestContext requestContext;
  final SiteSession session;
  final ImageQuality Function() quality;
  final Set<int> _refreshIndices = {};
  final Map<int, ImageReaderResult> _results = {};
  final Map<int, RequestContext> _contexts = {};
  final Map<int, ImageQuality> selectedQualities = {};
  final Map<int, ImageQuality> _initialQualities = {};

  void refresh(int index) => _refreshIndices.add(index);

  void clear() {
    _refreshIndices.clear();
    _results.clear();
    _contexts.clear();
    selectedQualities.clear();
    _initialQualities.clear();
  }

  @override
  Future<ResourceLoadResult<ImageResult>> load(
    int index,
    CancellationScope cancellation,
    void Function(ResourceProgress progress) onProgress,
  ) async {
    var item = readerInfo.itemAt(index);
    if (item == null) {
      await readerInfo.loadIndexModel(index);
      cancellation.throwIfCancelled();
      item = readerInfo.itemAt(index);
    }
    if (item == null) {
      throw StateError('Item $index is unavailable after loading its page');
    }
    final idCode = item.idCode;
    final itemContext =
        (_contexts[index] ?? item.requestContext ?? requestContext).forItem(
          idCode,
          item.parentData,
        );
    if (endpoint.source is! ParentEndpointSource &&
        (idCode == null || idCode.isEmpty) &&
        itemContext.parent.isEmpty) {
      throw StateError('Item $index has no reader target');
    }
    final refreshing = _refreshIndices.remove(index);
    final result = await session.execute<ImageReaderResult>(
      SiteOperation<ImageReaderResult>(
        endpointId: endpoint.id,
        context: itemContext,
        cacheDirective: refreshing
            ? CacheDirective.refresh
            : CacheDirective.normal,
      ),
      cancellation,
    );
    cancellation.throwIfCancelled();
    _results[index] = result.data;
    _contexts[index] = result.context;
    _initialQualities[index] = quality();
    final selected = selectedImage(index);
    if (refreshing && selected.url?.trim().isNotEmpty == true) {
      readerInfo.previewRepository.refresh(
        ImageResourceDescriptor.fromUrl(
          selected.url!,
          processingContext: selected.processingContext,
          cacheKey: '${selected.cacheKey ?? selected.url}:${selected.url}',
        ),
        variant: ImageResourceVariant.reader,
      );
    }
    return ResourceLoadResult(selected);
  }

  ImageResult selectedImage(int index) => _selectImage(
    _results[index]!,
    selectedQualities[index] ?? _initialQualities[index]!,
  );

  bool canLoadQuality(int index, ImageQuality target) {
    final result = _results[index];
    if (result == null || target == ImageQuality.defaultQ) return false;
    final candidate = target == ImageQuality.original
        ? result.rawImage
        : result.largerImage;
    if (candidate?.url?.trim().isNotEmpty != true) return false;
    final current = selectedImage(index);
    // A URL shared by multiple slots already has the highest of their qualities.
    final currentRank = [
      result.image,
      result.largerImage,
      result.rawImage,
    ].lastIndexWhere((image) => image?.url == current.url);
    return target.index > currentRank && candidate!.url != current.url;
  }

  ImageResult _selectImage(ImageReaderResult result, ImageQuality selected) {
    final candidates = switch (selected) {
      ImageQuality.original => [
        result.rawImage,
        result.largerImage,
        result.image,
      ],
      ImageQuality.larger => [
        result.largerImage,
        result.image,
        result.rawImage,
      ],
      ImageQuality.defaultQ => [
        result.image,
        result.largerImage,
        result.rawImage,
      ],
    };
    for (final image in candidates) {
      if (image?.url?.trim().isNotEmpty == true) return image!;
    }
    return const ImageResult();
  }
}
