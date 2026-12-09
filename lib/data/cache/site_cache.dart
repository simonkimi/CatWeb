import 'dart:io';

import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:http_cache_drift_store/http_cache_drift_store.dart';
import 'package:path/path.dart' as p;
import 'package:synchronized/synchronized.dart';

/// 站点缓存大小，单位均为字节。
final class SiteCacheSize {
  const SiteCacheSize({required this.imageBytes, required this.documentBytes});

  /// 图片缓存目录内的文件大小，包含 SQLite 数据库及日志等存储开销。
  final int imageBytes;

  /// 网页内存缓存的正文与序列化响应头大小，与内存缓存容量的计算口径一致。
  final int documentBytes;

  int get totalBytes => imageBytes + documentBytes;
}

/// 按站点缓存标志覆盖默认保留时间。`standard` 保持 [options] 不变。
CacheOptions applySiteCacheFlag(CacheOptions options, SiteOptions site) {
  final stale = site.cacheMaxStale;
  if (stale == null) return options;
  return options.copyWith(maxStale: stale);
}

/// 一个站点专用的文档内存缓存和图片磁盘缓存。
///
/// 由全局服务持有，切换站点或重建会话时继续复用。
final class SiteCache {
  SiteCache({required String directory})
    : _documentStore = MemCacheStore(
        maxSize: 100 * 1024 * 1024,
        maxEntrySize: 10 * 1024 * 1024,
      ),
      _imageStore = _SiteImageCacheStore(Directory(directory)) {
    documentOptions = CacheOptions(
      store: _documentStore,
      policy: CachePolicy.noCache,
      maxStale: const Duration(days: 1),
    );
    imageOptions = CacheOptions(
      store: _imageStore,
      policy: CachePolicy.forceCache,
      priority: CachePriority.normal,
      maxStale: const Duration(days: 14),
    );
  }

  final MemCacheStore _documentStore;
  final _SiteImageCacheStore _imageStore;
  late final CacheOptions documentOptions;
  late final CacheOptions imageOptions;
  Future<void>? _disposeFuture;

  /// 查询当前站点的图片磁盘缓存和网页内存缓存大小。
  ///
  /// 返回查询期间的快照；并发下载可能使缓存大小继续变化。
  Future<SiteCacheSize> getSize() async {
    _ensureOpen();
    final sizes = await Future.wait([_imageStore.getSize(), _documentSize()]);
    return SiteCacheSize(imageBytes: sizes[0], documentBytes: sizes[1]);
  }

  Future<void> clear() async {
    _ensureOpen();
    await Future.wait([_documentStore.clean(), _imageStore.clearFiles()]);
  }

  void _ensureOpen() {
    if (_disposeFuture != null) {
      throw StateError('SiteCache is disposed');
    }
  }

  Future<int> _documentSize() async {
    final responses = await _documentStore.getFromPath(RegExp(''));
    return responses.fold<int>(
      0,
      (bytes, response) =>
          bytes +
          (response.content?.length ?? 0) +
          (response.headers?.length ?? 0),
    );
  }

  /// 等待站点请求退出后关闭；保留磁盘上的图片缓存。
  Future<void> dispose() => _disposeFuture ??= _closeStores();

  Future<void> _closeStores() async {
    await Future.wait([_documentStore.close(), _imageStore.close()]);
  }
}

/// Keeps the interceptor's store reference valid when its database is reset.
final class _SiteImageCacheStore extends CacheStore {
  _SiteImageCacheStore(this._directory)
    : _store = DriftCacheStore(databasePath: _directory.path);

  final Directory _directory;
  final Lock _lock = Lock();
  DriftCacheStore? _store;

  Future<T> _withStore<T>(Future<T> Function(DriftCacheStore) run) =>
      _lock.synchronized(() {
        final store = _store ??= DriftCacheStore(databasePath: _directory.path);
        return run(store);
      });

  Future<int> getSize() => _lock.synchronized(() async {
    var bytes = 0;
    if (!await _directory.exists()) return bytes;
    await for (final entity in _directory.list(followLinks: false)) {
      if (entity is File) {
        final stat = await entity.stat();
        if (stat.type == FileSystemEntityType.file) bytes += stat.size;
      }
    }
    return bytes;
  });

  Future<void> clearFiles() => _lock.synchronized(() async {
    await _closeStore();
    // Delete only this store's database and SQLite sidecars.
    final path = p.join(_directory.path, '${DriftCacheStore.tableName}.db');
    for (final suffix in ['-wal', '-shm', '-journal', '']) {
      try {
        await File('$path$suffix').delete();
      } on PathNotFoundException {
        // SQLite may already have removed the file while closing.
      }
    }
  });

  Future<void> _closeStore() async {
    final store = _store;
    if (store == null) return;
    _store = null;
    try {
      // DriftCacheStore 构造时会异步清理，先等待存储就绪再关闭连接。
      await store.clean(staleOnly: true);
    } finally {
      await store.close();
    }
  }

  @override
  Future<void> close() => _lock.synchronized(_closeStore);

  @override
  Future<void> clean({
    CachePriority priorityOrBelow = CachePriority.high,
    bool staleOnly = false,
  }) => _withStore(
    (store) =>
        store.clean(priorityOrBelow: priorityOrBelow, staleOnly: staleOnly),
  );

  @override
  Future<void> delete(String key, {bool staleOnly = false}) =>
      _withStore((store) => store.delete(key, staleOnly: staleOnly));

  @override
  Future<void> deleteFromPath(
    RegExp pathPattern, {
    Map<String, String?>? queryParams,
  }) => _withStore(
    (store) => store.deleteFromPath(pathPattern, queryParams: queryParams),
  );

  @override
  Future<bool> exists(String key) => _withStore((store) => store.exists(key));

  @override
  Future<CacheResponse?> get(String key) =>
      _withStore((store) => store.get(key));

  @override
  Future<List<CacheResponse>> getFromPath(
    RegExp pathPattern, {
    Map<String, String?>? queryParams,
  }) => _withStore(
    (store) => store.getFromPath(pathPattern, queryParams: queryParams),
  );

  @override
  Future<void> set(CacheResponse response) =>
      _withStore((store) => store.set(response));
}
