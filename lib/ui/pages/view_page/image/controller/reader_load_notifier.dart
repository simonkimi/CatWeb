import 'dart:async';

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/load_failure.dart';
import 'package:catweb/data/loading/resource_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/reader/image_resolver.dart';
import 'package:catweb/data/reader/reader_session.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/network/runtime/dio_http_transport.dart';
import 'package:flutter/foundation.dart';

/// 协调阅读页解析请求和预加载资源优先级的控制器。
///
/// 当前页优先级最高；移动方向变化时会重新计算窗口并释放窗口外 handle。
final class ReaderLoaderNotifier extends ChangeNotifier {
  ReaderLoaderNotifier({
    required this.session,
    required this.settingService,
    required this.siteSettings,
  }) {
    _source = _ReaderImageSource(
      source: source,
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

  final ReaderSession session;
  late final ReaderSource source = session.source;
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
    final handle = session.repository.acquire(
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
          source.snapshot.hasNext &&
          source.snapshot.failure == null &&
          source.snapshot.loadedCount == source.snapshot.length &&
          currentIndex + visibleCount + preloadCount >=
              source.snapshot.length &&
          guard < 8) {
        guard++;
        final loaded = source.snapshot.length;
        await source.ensureIndex(loaded);
        if (source.snapshot.length == loaded) break;
      }
      if (_disposed) return;
    }
    final direction = isForward ? 1 : -1;
    final requiredIndices = <int>{
      for (var offset = 0; offset < visibleCount; offset++)
        if (currentIndex + offset < source.snapshot.length)
          currentIndex + offset,
    };
    for (var distance = 0; distance <= preloadCount; distance++) {
      final target = currentIndex + direction * distance;
      if (target >= 0 && target < source.snapshot.length) {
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
    required this.source,
    required this.session,
    required this.quality,
  });

  final ReaderSource source;
  final ReaderSession session;
  final ImageQuality Function() quality;
  final Set<int> _refreshIndices = {};
  final Map<int, ImageReaderResult> _results = {};
  final Map<int, ImageQuality> selectedQualities = {};
  final Map<int, ImageQuality> _initialQualities = {};

  void refresh(int index) => _refreshIndices.add(index);

  @override
  Future<ResourceLoadResult<ImageResult>> load(
    int index,
    CancellationScope cancellation,
    void Function(ResourceProgress progress) onProgress,
  ) async {
    var item = source.itemAt(index);
    if (item == null) {
      await source.ensureIndex(index);
      cancellation.throwIfCancelled();
      item = source.itemAt(index);
    }
    if (item == null) {
      throw StateError('Item $index is unavailable after loading its page');
    }
    final refreshing = _refreshIndices.remove(index);
    final result = await ImageResolver(session.executor)
        .resolve(item.target, cancellation, refresh: refreshing);
    cancellation.throwIfCancelled();
    _results[index] = result;
    _initialQualities[index] = quality();
    final selected = selectedImage(index);
    if (refreshing && selected.url?.trim().isNotEmpty == true) {
      session.repository.refresh(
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
