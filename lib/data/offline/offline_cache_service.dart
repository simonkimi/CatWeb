import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:dio/dio.dart' show DioException;
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../network/runtime/site_session.dart';
import '../controller/site.dart';
import '../controller/settings.dart';
import '../database/daos/offline_cache_dao.dart';
import '../database/database.dart';
import '../database/tables/offline_cache.dart';
import '../loading/cancellation.dart';
import '../media/image_repository.dart';
import '../models/ffi/result/base.dart';
import '../models/site_settings.dart';
import '../models/site_render_model.dart';
import '../reader/reader_layout.dart';
import '../reader/reader_session.dart';
import '../site_runtime/processor_fingerprint.dart';
import '../site_runtime/runtime_contracts.dart';
import '../site_runtime/rust_parser_engine.dart';
import '../site_runtime/site_compiler.dart';
import 'offline_manifest.dart';
import 'offline_reader.dart';
import 'site_cache_scheduler.dart';

const largeCacheWarning = '当前缓存数量较多，请注意站点下载额度、请求频率和缓存并发。';

OfflineTask createOfflineTask({
  required String uuid,
  required String siteName,
  required String title,
  required OfflineSource source,
  required ImageQuality quality,
  required ReaderLayout layout,
  int? total,
}) {
  return OfflineTask(
    id: const Uuid().v4(),
    siteUuid: uuid,
    siteName: siteName,
    title: title,
    identity: processorFingerprint([uuid, source.toJson(), quality.name]),
    quality: quality.name,
    direction: layout.direction.name,
    displayMode: layout.type.name,
    source: jsonEncode(source.toJson()),
    status: OfflineStatus.queued,
    created: DateTime.now().millisecondsSinceEpoch,
    total: total,
    completed: 0,
    bytes: 0,
  );
}

final class _SiteQueue {
  _SiteQueue(int limit) : downloads = SiteCacheScheduler(limit);
  final scans = SiteCacheScheduler(1);
  final SiteCacheScheduler downloads;
}

final class _Run {
  _Run(this.uuid);
  final String uuid;
  final scope = CancellationScope();
  late final Future<void> done;
}

/// Lives at application scope. Each run has its own session so closing a reader
/// or replacing the active site cannot cancel queued work.
final class OfflineCacheService {
  OfflineCacheService(this.dao, this.sites, this.directory, {this.notify});
  final OfflineCacheDao dao;
  final SiteService sites;
  final String directory;
  final void Function(String)? notify;
  final _saved = StreamController<OfflinePage>.broadcast();
  final _queues = <String, _SiteQueue>{};
  final _runs = <String, _Run>{};
  final _deleting = <String>{};
  late final StreamSubscription<List<WebTableData>> _subscription;
  bool _disposed = false;
  int get _limit => sites.setting.cacheConcurrency.value;

  Future<void> init() async {
    await dao.recover();
    sites.setting.cacheConcurrency.addListener(_resize);
    _subscription = sites.repository.watchAll().listen((rows) {
      final ids = rows.map((r) => r.uuid).toSet();
      for (final run in _runs.values.toList()) {
        if (!ids.contains(run.uuid)) run.scope.cancel();
      }
    });
  }

  void _resize() {
    for (final queue in _queues.values) {
      queue.downloads.limit = _limit;
    }
  }

  Future<void> submit(OfflineTask task) async {
    await dao.add(task);
    resume(task);
  }

  void resume(OfflineTask task) {
    if (_disposed ||
        task.source == null ||
        _deleting.contains(task.id) ||
        _runs.containsKey(task.id)) {
      return;
    }
    final run = _Run(task.siteUuid);
    _runs[task.id] = run;
    final queue = _queues.putIfAbsent(task.siteUuid, () => _SiteQueue(_limit));
    run.done = _execute(task, queue, run.scope).whenComplete(() {
      _runs.remove(task.id);
      if (!_runs.values.any((r) => r.uuid == task.siteUuid)) {
        _queues.remove(task.siteUuid);
      }
    });
    unawaited(
      run.done.catchError((Object _) {
        notify?.call('缓存状态保存失败，请检查存储空间');
      }),
    );
  }

  Future<void> pause(String id) async {
    final run = _runs[id];
    run?.scope.cancel();
    await run?.done;
  }

  Future<void> stopSite(String uuid) async {
    await Future.wait([
      for (final entry in _runs.entries.toList())
        if (entry.value.uuid == uuid) pause(entry.key),
    ]);
  }

  Future<void> delete(String id) async {
    if (!_deleting.add(id)) return;
    try {
      await pause(id);
      final folder = Directory(p.join(directory, id));
      if (await folder.exists()) await folder.delete(recursive: true);
      await dao.remove(id);
    } finally {
      _deleting.remove(id);
    }
  }

  Future<ReaderSession> open(OfflineTask task) async {
    final pages = await dao.pages(task.id);
    if (pages.isEmpty) throw const SiteRuntimeException('暂无可阅读的图片');
    return OfflineReaderSource(directory, pages).session(task, _saved.stream);
  }

  File cover(OfflineTask task) =>
      File(p.join(directory, pagePath(task.id, task.cover!)));

  Future<SiteSession> _session(String uuid) async {
    final entity = (await sites.repository.getAll())
        .where((s) => s.uuid == uuid)
        .firstOrNull;
    if (entity == null) throw const SiteRuntimeException('原站点已删除');
    final active = sites.currentSite;
    final values = active?.dbEntity.uuid == uuid
        ? active!.session.variables.current
        : SiteRenderConfigModel.decodeEnvironment(entity.env);
    return sites.runtimeFactory.create(
      definition: const SiteCompiler()
          .compileJson(jsonDecode(entity.blueprint))
          .definition,
      entity: entity,
      parser: const RustParserEngine(),
      environment: InMemoryEnvironmentStore(values),
      safeMode: SiteSettings.parse(entity.settings)
          .cookieProtection(sites.setting),
      // The per-site scheduler owns the live limit, not the online reader.
      imageConcurrencyOverride: 10,
    );
  }

  Future<void> _execute(
    OfflineTask task,
    _SiteQueue queue,
    CancellationScope scope,
  ) async {
    SiteSession? session;
    final id = task.id;
    try {
      await dao.status(id, OfflineStatus.queued);
      final source = OfflineSource.decode(task.source!);
      var pages = await dao.pages(id);
      scope.throwIfCancelled();
      if (pages.isEmpty) {
        await queue.scans.run(scope, 1, (_) async {
          await dao.status(id, OfflineStatus.scanning);
          final runtime = session = await _session(task.siteUuid);
          var warned = (task.total ?? 0) > 1000;
          pages = await source.scan(runtime.executor, task, scope, (
            found,
            total,
            resolved,
          ) async {
            if (!warned && (found > 1000 || (total ?? 0) > 1000)) {
              warned = true;
              notify?.call(largeCacheWarning);
            }
            await dao.status(
              id,
              OfflineStatus.scanning,
              resolved == null ? '已找到 $found 张图片' : '正在解析地址 $resolved/$total',
            );
          });
          scope.throwIfCancelled();
          await dao.manifest(id, pages);
        });
      } else if (task.completed > 0) {
        await _checkFiles(id, pages, scope);
      }
      scope.throwIfCancelled();
      final runtime = session ??= await _session(task.siteUuid);
      await Directory(p.join(directory, id)).create(recursive: true);
      final pending = pages.where((page) => page.size == null).toList();
      await dao.status(id, OfflineStatus.downloading);
      int failed = 0;
      await queue.downloads.run(scope, pending.length, (i) async {
        final page = pending[i];
        try {
          final result = await _download(task, source, runtime, page, scope);
          await dao.save(result);
          if (_saved.hasListener) _saved.add(result);
        } on CancellationException {
          rethrow;
        } on FileSystemException {
          rethrow;
        } catch (_) {
          scope.throwIfCancelled();
          failed++;
          await dao.save(page.copyWith(error: const Value('图片下载失败')));
        }
      });
      if (failed == 0) {
        await dao.finish(id);
      } else {
        await dao.status(id, OfflineStatus.failed, '$failed 张图片下载失败');
      }
    } catch (error) {
      if (scope.isCancelled) {
        await dao.status(id, OfflineStatus.paused);
      } else {
        await dao.status(id, OfflineStatus.failed, switch (error) {
          FileSystemException() => '文件写入失败，请检查存储空间',
          SiteRuntimeException(:final message) => message,
          _ => '缓存失败，请检查网络或站点配置后重试',
        });
      }
    } finally {
      await session?.dispose();
    }
  }

  // Reconcile interrupted tasks without fetching any already saved images.
  Future<void> _checkFiles(
    String id,
    List<OfflinePage> pages,
    CancellationScope scope,
  ) async {
    final missing = <OfflinePage>[];
    final retained = <OfflinePage>[];
    for (final page in pages) {
      if (page.size == null) continue;
      scope.throwIfCancelled();
      final stat = await File(p.join(directory, page.path)).stat();
      if (stat.type == FileSystemEntityType.file && stat.size == page.size) {
        retained.add(page);
      } else {
        final reset = page.copyWith(size: const Value(null));
        pages[page.position] = reset;
        missing.add(reset);
      }
    }
    if (missing.isNotEmpty) await dao.repairProgress(id, missing, retained);
  }

  Future<OfflinePage> _download(
    OfflineTask task,
    OfflineSource source,
    SiteSession session,
    OfflinePage page,
    CancellationScope scope,
  ) async {
    Uint8List bytes;
    try {
      bytes = await _bytes(
        session.images,
        page,
        scope,
        refresh: page.error != null,
      );
    } catch (error) {
      scope.throwIfCancelled();
      if (error is DioException &&
          !const {401, 403, 404, 410}.contains(error.response?.statusCode)) {
        rethrow;
      }
      page = await source.refresh(session.executor, task, page, scope);
      bytes = await _bytes(session.images, page, scope, refresh: true);
    }
    scope.throwIfCancelled();
    final path = p.join(directory, page.path);
    final tmp = File('$path.part');
    try {
      await tmp.writeAsBytes(bytes);
      scope.throwIfCancelled();
      await tmp.rename(path);
    } finally {
      if (await tmp.exists()) await tmp.delete();
    }
    return page.copyWith(size: Value(bytes.length), error: const Value(null));
  }

  Future<Uint8List> _bytes(
    ImageRepository repository,
    OfflinePage page,
    CancellationScope scope, {
    required bool refresh,
  }) async {
    scope.throwIfCancelled();
    final image = ImageResult.fromJson(jsonDecode(page.descriptor!));
    const variant = ImageResourceVariant.reader;
    final descriptor = ImageResourceDescriptor.fromImage(image, variant);
    if (refresh) repository.refresh(descriptor, variant: variant);
    final handle = repository.acquire(descriptor, variant: variant);
    final unlink = scope.onCancel((_) {
      unawaited(handle.release());
    });
    try {
      final bytes = await handle.result;
      scope.throwIfCancelled();
      // A successful HTTP response can contain an error document.
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      try {
        final info = await ui.ImageDescriptor.encoded(buffer);
        info.dispose();
      } finally {
        buffer.dispose();
      }
      return bytes;
    } finally {
      unlink();
      await handle.release();
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    sites.setting.cacheConcurrency.removeListener(_resize);
    await _subscription.cancel();
    await Future.wait(_runs.keys.toList().map(pause));
    await _saved.close();
  }
}
