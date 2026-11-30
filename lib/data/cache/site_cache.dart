import 'dart:io';

import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:http_cache_drift_store/http_cache_drift_store.dart';

/// 站点缓存大小，单位均为字节。
final class SiteCacheSize {
  const SiteCacheSize({required this.imageBytes, required this.documentBytes});

  /// 图片缓存目录内的文件大小，包含 SQLite 数据库及日志等存储开销。
  /// 清理缓存条目后，数据库文件不一定立即缩小。
  final int imageBytes;

  /// 网页内存缓存的正文与序列化响应头大小，与内存缓存容量的计算口径一致。
  final int documentBytes;

  int get totalBytes => imageBytes + documentBytes;
}

/// 一个站点专用的文档内存缓存和图片磁盘缓存。
///
/// 由全局服务持有，切换站点或重建会话时继续复用。
final class SiteCache {
  SiteCache({required String directory})
    : _directory = Directory(directory),
      _documentStore = MemCacheStore(
        maxSize: 100 * 1024 * 1024,
        maxEntrySize: 10 * 1024 * 1024,
      ),
      _imageStore = DriftCacheStore(databasePath: directory) {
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

  final Directory _directory;
  final MemCacheStore _documentStore;
  final DriftCacheStore _imageStore;
  late final CacheOptions documentOptions;
  late final CacheOptions imageOptions;
  Future<void>? _disposeFuture;

  /// 查询当前站点的图片磁盘缓存和网页内存缓存大小。
  ///
  /// 返回查询期间的快照；并发下载可能使缓存大小继续变化。
  Future<SiteCacheSize> getSize() async {
    if (_disposeFuture != null) {
      throw StateError('SiteCache is disposed');
    }
    final sizes = await Future.wait([_imageSize(), _documentSize()]);
    return SiteCacheSize(imageBytes: sizes[0], documentBytes: sizes[1]);
  }

  Future<int> _imageSize() async {
    var bytes = 0;
    await for (final entity in _directory.list(followLinks: false)) {
      if (entity is File) {
        // SQLite 临时文件可能在遍历期间消失；stat 对不存在的文件返回 notFound。
        final stat = await entity.stat();
        if (stat.type == FileSystemEntityType.file) {
          bytes += stat.size;
        }
      }
    }
    return bytes;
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
    await Future.wait([_documentStore.close(), _closeImageStore()]);
  }

  Future<void> _closeImageStore() async {
    try {
      // DriftCacheStore 构造时会异步清理，先等待存储就绪再关闭连接。
      await _imageStore.clean(staleOnly: true);
    } finally {
      await _imageStore.close();
    }
  }
}
