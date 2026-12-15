import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/controller/global.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/database/tables/offline_cache.dart';
import 'package:catweb/data/demo_sites/safebooru_definition.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/offline/offline_cache_service.dart';
import 'package:catweb/data/offline/offline_manifest.dart';
import 'package:catweb/data/reader/reader_layout.dart';
import 'package:catweb/data/repositories/site_repository.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/network/runtime/site_runtime_factory.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:catweb/utils/void_image.dart';
import 'package:drift/native.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const lib = String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY');
  test('分页解析后下载，失败只补缺图，删除站点及临时缓存后仍可离线阅读', () async {
    await RustLib.init(externalLibrary: ExternalLibrary.open(lib));
    addTearDown(RustLib.dispose);
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final url = 'http://127.0.0.1:${server.port}';
    final requests = <String>[];
    var fail = true;
    server.listen((request) async {
      final path = request.uri.path;
      if (path == '/index.php') {
        final index = request.uri.queryParameters['pid'];
        requests.add('page-$index-${request.uri.queryParameters['tags']}');
        request.response.write(
          '<posts count="2"><post id="$index" preview_url="$url/preview" sample_url="$url/default" file_url="$url/raw$index" width="1" height="1" source="test"/></posts>',
        );
      } else {
        requests.add(path);
        if (path == '/raw1' && fail) {
          request.response.statusCode = 403;
        } else {
          request.response.headers.contentType = ContentType('image', 'gif');
          request.response.add(voidImageData);
        }
      }
      await request.response.close();
    });

    final folder = await Directory.systemTemp.createTemp();
    addTearDown(() => folder.delete(recursive: true));
    final db = AppDataBase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final globals = await GlobalService().init(documentDirectory: folder.path);
    addTearDown(globals.dispose);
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
        cacheForSite: globals.cacheForSite,
        imageConcurrency: () => 1,
        cookieJarDao: db.cookieJarDao,
      ),
    );
    addTearDown(sites.dispose);
    final rule = buildSafebooruDefinition('fixture');
    final parser = rule.parsers.first;
    final local = rule.copyWith(
      meta: rule.meta.copyWith(baseUrl: '$url/'),
      parsers: [
        parser.copyWith(
          config: parser.config.copyWith(
            selectors: {
              ...parser.config.selectors,
              ParserSelectorKey.countPerPage: const SelectorRule(
                selector: '1',
                queryType: SelectorQueryType.xpath,
              ),
            },
          ),
        ),
        rule.parsers.last,
      ],
    );
    await db.webDao.insert(
      WebTableCompanion.insert(blueprint: jsonEncode(local), env: '{}'),
    );
    final site = (await db.webDao.getAll()).single;
    final dao = db.offlineCacheDao;
    final cache = OfflineCacheService(dao, sites, folder.path);
    await cache.init();
    addTearDown(cache.dispose);
    final task = createOfflineTask(
      uuid: site.uuid,
      siteName: 'local',
      title: 'fixture',
      source: OfflineSource(
        'safebooru-posts',
        'safebooru-reader',
        RequestContext(),
        {'search': 'cats'},
      ),
      quality: ImageQuality.original,
      layout: const ReaderLayout(ReaderDirection.ttb, ReaderDisplayType.single),
    );
    await cache.submit(task);
    Future<OfflineTask> until(OfflineStatus status) => dao
        .watchAll()
        .map((rows) => rows.single)
        .firstWhere((t) => t.status == status)
        .timeout(const Duration(seconds: 8));
    final partial = await until(OfflineStatus.failed);
    expect(partial.completed, 1, reason: '${partial.message} $requests');
    expect(requests.take(2), ['page-0-cats', 'page-1-cats']);
    expect(partial.total, 2);
    final partialReader = await cache.open(partial);
    expect(partialReader.source.snapshot.length, 2);
    await partialReader.dispose();
    await cache.pause(task.id);
    final pageRequests = requests.where((e) => e.startsWith('page')).length;
    fail = false;
    cache.resume(partial);
    final complete = await until(OfflineStatus.complete);
    expect(complete.completed, 2);
    expect(complete.bytes, voidImageData.length * 2);
    expect(complete.source, isNull);
    expect(requests.where((e) => e == '/raw0'), hasLength(1));
    expect(
      requests.where((e) => e.startsWith('page')),
      hasLength(pageRequests),
    );
    expect(
      (await dao.pages(task.id))
          .every((p) => p.descriptor == null && p.target == null),
      isTrue,
    );
    await cache.stopSite(site.uuid);
    await db.webDao.remove(site);
    await globals.clearCache(site.uuid);
    await server.close(force: true);
    final reader = await cache.open(await dao.task(task.id));
    expect(reader.savedLayout!.continuous, isTrue);
    expect(reader.executor, isNull);
    for (var i = 0; i < 2; i++) {
      final image = reader.source.itemAt(i)!.preview!;
      final handle = reader.repository.acquire(
        ImageResourceDescriptor.fromImage(image, ImageResourceVariant.reader),
        variant: ImageResourceVariant.reader,
      );
      expect(await handle.result, voidImageData);
      await handle.release();
    }
    await reader.dispose();
    await cache.delete(task.id);
    expect(await dao.find(task.identity), isNull);
    expect(await dao.pages(task.id), isEmpty);
    expect(await cache.cover(complete).exists(), isFalse);
  }, skip: lib.isEmpty ? 'Build native library' : false);
}
