import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/network/runtime/dio_http_transport.dart';
import 'package:catweb/network/runtime/site_dio_factory.dart';
import 'package:catweb/network/runtime/site_session.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

/// Run after `cargo build`, with --dart-define=CATWEB_TEST_RUST_LIBRARY=/absolute/path/to/library.
void main() {
  const library = String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY');
  group(
    'Request processor FFI',
    skip: library.isEmpty
        ? 'Set CATWEB_TEST_RUST_LIBRARY after building Rust'
        : false,
    () {
      late HttpServer server;
      late StreamSubscription<HttpRequest> subscription;
      late String origin;
      late List<({String path, Map<String, String> headers})> requests;

      setUpAll(() async {
        await RustLib.init(externalLibrary: ExternalLibrary.open(library));
      });
      tearDownAll(RustLib.dispose);

      setUp(() async {
        requests = [];
        server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        origin = 'http://127.0.0.1:${server.port}';
        subscription = server.listen((request) async {
          final headers = <String, String>{};
          request.headers.forEach(
            (name, values) => headers[name] = values.join(','),
          );
          requests.add((path: request.uri.toString(), headers: headers));
          await request.drain<void>();
          if (request.uri.path == '/token') {
            request.response.write('fresh');
          } else if (request.uri.path == '/fail') {
            request.response.statusCode = 403;
            request.response.write('forbidden');
          } else {
            request.response.headers.contentType = ContentType.json;
            request.response.write(
              jsonEncode({
                'items': [
                  {'title': 'item'},
                ],
              }),
            );
          }
          await request.response.close();
        });
      });
      tearDown(() async {
        await subscription.cancel();
        await server.close(force: true);
      });

      SiteSession session({
        required String requestScript,
        String? pageScript,
        String path = '/outer?q=a%20b',
        EnvironmentStore? environment,
      }) {
        final definition = SiteDefinition(
          schemaVersion: SiteDefinition.currentSchemaVersion,
          meta: SiteMeta(id: 'test', name: 'Test', baseUrl: '$origin/'),
          options: SiteOptions(
            requestProcessor: NetworkProcessorOptions(
              enabled: true,
              targets: const [
                ProcessorTarget.document,
                ProcessorTarget.fetch,
                ProcessorTarget.image,
              ],
              script: requestScript,
            ),
            headers: const [
              DomainValueRule(mode: DomainMatchMode.all, value: 'X-Fixed=kept'),
              DomainValueRule(
                mode: DomainMatchMode.all,
                value: 'X-Token=fixed',
              ),
            ],
          ),
          parsers: const [
            ParserRule(
              id: 'list',
              kind: EndpointKind.list,
              config: ParserConfig(
                selectors: {
                  ParserSelectorKey.item: SelectorRule(
                    queryType: SelectorQueryType.jsonPath,
                    selector: r'$.items[*]',
                  ),
                  ParserSelectorKey.title: SelectorRule(
                    queryType: SelectorQueryType.self,
                    script: SelectorScript.javaScript(
                      source: r"return $var.get('token') + ':' + $var.get('local');",
                    ),
                  ),
                },
              ),
            ),
          ],
          endpoints: [
            EndpointRule(
              id: 'list',
              name: 'List',
              source: pageScript == null
                  ? EndpointSource.fetch(
                      main: PageRequestRule(
                        format: DocumentFormat.json,
                        request: RequestRule(
                          method: RequestMethod.get,
                          url: path,
                          headers: const {'X-Keep': 'request'},
                        ),
                      ),
                      parserId: 'list',
                    )
                  : EndpointSource.script(source: pageScript),
              config: const EndpointConfig.list(
                pagination: PaginationRule.none(),
              ),
            ),
          ],
        );
        final cookieJar = CookieJar();
        final cache = CacheOptions(
          store: MemCacheStore(),
          policy: CachePolicy.noCache,
        );
        final clients = const SiteDioFactory().create(
          definition: definition,
          cookieJar: cookieJar,
          documentCacheOptions: cache,
          imageCacheOptions: cache,
          siteId: definition.meta.id,
        );
        final result = SiteSession(
          definition: definition,
          siteId: definition.meta.id,
          parser: const RustParserEngine(),
          environment: environment ?? InMemoryEnvironmentStore(),
          documentDio: clients.document,
          imageDio: clients.image,
          documentCacheOptions: cache,
          imageCacheOptions: cache,
          cookieJar: cookieJar,
          imageConcurrency: 1,
          safeMode: true,
          isDark: () => true,
          readCookies: () async => const [
            (
              name: 'saved',
              value: 'secret',
              domain: '127.0.0.1',
              path: '/',
              secure: false,
              hostOnly: true,
              expired: false,
            ),
          ],
        );
        addTearDown(result.dispose);
        return result;
      }

      const script = r"""
      const token = $fetch('/token', {headers: {'X-Manual': 'yes'}}).data;
      $var.set('token', token, 'global');
      $var.set('local', 'context');
      return {headers: {'X-Token': token, 'X-Url': $request.url, 'X-Dark': String($isDark())}};
    """;

      test(
        'Dio merges Headers and parsing reads committed variables',
        () async {
          final site = session(requestScript: script);
          final result = await site.execute<ListParserResult>(
            SiteOperation(endpointId: 'list'),
            CancellationScope(),
          );
          expect(result.data.items!.single.title!.raw(), 'fresh:context');
          expect(site.environment.current['js:token'], 'fresh');
          expect(result.context.environment['js:local'], 'context');
          expect(requests.map((r) => r.path), ['/token', '/outer?q=a+b']);
          expect(requests.first.headers['x-manual'], 'yes');
          expect(requests.first.headers.containsKey('x-fixed'), isFalse);
          expect(requests.first.headers.containsKey('x-token'), isFalse);
          expect(requests.first.headers.containsKey('cookie'), isFalse);
          expect(requests.last.headers['x-fixed'], 'kept');
          expect(requests.last.headers['x-keep'], 'request');
          expect(requests.last.headers['x-token'], 'fresh');
          expect(requests.last.headers['x-url'], '$origin/outer?q=a+b');
          expect(requests.last.headers['x-dark'], 'true');
        },
      );

      test('Rust page fetch commits through the Dart callback before a later page failure', () async {
        final site = session(
          requestScript: script,
          pageScript: r"$fetch('/outer'); throw Error('page failed');",
        );
        await expectLater(
          site.execute<ListParserResult>(
            SiteOperation(endpointId: 'list'),
            CancellationScope(),
          ),
          throwsA(isA<ParserException>()),
        );
        expect(site.environment.current['js:token'], 'fresh');
        expect(requests.map((r) => r.path), ['/token', '/outer']);
        expect(requests.last.headers['x-fixed'], 'kept');
        expect(requests.last.headers['x-token'], 'fresh');
        expect(requests.first.headers.containsKey('x-fixed'), isFalse);
      });

      test('page fetch retains local request processor variables in its returned context', () async {
        final site = session(
          requestScript: script,
          pageScript: r"$fetch('/outer'); return {items: [{title: $var.get('local')}]};",
        );
        final result = await site.execute<ListParserResult>(
          SiteOperation(endpointId: 'list'),
          CancellationScope(),
        );
        expect(result.data.items!.single.title!.raw(), 'context');
        expect(result.context.environment['js:local'], 'context');
      });

      test(
        'image client reads shared variables and has no page context',
        () async {
          final site = session(
            environment: InMemoryEnvironmentStore({'js:token': 'shared'}),
            requestScript: r"return {headers: {'X-Token': $var.get('token'), 'X-Input': String($var.get('idCode', 'default'))}};",
          );
          await site.imageDio.get<List<int>>('$origin/image');
          expect(requests.single.headers['x-token'], 'shared');
          expect(requests.single.headers['x-fixed'], 'kept');
          expect(requests.single.headers['x-input'], 'undefined');
        },
      );

      test('Request processor errors roll back variables and prevent the outer request', () async {
        final site = session(
          requestScript: r"$var.set('token', 'discard', 'global'); return {headers: {'Bad Name': 'bad'}};",
        );
        await expectLater(
          site.execute<ListParserResult>(
            SiteOperation(endpointId: 'list'),
            CancellationScope(),
          ),
          throwsA(
            isA<TransportException>().having(
              (e) => e.retryable,
              'retryable',
              isFalse,
            ),
          ),
        );
        expect(site.environment.current.containsKey('js:token'), isFalse);
        expect(requests, isEmpty);
      });

      test('failed request processor persistence stops both request paths before sending', () async {
        for (final asPage in [false, true]) {
          requests.clear();
          final site = session(
            requestScript: script,
            pageScript: asPage
                ? r"$fetch('/outer'); return {items: []};"
                : null,
            environment: _FailingEnvironment(),
          );
          await expectLater(
            site.execute<ListParserResult>(
              SiteOperation(endpointId: 'list'),
              CancellationScope(),
            ),
            throwsA(anyOf(isA<TransportException>(), isA<ParserException>())),
          );
          expect(requests.map((r) => r.path), ['/token']);
          expect(site.environment.current, isEmpty);
        }
      });

      test('Request processor commit survives HTTP failure', () async {
        final site = session(requestScript: script, path: '/fail');
        await expectLater(
          site.execute<ListParserResult>(
            SiteOperation(endpointId: 'list'),
            CancellationScope(),
          ),
          throwsA(
            isA<TransportException>().having(
              (e) => e.retryable,
              'retryable',
              isFalse,
            ),
          ),
        );
        expect(site.environment.current['js:token'], 'fresh');
        expect(requests.map((r) => r.path), ['/token', '/fail']);
      });
    },
  );
}

final class _FailingEnvironment implements EnvironmentStore {
  @override
  Map<String, Object?> get current => const {};
  @override
  Future<Map<String, Object?>> snapshot() async => current;
  @override
  Future<void> apply(
    Map<String, Object?> patch, {
    Set<String> remove = const {},
  }) async {
    throw const PersistenceException('disk full', 'test failure');
  }
}
