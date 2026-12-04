import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:catweb/data/controller/global.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/network/runtime/site_runtime_factory.dart';
import 'package:catweb/network/runtime/site_session.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory directory;
  late GlobalService global;
  late AppDataBase database;
  late HttpServer server;
  late String payload;
  late int networkRequests;
  final sessions = <SiteSession>[];

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('catweb_site_cache_');
    global = await GlobalService().init(documentDirectory: directory.path);
    database = AppDataBase.forTesting(NativeDatabase.memory());
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    payload = 'site A';
    networkRequests = 0;
    server.listen((request) async {
      networkRequests++;
      request.response.headers.contentType = ContentType.text;
      request.response.headers.set('cache-control', 'max-age=3600');
      request.response.write(payload);
      await request.response.close();
    });
  });

  tearDown(() async {
    for (final session in sessions.reversed) {
      await session.dispose();
    }
    sessions.clear();
    await global.dispose();
    await database.close();
    await server.close(force: true);
    // On Windows this also verifies that cache DB file handles were released.
    await directory.delete(recursive: true);
  });

  SiteSession openSite(String uuid) {
    final definition = SiteDefinition(
      schemaVersion: SiteDefinition.currentSchemaVersion,
      meta: SiteMeta(
        id: 'same-rule-id',
        name: 'Same site definition',
        baseUrl: 'http://127.0.0.1:${server.port}',
      ),
      parsers: const [ParserRule(id: 'text', kind: EndpointKind.reader)],
      endpoints: const [
        EndpointRule(
          id: 'document',
          name: 'Document',
          source: EndpointSource.fetch(
            request: RequestRule(method: RequestMethod.get, url: '/document'),
            parserId: 'text',
            cachePolicy: EndpointCachePolicy.cacheFirst,
          ),
          config: EndpointConfig.reader(),
        ),
      ],
    );
    final session =
        SiteRuntimeFactory(
          cacheForSite: global.cacheForSite,
          imageConcurrency: () => 2,
          cookieJarDao: database.cookieJarDao,
        ).create(
          definition: definition,
          entity: WebTableData(
            id: sessions.length + 1,
            uuid: uuid,
            blueprint: jsonEncode(definition.toJson()),
            env: '{}',
            favicon: Uint8List(0),
            lastOpen: 0,
            settings: '{}',
            loginCookies: '',
          ),
          parser: const _TextParser(),
          environment: InMemoryEnvironmentStore(),
        );
    sessions.add(session);
    return session;
  }

  Future<String> document(SiteSession session, {bool refresh = false}) async {
    final result = await session.execute<String>(
      SiteOperation(
        endpointId: 'document',
        cacheDirective: refresh
            ? CacheDirective.refresh
            : CacheDirective.normal,
      ),
      CancellationScope(),
    );
    return result.data;
  }

  Future<String> image(SiteSession session) async {
    final handle = session.images.acquire(
      ImageResourceDescriptor.fromUrl(
        'http://127.0.0.1:${server.port}/image',
        cacheKey: 'same-image-key',
      ),
    );
    try {
      return utf8.decode(await handle.result);
    } finally {
      await handle.release();
    }
  }

  test('creates and reuses caches lazily with existing policies', () async {
    expect(
      Directory(p.join(directory.path, 'site_cache')).existsSync(),
      isFalse,
    );
    final cache = global.cacheForSite('site-a');
    expect(global.cacheForSite('site-a'), same(cache));
    expect(global.cacheForSite('site-b'), isNot(same(cache)));
    expect(
      Directory(p.join(directory.path, 'site_cache', 'site-a')).existsSync(),
      isTrue,
    );
    expect(cache.documentOptions.policy, CachePolicy.noCache);
    expect(cache.documentOptions.maxStale, const Duration(days: 1));
    expect(cache.imageOptions.policy, CachePolicy.forceCache);
    expect(cache.imageOptions.maxStale, const Duration(days: 14));

    final disposing = global.dispose();
    expect(global.dispose(), same(disposing));
    expect(() => global.cacheForSite('site-c'), throwsStateError);
    await disposing;
    await expectLater(cache.getSize(), throwsStateError);
    await expectLater(global.getCacheSize('site-a'), throwsStateError);
  });

  test(
    'isolates identical URLs, rule IDs and image keys across sites',
    () async {
      final siteA = openSite('site-a');
      expect(await document(siteA), 'site A');
      expect(await image(siteA), 'site A');
      expect(networkRequests, 2);
      await siteA.dispose();

      payload = 'site B';
      final siteB = openSite('site-b');
      expect(await document(siteB), 'site B');
      expect(await image(siteB), 'site B');
      expect(networkRequests, 4);

      final reopenedA = openSite('site-a');
      expect(await document(reopenedA), 'site A');
      expect(await image(reopenedA), 'site A');
      expect(networkRequests, 4);

      final cacheB = global.cacheForSite('site-b');
      await cacheB.documentOptions.store!.clean();
      await cacheB.imageOptions.store!.clean();
      expect(await document(reopenedA), 'site A');
      expect(await image(reopenedA), 'site A');
      expect(networkRequests, 4);

      payload = 'site B reloaded';
      expect(await document(siteB), payload);
      expect(await image(siteB), payload);
      expect(networkRequests, 6);

      await reopenedA.dispose();
      await global.cacheForSite('site-a').dispose();
      expect(await document(siteB), payload);
      expect(await image(siteB), payload);
      expect(networkRequests, 6);
    },
  );

  test(
    'preserves image caches across restarts without using the legacy DB',
    () async {
      final legacy = File(p.join(directory.path, 'dio_cache.db'));
      await legacy.writeAsString('untouched legacy cache');
      final siteA = openSite('site-a');
      expect(await image(siteA), 'site A');
      await siteA.dispose();
      payload = 'site B';
      final siteB = openSite('site-b');
      expect(await image(siteB), 'site B');
      await siteB.dispose();
      await global.dispose();

      global = await GlobalService().init(documentDirectory: directory.path);
      final sizeAfterRestart = await global.getCacheSize('site-a');
      expect(sizeAfterRestart.imageBytes, greaterThan(0));
      expect(sizeAfterRestart.documentBytes, 0);
      payload = 'new network response';
      expect(await image(openSite('site-a')), 'site A');
      expect(await image(openSite('site-b')), 'site B');
      expect(networkRequests, 2);
      expect(await legacy.readAsString(), 'untouched legacy cache');
    },
  );

  test('refreshes only the requested site document cache', () async {
    final siteA = openSite('site-a');
    expect(await document(siteA), 'site A');
    payload = 'site B';
    final siteB = openSite('site-b');
    expect(await document(siteB), 'site B');
    payload = 'updated site A';
    expect(await document(siteA, refresh: true), payload);
    expect(await document(siteA), payload);
    expect(await document(siteB), 'site B');
    expect(networkRequests, 3);
  });

  test('reports separate image and document sizes for each site', () async {
    final cacheA = global.cacheForSite('site-a');
    expect((await cacheA.getSize()).documentBytes, 0);
    final siteA = openSite('site-a');
    payload = '网页与图片 🌐';
    await document(siteA);
    await image(siteA);
    final sizeA = await global.getCacheSize('site-a');
    expect(sizeA.imageBytes, greaterThan(0));
    final cachedDocument = (await cacheA.documentOptions.store!.getFromPath(
      RegExp(''),
    )).single;
    expect(
      sizeA.documentBytes,
      utf8.encode(payload).length + cachedDocument.headers!.length,
    );
    expect(sizeA.totalBytes, sizeA.imageBytes + sizeA.documentBytes);

    final siteB = openSite('site-b');
    payload = List.filled(4096, '较大的站点 B 内容').join();
    await document(siteB);
    await image(siteB);
    final sizeB = await global.getCacheSize('site-b');
    expect(sizeB.documentBytes, greaterThan(sizeA.documentBytes));
    expect(sizeB.imageBytes, greaterThan(sizeA.imageBytes));
    final unchangedA = await global.getCacheSize('site-a');
    expect(unchangedA.imageBytes, sizeA.imageBytes);
    expect(unchangedA.documentBytes, sizeA.documentBytes);

    await cacheA.documentOptions.store!.clean();
    expect((await cacheA.getSize()).documentBytes, 0);
    expect(
      (await global.getCacheSize('site-b')).documentBytes,
      sizeB.documentBytes,
    );
    expect(networkRequests, 4);
  });

  test(
    'updates document size when an existing cache entry is replaced',
    () async {
      final site = openSite('site-a');
      payload = List.filled(100, '网页 🌐').join();
      await document(site);
      final before = await global.getCacheSize('site-a');
      payload = '小';
      await document(site, refresh: true);
      final after = await global.getCacheSize('site-a');
      final cachedDocument =
          (await global
                  .cacheForSite('site-a')
                  .documentOptions
                  .store!
                  .getFromPath(RegExp('')))
              .single;
      expect(
        after.documentBytes,
        utf8.encode(payload).length + cachedDocument.headers!.length,
      );
      expect(after.documentBytes, lessThan(before.documentBytes));
    },
  );
  test('clears both caches for one site while its session is open', () async {
    final siteA = openSite('site-a');
    expect(await document(siteA), 'site A');
    expect(await image(siteA), 'site A');
    final sizeA = await global.getCacheSize('site-a');
    expect(sizeA.imageBytes, greaterThan(0));
    expect(sizeA.documentBytes, greaterThan(0));

    payload = 'site B';
    final siteB = openSite('site-b');
    expect(await document(siteB), 'site B');
    expect(await image(siteB), 'site B');
    final sizeB = await global.getCacheSize('site-b');
    expect(networkRequests, 4);

    final clearing = global.clearCache('site-a');
    final clearedSize = global.getCacheSize('site-a');
    await clearing;
    final afterClear = await clearedSize;
    expect(afterClear.imageBytes, 0);
    expect(afterClear.documentBytes, 0);
    final imageDb = File(
      p.join(directory.path, 'site_cache', 'site-a', 'dio_cache.db'),
    );
    expect(imageDb.existsSync(), isFalse);
    await global.clearCache('site-a');
    expect((await global.getCacheSize('site-a')).totalBytes, 0);

    final unchangedSizeB = await global.getCacheSize('site-b');
    expect(unchangedSizeB.imageBytes, sizeB.imageBytes);
    expect(unchangedSizeB.documentBytes, sizeB.documentBytes);
    expect(await document(siteB), 'site B');
    expect(await image(siteB), 'site B');
    expect(networkRequests, 4);

    payload = 'site A after clearing';
    expect(await document(siteA), payload);
    expect(await image(siteA), payload);
    expect(networkRequests, 6);
    final newSizeA = await global.getCacheSize('site-a');
    expect(newSizeA.imageBytes, greaterThan(0));
    expect(newSizeA.documentBytes, greaterThan(0));
  });
}

final class _TextParser implements ParserEngine {
  const _TextParser();

  @override
  Future<ParsedPayload<T>> parse<T>(
    ParseJob<T> job,
    CancellationScope cancellation,
  ) async => ParsedPayload(data: job.response.bodyText as T);

  @override
  Future<ParsedPayload<T>> runPage<T>(
    PageScriptJob<T> job,
    CancellationScope cancellation,
  ) async => throw UnimplementedError();
}
