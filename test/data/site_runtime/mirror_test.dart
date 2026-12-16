import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/demo_sites/jmcomic_definition.dart';
import 'package:catweb/data/demo_sites/safebooru_definition.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/site_runtime/active_request_hosts.dart';
import 'package:catweb/data/site_runtime/request_resolver.dart';
import 'package:catweb/data/site_runtime/rule_risk.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/network/runtime/dio_http_transport.dart';
import 'package:catweb/network/runtime/mirror_router.dart';
import 'package:catweb/network/runtime/site_dio_factory.dart';
import 'package:catweb/network/runtime/site_session.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';

const api = MirrorGroup(
  id: 'Api',
  origins: ['https://a.test', 'https://b.test'],
);
const compiler = SiteCompiler();

ResolvedRequest resolve(
  String url, {
  String? group = 'api',
  Uri? overrideUri,
  RequestMethod method = RequestMethod.get,
  Map<String, String> origins = const {'api': 'https://a.test'},
}) => const RequestResolver().resolve(
  baseUri: Uri.parse('https://base.test/p/'),
  endpointId: 'list',
  source: 'main',
  request: RequestRule(
    url: url,
    method: method,
    mirrorGroup: group,
    headers: const {'X-Origin': r'${mirror:API}/'},
  ),
  cachePolicy: EndpointCachePolicy.noCache,
  variables: const {'h': 'https://a.test'},
  mirrors: origins,
  overrideUri: overrideUri,
);

void main() {
  test('schema 8 normalization, references, trust and risk', () {
    final jm = buildJmcomicDefinition('test');
    final options = jm.options.copyWith(
      mirrorGroups: [
        api.copyWith(
          origins: ['a.test', 'https://A.test/', 'http://b.test:90/'],
        ),
        const MirrorGroup(id: 'cdn', origins: ['a.test']),
      ],
    );
    final site = compiler.compileJson(
      jsonDecode(jsonEncode(jm.copyWith(options: options))),
    );
    expect(site.definition.options.mirrorGroups.first.origins, [
      'https://a.test',
      'http://b.test:90',
    ]);
    expect(site.definition.options.activeDomains, isEmpty);
    expect(
      site.trustedHosts,
      containsAll(['a.test', 'b.test', site.baseUri.host]),
    );
    expect(
      () => ensureActiveRequestHost(
        Uri.parse('https://other.test/'),
        site.trustedHosts,
      ),
      throwsA(isA<SiteRuntimeException>()),
    );
    final risk = assessRuleRisk(site.definition);
    expect(risk.level, RuleRisk.medium);
    expect(risk.reasons.single.message, '当前规则配置了多个镜像站点, 请确认这些镜像站点是否属于主站点');
    expect(
      assessRuleRisk(
        jm.copyWith(options: options.copyWith(disableSafeMode: true)),
      ).level,
      RuleRisk.high,
    );
    final invalid = throwsA(isA<SiteCompileException>());
    for (final group in [
      api.copyWith(id: 'cdn'),
      api.copyWith(id: 'missing'),
      api.copyWith(id: '!'),
      api.copyWith(probePath: '//other.test/'),
      api.copyWith(origins: []),
      for (final origin in [
        'https://a.test/p',
        'https://a.test?q',
        'https://a.test#f',
        'https://x@a.test',
        'file:///a',
      ])
        api.copyWith(origins: [origin]),
    ]) {
      expect(
        () => compiler.compile(
          jm.copyWith(
            options: options.copyWith(
              mirrorGroups: [group, options.mirrorGroups.last],
            ),
          ),
        ),
        invalid,
      );
    }
    expect(
      () => compiler.compile(
        jm.copyWith(options: options.copyWith(mirrorGroups: [api])),
      ),
      invalid,
    );
    final legacy = jsonDecode(
      jsonEncode(buildSafebooruDefinition('legacy')),
      reviver: (key, value) {
        if (value is Map) {
          value.remove('mirrorGroups');
          value.remove('mirrorGroup');
        }
        return value;
      },
    );
    expect(
      compiler.compileJson(legacy).definition.options.mirrorGroups,
      isEmpty,
    );
  });

  test('only relative requests and relative cursors retain explicit group', () {
    expect(
      resolve('book', group: null).uri.toString(),
      'https://base.test/p/book',
    );
    expect(resolve('book').uri.toString(), 'https://a.test/book');
    expect(
      resolve('/book', overrideUri: Uri.parse('next?x=2')).uri.toString(),
      'https://a.test/next?x=2',
    );
    for (final url in [r'${h}/book', '//a.test/book', 'https://a.test/book']) {
      final request = resolve(url);
      expect(request.mirrorGroup, isNull);
      expect(request.uri.toString(), 'https://a.test/book');
    }
    expect(
      resolve(
        '/book',
        overrideUri: Uri.parse('https://a.test/next'),
      ).mirrorGroup,
      isNull,
    );
  });

  test('first ready, cooldown, cancellation and stale results', () async {
    final slow = Completer<bool>();
    final cancel = CancellationScope();
    var now = DateTime.utc(2026);
    final router = MirrorRouter(
      [
        api,
        const MirrorGroup(id: 'img', origins: ['https://c.test']),
      ],
      now: () => now,
      probe: (uri) => uri.host == 'b.test' ? Future.value(true) : slow.future,
    );
    addTearDown(router.dispose);
    final first = await router.choose('API', {}, cancel);
    expect(first.origin, api.origins.last);
    final other = CancellationScope();
    final waiting = router.choose('img', {}, other);
    other.cancel();
    await expectLater(waiting, throwsA(isA<CancellationException>()));
    slow.complete(true);
    await router.waitAll(cancel);
    router.report(first, success: false);
    final second = await router.choose('api', {}, cancel);
    expect(second.origin, api.origins.first);
    router.report(second, success: true);
    router.report(first, success: true);
    expect(router.snapshot()['api'], second.origin);
    router.report(await router.choose('api', {}, cancel), success: false);
    now = now.add(const Duration(seconds: 31));
    expect(
      (await router.choose('api', {second.origin}, cancel)).origin,
      first.origin,
    );
    expect(router.snapshot()['img'], 'https://c.test');
  });

  test(
    'six probes at a time, all failed falls back to configuration order',
    () async {
      var active = 0;
      var maximum = 0;
      final router = MirrorRouter(
        [
          api.copyWith(
            origins: [for (var i = 0; i < 15; i++) 'https://host$i.test'],
          ),
        ],
        probe: (uri) async {
          active++;
          if (active > maximum) maximum = active;
          await Future<void>.delayed(Duration.zero);
          active--;
          return false;
        },
      );
      addTearDown(router.dispose);
      expect(
        (await router.choose('api', {}, CancellationScope())).origin,
        'https://host0.test',
      );
      expect(maximum, 6);
    },
  );

  test(
    'live local transport and images switch separately and rebuild headers',
    () async {
      final origins = <String>[];
      final calls = <String>[];
      final probes = <String>[];
      final addresses = <String>[];
      for (final i in [0, 1]) {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        final origin = 'http://127.0.0.1:${server.port}';
        origins.add(origin);
        server.listen((r) async {
          final path = r.uri.path;
          if (path == '/probe') {
            probes.add('$i ${r.method}');
            expect(r.headers.value('x-fixed'), isNull);
            expect(r.headers.value('cookie'), isNull);
            r.response.statusCode = i == 1
                ? 503
                : r.method == 'HEAD'
                ? 405
                : 403;
          } else {
            calls.add('$i $path');
            addresses.add(r.headers.value('x-fixed')!);
            if (path == '/page') {
              expect(r.headers.value('x-origin'), '$origin/');
            }
            if (i == 0 || path == '/write') {
              r.response.statusCode = 502;
            } else {
              r.response.write('ok');
            }
          }
          await r.response.close();
        });
      }
      final site = SiteDefinition(
        schemaVersion: 8,
        meta: const SiteMeta(
          id: 's',
          name: 'site',
          baseUrl: 'https://base.test/',
        ),
        options: SiteOptions(
          mirrorGroups: [
            for (final id in ['api', 'cdn'])
              MirrorGroup(id: id, origins: origins, probePath: '/probe'),
          ],
          headers: const [
            DomainValueRule(
              mode: DomainMatchMode.all,
              value: r'X-Fixed=${mirror:api}',
            ),
          ],
        ),
      );
      final cache = CacheOptions(
        store: MemCacheStore(),
        policy: CachePolicy.noCache,
      );
      final clients = const SiteDioFactory().create(
        definition: site,
        cookieJar: CookieJar(),
        documentCacheOptions: cache,
        imageCacheOptions: cache,
        siteId: site.meta.id,
      );
      final session = SiteSession(
        definition: site,
        siteId: site.meta.id,
        parser: const UnavailableParserEngine(),
        environment: InMemoryEnvironmentStore(),
        documentDio: clients.document,
        imageDio: clients.image,
        documentCacheOptions: cache,
        imageCacheOptions: cache,
        imageConcurrency: 3,
        safeMode: true,
      );
      addTearDown(session.dispose);
      final router = session.mirrors;
      final transport = DioHttpTransport(
        dio: clients.document,
        cacheOptions: cache,
        allowedHosts: session.site.trustedHosts,
        mirrors: router,
        retryPolicy: const TransportRetryPolicy(baseDelay: Duration.zero),
      );
      final cancel = CancellationScope();
      await router.waitAll(cancel);
      expect(probes, containsAll(['0 HEAD', '0 GET']));
      final request = resolve('/page', origins: session.site.defaultMirrors);
      expect((await transport.send(request, cancel)).bodyText, 'ok');
      expect(router.snapshot(), {'api': origins.last, 'cdn': origins.first});
      await transport.send(request, cancel);
      expect(calls, ['0 /page', '1 /page', '1 /page']);
      expect(addresses, [origins.first, origins.last, origins.last]);
      await expectLater(
        transport.send(
          resolve(
            '/write',
            method: RequestMethod.post,
            origins: session.site.defaultMirrors,
          ),
          cancel,
        ),
        throwsA(isA<TransportException>()),
      );
      expect(calls.where((v) => v.endsWith('/write')).length, 1);
      final image = ImageResourceDescriptor.fromUrl(r'${mirror:cdn}/img');
      final handle = session.images.acquire(image);
      expect(utf8.decode(await handle.result), 'ok');
      await handle.release();
      expect(calls.sublist(4), ['0 /img', '1 /img']);
      expect(router.snapshot()['cdn'], origins.last);
      expect(addresses.last, origins.last);
    },
  );
}
