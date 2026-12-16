import 'dart:async';

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/load_failure.dart';
import 'package:catweb/data/loading/resource_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/reader/image_resolver.dart';
import 'package:catweb/data/reader/reader_layout.dart';
import 'package:catweb/data/reader/reader_quality_selector.dart';
import 'package:catweb/data/reader/reader_session.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/network/runtime/dio_http_transport.dart';
import 'package:flutter/foundation.dart';

typedef _ReaderDownload = ({
  ImageResult image,
  ResourceHandle<ImageResourceKey, Uint8List> handle,
});

/// 协调阅读页解析请求和预加载资源优先级的控制器。
///
/// 可见页优先，窗口内提前下载正文图，移出窗口时释放下载并保留最近 100 项解析结果。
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
    _loader = ResourceLoader<int, ReaderQualitySelector>(
      source: _source,
      maxConcurrency: 1,
      retention: ResourceRetention.whileReferenced,
      failureMapper: const _ReaderFailureMapper(),
    );
  }

  final ReaderSession session;
  late final ReaderSource source = session.source;
  final SettingService settingService;
  final ValueListenable<SiteSettings> siteSettings;
  late final _ReaderImageSource _source;
  late final ResourceLoader<int, ReaderQualitySelector> _loader;
  final Map<int, ResourceHandle<int, ReaderQualitySelector>> _handles = {};
  final Map<int, StreamSubscription<ResourceSnapshot<ReaderQualitySelector>>>
  _subscriptions = {};
  final Map<int, ResourceSnapshot<ImageResult>> _states = {};

  // 跟随章节生命周期，滚出解析缓存后仍可按实测比例占位。
  final ratios = <int, double>{};
  final _downloads = <int, _ReaderDownload>{};
  final _priorities = <int, int>{};
  final _recentVisible = <int>{};

  bool inStripWindow(int index) => _priorities.containsKey(index);

  /// UI 可监听已有预加载任务来解码图片，不增加下载引用或扩大下载窗口。
  ResourceHandle<ImageResourceKey, Uint8List>? downloadAt(int index) =>
      _downloads[index]?.handle;

  void _syncDownload(int index) {
    final priority = _priorities[index];
    final image = imageAt(index);
    final old = _downloads[index];
    if (priority == null ||
        image == null ||
        image.url?.trim().isNotEmpty != true) {
      if (old != null) unawaited(_downloads.remove(index)!.handle.release());
      return;
    }
    if (old != null && old.image == image) {
      old.handle.reprioritize(priority);
      return;
    }
    final handle = session.repository.acquire(
      ImageResourceDescriptor.fromImage(image, ImageResourceVariant.reader),
      variant: ImageResourceVariant.reader,
      priority: priority,
    );
    _downloads[index] = (image: image, handle: handle);
    if (old != null) unawaited(old.handle.release());
  }

  final _inactive = <int>{};
  int _window = 0;
  @visibleForTesting
  int get inactiveCount => _inactive.length;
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
        selected = (await metadata.result).image;
      } finally {
        await metadata.release();
      }
    }
    if (_disposed) throw StateError('Reader is disposed');
    if (selected.url?.trim().isNotEmpty != true) {
      throw StateError('Image is unavailable');
    }
    final handle = session.repository.acquire(
      ImageResourceDescriptor.fromImage(selected, ImageResourceVariant.reader),
      variant: ImageResourceVariant.reader,
    );
    try {
      return (bytes: await handle.result, url: selected.url);
    } finally {
      await handle.release();
    }
  }

  ReaderQualitySelector? qualityAt(int index) =>
      switch (_handles[index]?.state) {
        ResourceSuccess<ReaderQualitySelector>(:final value) => value,
        _ => null,
      };

  bool canLoadQuality(int index, ImageQuality quality) =>
      qualityAt(index)?.canLoad(quality) ?? false;

  void loadQuality(int index, ImageQuality quality) {
    final choice = qualityAt(index);
    if (_disposed || choice == null || !choice.canLoad(quality)) return;
    choice.selected = quality;
    _states[index] = ResourceSnapshot.success(choice.image);
    _syncDownload(index);
    notifyListeners();
  }

  void refresh(int index) {
    if (_disposed || !_handles.containsKey(index)) return;
    _source.refresh(index, qualityAt(index)?.selected);
    _loader.refresh(index);
  }

  ResourceSnapshot<ImageResult> _selectedState(
    ResourceSnapshot<ReaderQualitySelector> state,
  ) => switch (state) {
    ResourceSuccess(:final value) => ResourceSnapshot.success(value.image),
    ResourceFailure(:final failure) => ResourceSnapshot.failure(failure),
    ResourceLoading(:final progress) => ResourceSnapshot.loading(progress),
    ResourceIdle() => const ResourceSnapshot.idle(),
  };

  void _drop(int index) {
    _inactive.remove(index);
    _states.remove(index);
    _source.forget(index);
    unawaited(_subscriptions.remove(index)?.cancel());
    unawaited(_handles.remove(index)?.release());
  }

  void _schedule(Set<int> requiredIndices, List<int> visible) {
    _priorities.clear();
    for (final index in _downloads.keys.toList()) {
      if (!requiredIndices.contains(index)) _syncDownload(index);
    }
    for (final index in _handles.keys.toList()) {
      if (requiredIndices.contains(index)) {
        _inactive.remove(index);
      } else if (qualityAt(index) != null) {
        _inactive.add(index);
      } else {
        _drop(index);
      }
    }
    while (_inactive.length > 100) {
      _drop(_inactive.first);
    }
    for (final target in requiredIndices) {
      final priority = target < visible.first
          ? visible.first - target
          : target > visible.last
          ? target - visible.last
          : 0;
      // 所有布局都持有窗口内的正文图；翻页时保留重叠下载，供 ImageLoader 直接复用。
      _priorities[target] = priority;
      _syncDownload(target);
      final existing = _handles[target];
      if (existing != null) {
        existing.reprioritize(priority);
        continue;
      }
      final handle = _loader.acquire(target, priority: priority);
      _handles[target] = handle;
      _states[target] = _selectedState(handle.state);
      _subscriptions[target] = handle.states.listen((state) {
        if (_disposed || _handles[target] != handle) return;
        _states[target] = _selectedState(state);
        _syncDownload(target);
        notifyListeners();
      });
    }
    notifyListeners();
  }

  Future<void> onIndexChanged(
    int index,
    bool isForward, {
    int? lastVisible,
  }) async {
    if (_disposed) return;
    final generation = ++_window;
    final layout =
        session.savedLayout ??
        ReaderLayout(
          siteSettings.value.direction(settingService),
          settingService.displayType.value,
        );
    while (!_disposed && generation == _window) {
      final snapshot = source.snapshot;
      final visible = layout.imageIndicesOf(
        layout.displayIndexOf(index),
        snapshot.length,
      );
      if (visible.isEmpty) return;
      if (lastVisible != null && layout.continuous) {
        for (var i = index + 1; i <= lastVisible && i < snapshot.length; i++) {
          visible.add(i);
        }
      }
      final requiredIndices = visible.toSet();
      if (layout.continuous) {
        _recentVisible.clear();
      } else {
        // 下载窗口会随翻页方向改变，但相邻已读页必须继续持有同一份字节，
        // 让 UI 保留解码帧，避免往返切图时重新读取和解码。
        final page = layout.displayIndexOf(index);
        final adjacent = {
          for (var p = page - 1; p <= page + 1; p++)
            ...layout.imageIndicesOf(p, snapshot.length),
        };
        _recentVisible
          ..removeWhere((i) => !adjacent.contains(i))
          ..addAll(visible);
        requiredIndices.addAll(_recentVisible);
      }
      if (layout.continuous && preloadCount > 0 && visible.first > 0) {
        requiredIndices.add(visible.first - 1);
      }
      for (var distance = 1; distance <= preloadCount; distance++) {
        final target = layout.continuous || isForward
            ? visible.last + distance
            : visible.first - distance;
        if (target >= 0 && target < snapshot.length) {
          requiredIndices.add(target);
        }
      }
      _schedule(requiredIndices, visible);
      if (snapshot.indexed ||
          !snapshot.hasNext ||
          snapshot.failure != null ||
          visible.last + preloadCount + 1 < snapshot.length) {
        return;
      }
      // 先发出可见图片请求，随后补充顺序分页；过期窗口不会继续追加。
      await source.ensureIndex(snapshot.length);
      if (source.snapshot.length == snapshot.length) return;
    }
  }

  Future<void> retryPage() async {
    await source.retry();
    if (_disposed || source.snapshot.failure != null) return;
    for (final index in _states.keys.toList()) {
      if (_states[index] case ResourceFailure(:final failure)
          when failure.error is _MissingPage) {
        _handles[index]?.retry();
      }
    }
  }

  void retry(int index) {
    if (_disposed || !_handles.containsKey(index)) return;
    if (_states[index] case ResourceFailure<ImageResult>(:final failure)
        when failure.retryable) {
      if (failure.error is _MissingPage) {
        unawaited(retryPage());
      } else {
        _source.refresh(index, null);
        _handles[index]!.retry();
      }
    }
  }

  int get preloadCount => siteSettings.value.preload(settingService);

  @override
  void dispose() {
    _disposed = true;
    for (final download in _downloads.values) {
      unawaited(download.handle.release());
    }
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
final class _MissingPage extends ParserException {
  const _MissingPage(super.message);
}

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

final class _ReaderImageSource
    implements ResourceSource<int, ReaderQualitySelector> {
  _ReaderImageSource({
    required this.source,
    required this.session,
    required this.quality,
  });

  final ReaderSource source;
  final ReaderSession session;
  final ImageQuality Function() quality;
  final _refresh = <int, ImageQuality>{};

  void refresh(int index, ImageQuality? selected) =>
      _refresh[index] = selected ?? quality();
  void forget(int index) => _refresh.remove(index);

  @override
  Future<ResourceLoadResult<ReaderQualitySelector>> load(
    int index,
    CancellationScope cancellation,
    void Function(ResourceProgress progress) onProgress,
  ) async {
    var item = source.itemAt(index);
    if (item == null) {
      // 缩略图可能仍需要同一分页。只停止本次等待，释放解析队列给新落点。
      await Future.any<void>([
        source.ensureIndex(index),
        cancellation.whenCancelled.then<void>((_) {}),
      ]);
      cancellation.throwIfCancelled();
      item = source.itemAt(index);
    }
    if (item == null) {
      throw _MissingPage(
        source.snapshot.failure?.displayMessage ?? '无法加载第${index + 1}张图片所在的分页',
      );
    }
    final override = _refresh.remove(index);
    final refreshing = override != null;
    RequestContext? context;
    final result = switch (item.target) {
      DirectImageTarget(:final images) when session.offline => images,
      final target => await ImageResolver(session.executor!).resolve(
        target,
        cancellation,
        refresh: refreshing,
        onContext: (value) => context = value,
      ),
    };
    cancellation.throwIfCancelled();
    final choice = ReaderQualitySelector(
      result,
      override ?? quality(),
      context: context,
    );
    final selected = choice.image;
    if (refreshing && selected.url?.trim().isNotEmpty == true) {
      session.repository.refresh(
        ImageResourceDescriptor.fromImage(
          selected,
          ImageResourceVariant.reader,
        ),
        variant: ImageResourceVariant.reader,
      );
    }
    return ResourceLoadResult(choice);
  }
}
