import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/controller/global.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/database/tables/offline_cache.dart';
import 'package:catweb/data/demo_sites/safebooru_definition.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/offline/offline_cache_service.dart';
import 'package:catweb/data/offline/offline_manifest.dart';
import 'package:catweb/data/reader/reader_layout.dart';
import 'package:catweb/data/repositories/site_repository.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/network/runtime/site_runtime_factory.dart';
import 'package:catweb/utils/void_image.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('两个规则 ID 相同的站点按数据库 UUID 独立限流，A1 和 A2 合计 3，B 独享 3', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final url = 'http://127.0.0.1:${server.port}';
    final release = Completer<void>();
    final firstStarted = Completer<void>();
    final saturated = Completer<void>();
    final active = <String, int>{};
    final peaks = <String, int>{};
    final started = <String>[];
    server.listen((request) async {
      final book = request.uri.pathSegments.first;
      final site = book[0];
      started.add(book);
      if (book == 'A1' && !firstStarted.isCompleted) firstStarted.complete();
      final count = active[site] = (active[site] ?? 0) + 1;
      if (count > (peaks[site] ?? 0)) peaks[site] = count;
      if (!saturated.isCompleted &&
          (active['A'] ?? 0) >= 3 &&
          (active['B'] ?? 0) >= 3) {
        saturated.complete();
      }
      await release.future;
      active[site] = active[site]! - 1;
      request.response.headers.contentType = ContentType('image', 'gif');
      request.response.add(voidImageData);
      await request.response.close();
    });
    addTearDown(() => server.close(force: true));
    final dir = await Directory.systemTemp.createTemp();
    addTearDown(() => dir.delete(recursive: true));
    final db = AppDataBase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final global = await GlobalService().init(documentDirectory: dir.path);
    addTearDown(global.dispose);
    SharedPreferences.setMockInitialValues({});
    final settings = SettingService(await SharedPreferences.getInstance());
    addTearDown(settings.dispose);
    final sites = SiteService(
      setting: settings,
      repository: SiteRepository(
        webDao: db.webDao,
        cookieJarDao: db.cookieJarDao,
      ),
      runtimeFactory: SiteRuntimeFactory(
        cacheForSite: global.cacheForSite,
        imageConcurrency: () => 1,
        cookieJarDao: db.cookieJarDao,
      ),
    );
    addTearDown(sites.dispose);
    final rule = buildSafebooruDefinition('same');
    for (var i = 0; i < 2; i++) {
      await db.webDao.insert(
        WebTableCompanion.insert(
          blueprint: jsonEncode(
            rule.copyWith(meta: rule.meta.copyWith(baseUrl: '$url/')),
          ),
          env: '{}',
        ),
      );
    }
    final rows = await db.webDao.getAll();
    final dao = db.offlineCacheDao;
    final service = OfflineCacheService(dao, sites, dir.path);
    await service.init();
    addTearDown(service.dispose);
    addTearDown(() {
      if (!release.isCompleted) release.complete();
    });
    Future<OfflineTask> prepare(String book, int count) async {
      final task = createOfflineTask(
        uuid: rows[book.startsWith('A') ? 0 : 1].uuid,
        siteName: book[0],
        title: book,
        source: OfflineSource(
          'safebooru-posts',
          'safebooru-reader',
          RequestContext(),
          {'search': book},
        ),
        quality: ImageQuality.defaultQ,
        layout: const ReaderLayout(
          ReaderDirection.ltr,
          ReaderDisplayType.double,
        ),
      );
      await dao.add(task);
      await dao.manifest(task.id, [
        for (var i = 0; i < count; i++)
          OfflinePage(
            taskId: task.id,
            position: i,
            path: pagePath(task.id, i),
            quality: task.quality,
            geometry: '{}',
            descriptor: jsonEncode(ImageResult(url: '$url/$book/$i')),
          ),
      ]);
      return task;
    }

    final a1 = await prepare('A1', 2);
    final a2 = await prepare('A2', 4);
    final b = await prepare('B', 5);
    // A partially written file must be repaired before resumed progress counts it.
    final broken = (await dao.pages(b.id)).first;
    await dao.save(broken.copyWith(size: Value(voidImageData.length)));
    final file = File('${dir.path}/${broken.path}');
    await file.create(recursive: true);
    await file.writeAsBytes([1, 2, 3]);
    service.resume(a1);
    await firstStarted.future.timeout(const Duration(seconds: 8));
    service.resume(a2);
    service.resume(await dao.task(b.id));
    await saturated.future.timeout(const Duration(seconds: 8));
    expect(active, {'A': 3, 'B': 3});
    expect(started.toSet(), {'A1', 'A2', 'B'});
    release.complete();
    await dao
        .watchAll()
        .firstWhere(
          (tasks) => tasks.every((t) => t.status == OfflineStatus.complete),
        )
        .timeout(const Duration(seconds: 8));
    expect(peaks, {'A': 3, 'B': 3});
    expect(started, hasLength(11));
    expect(await file.readAsBytes(), voidImageData);
    expect((await dao.task(b.id)).completed, 5);
    expect((await dao.task(b.id)).bytes, voidImageData.length * 5);
  });
}
