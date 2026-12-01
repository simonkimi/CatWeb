import 'dart:io';

import 'package:catweb/data/cache/site_cache.dart';
import 'package:catweb/data/translation/site_translation_service.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class GlobalService {
  final Map<String, SiteCache> _siteCaches = {};
  late final String _cacheDirectory;
  Future<void>? _disposeFuture;
  late final SiteTranslationService translations;

  Future<GlobalService> init({
    String? documentDirectory,
    ValueChanged<String>? onTranslationError,
  }) async {
    final directory = documentDirectory ?? await getDocumentDir();
    _cacheDirectory = p.join(directory, 'site_cache');
    translations = SiteTranslationService(
      directory: p.join(directory, 'site_translations'),
      onError: onTranslationError,
    );
    return this;
  }

  /// 按数据库站点 UUID 懒创建缓存，不使用可编辑的规则 ID 或域名。
  SiteCache cacheForSite(String uuid) {
    if (_disposeFuture != null) {
      throw StateError('GlobalService is disposed');
    }
    return _siteCaches.putIfAbsent(
      uuid,
      () => SiteCache(directory: p.join(_cacheDirectory, uuid)),
    );
  }

  /// 获取指定数据库站点 UUID 的缓存大小，图片与网页分别以字节返回。
  Future<SiteCacheSize> getCacheSize(String uuid) async =>
      cacheForSite(uuid).getSize();

  Future<void> clearCache(String uuid) async => cacheForSite(uuid).clear();

  /// 应在所有站点会话退出后调用。
  Future<void> dispose() => _disposeFuture ??= _closeCaches();

  Future<void> _closeCaches() async {
    final caches = _siteCaches.values.toList(growable: false);
    _siteCaches.clear();
    await Future.wait(caches.map((cache) => cache.dispose()));
    await translations.dispose();
  }

  Future<String> getDocumentDir() async {
    final path = Platform.isWindows || Platform.isLinux
        ? await getApplicationSupportDirectory()
        : await getApplicationDocumentsDirectory();

    return path.path;
  }
}
