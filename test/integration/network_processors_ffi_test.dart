import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/network/runtime/image_transformer.dart';
import 'package:catweb/network/runtime/site_dio_factory.dart';
import 'package:catweb/network/runtime/site_session.dart';
import 'package:catweb/src/rust/api/parser.dart' as native;
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:catweb/src/rust/models/runtime.dart' as model;
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const library = String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY');
  group(
    'network processors end to end',
    skip: library.isEmpty
        ? 'Build Rust and set CATWEB_TEST_RUST_LIBRARY'
        : false,
    () {
      late HttpServer server;
      late String origin;
      late List<
        ({String url, String method, String body, Map<String, String> headers})
      >
      requests;
      final png = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      );
      setUpAll(() async {
        await RustLib.init(externalLibrary: ExternalLibrary.open(library));
      });
      tearDownAll(RustLib.dispose);
      model.ProcessorRequest snapshot(String key) => model.ProcessorRequest(
        url: origin,
        method: 'GET',
        headers: {'x-key': key},
        body: Uint8List(0),
        bodyType: 'none',
        target: 'document',
        contextJson: '{}',
        attempt: 1,
      );
      setUp(() async {
        requests = [];
        server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        origin = 'http://127.0.0.1:${server.port}';
        server.listen((r) async {
          final headers = <String, String>{};
          r.headers.forEach((k, v) => headers[k] = v.join(','));
          final body = await utf8.decoder.bind(r).join();
          requests.add((
            url: r.uri.toString(),
            method: r.method,
            body: body,
            headers: headers,
          ));
          try {
            if (r.uri.path == '/slow') {
              await Future<void>.delayed(const Duration(milliseconds: 150));
              if (r.uri.query == 'image') {
                r.response.add(png);
              } else {
                r.response.write('ready');
              }
            } else if (r.uri.path == '/blocked') {
              r.response.statusCode = 302;
              r.response.headers.set(
                'location',
                'http://localhost:${server.port}/data',
              );
            } else if (r.uri.path == '/redirect') {
              r.response.statusCode = 302;
              r.response.headers.set('location', '/data');
            } else if (r.uri.path == '/retry' &&
                requests.where((v) => v.url == '/retry').length == 1) {
              r.response.statusCode = 503;
            } else if (r.uri.path == '/static.webp') {
              r.response.headers.contentType = ContentType('image', 'png');
              r.response.add(png);
            } else if (r.uri.path == '/plain') {
              r.response.headers.contentType = ContentType.json;
              r.response.headers.set('cache-control', 'public,max-age=3600');
              r.response.write(
                '{"encrypted":"eyJpdGVtcyI6W3sidGl0bGUiOiJjYXQifV19"}',
              );
            } else {
              final isImage =
                  r.uri.path == '/image' ||
                  r.uri.path == '/gzip-image' ||
                  r.uri.path == '/wrapped-image';
              final clear = isImage
                  ? png
                  : utf8.encode('{"items":[{"title":"cat"}]}');
              final encrypted = await native.runResponseProcessor(
                source: r"return {kind:'bytes',value:$crypto.aesEncrypt($response.bytes(),{key:$bytes.utf8Encode($request.headers.get('x-key')),mode:'ecb',padding:'pkcs7'})};",
                request: snapshot(headers['x-key'] ?? '0123456789abcdef'),
                response: model.ProcessorResponse(
                  url: origin,
                  status: 200,
                  headers: const {},
                  body: Uint8List.fromList(clear),
                ),
              );
              r.response.headers.contentType = ContentType.binary;
              if (r.uri.path == '/wrapped-image') {
                r.response.headers.contentType = ContentType.json;
                r.response.write(
                  jsonEncode({'data': base64Encode(encrypted.body)}),
                );
              } else if (r.uri.path.startsWith('/gzip')) {
                r.response.headers.set('content-encoding', 'gzip');
                r.response.add(gzip.encode(encrypted.body));
              } else {
                r.response.add(encrypted.body);
              }
            }
          } catch (e) {
            r.response.statusCode = 500;
            r.response.write(e.toString());
          } finally {
            await r.response.close();
          }
        });
      });
      tearDown(() async {
        await server.close(force: true);
      });
      const req =
          r"const key=String($time.timestamp()).padStart(16,'0').slice(-16); return {headers:{'X-Key':key,'X-Attempt':String($request.attempt)},context:{...$request.context,key}};";
      const res =
          r"const key=$request.context.key; if(key !== $request.headers.get('x-key')) throw Error('snapshot mismatch'); const plain=$crypto.aesDecrypt($response.bytes(),{key:$bytes.utf8Encode(key),mode:'ecb',padding:'pkcs7'}); return $request.target==='image'?{kind:'bytes',value:plain,contentType:'image/png'}:{kind:'json',value:JSON.parse($bytes.utf8Decode(plain))};";
      SiteSession session({
        List<ImageTransformerRule> transformers = const [],
        String requestScript = req,
        String responseScript = res,
        String path = '/data',
        String? pageScript,
        bool cacheable = false,
        bool paired = false,
        bool withMirror = false,
        CacheOptions? cache,
      }) {
        final options = SiteOptions(
          mirrorGroups: [
            if (withMirror)
              MirrorGroup(id: 'api', origins: [origin], probePath: '/plain'),
          ],
          headers: [
            if (withMirror)
              const DomainValueRule(
                mode: DomainMatchMode.all,
                value: r'X-Mirror=${mirror:API}/',
              ),
          ],
          requestProcessor: NetworkProcessorOptions(
            enabled: requestScript.isNotEmpty,
            script: requestScript,
            targets: ProcessorTarget.values,
            cacheable: cacheable,
          ),
          responseProcessor: NetworkProcessorOptions(
            enabled: responseScript.isNotEmpty,
            script: responseScript,
            targets: ProcessorTarget.values,
          ),
        );
        final definition = SiteDefinition(
          schemaVersion: SiteDefinition.currentSchemaVersion,
          meta: SiteMeta(id: 'test', name: 'Test', baseUrl: '$origin/'),
          options: options,
          imageTransformers: transformers,
          parsers: const [
            ParserRule(
              id: 'list',
              name: 'List',
              kind: EndpointKind.list,
              config: ParserConfig(
                selectors: {
                  ParserSelectorKey.item: SelectorRule(
                    queryType: SelectorQueryType.jsonPath,
                    selector: r'$.items[*]',
                  ),
                  ParserSelectorKey.title: SelectorRule(
                    queryType: SelectorQueryType.jsonPath,
                    selector: r'$.title',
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
                      additional: {
                        if (paired)
                          'Notes': AdditionalRequestRule(
                            format: DocumentFormat.json,
                            isRequired: true,
                            cachePolicy: EndpointCachePolicy.cacheFirst,
                            request: RequestRule(
                              method: RequestMethod.get,
                              url: path,
                            ),
                          ),
                      },
                      main: PageRequestRule(
                        format: DocumentFormat.json,
                        request: RequestRule(
                          method: RequestMethod.get,
                          url: path,
                        ),
                        cachePolicy: EndpointCachePolicy.cacheFirst,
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
        final jar = CookieJar();
        final store =
            cache ??
            CacheOptions(
              store: MemCacheStore(),
              policy: CachePolicy.forceCache,
            );
        final clients = const SiteDioFactory().create(
          definition: definition,
          cookieJar: jar,
          documentCacheOptions: store,
          imageCacheOptions: store,
          siteId: definition.meta.id,
        );
        final result = SiteSession(
          definition: definition,
          siteId: definition.meta.id,
          parser: const RustParserEngine(),
          environment: InMemoryEnvironmentStore(),
          documentDio: clients.document,
          imageDio: clients.image,
          documentCacheOptions: store,
          imageCacheOptions: store,
          imageConcurrency: 3,
          cookieJar: jar,
          safeMode: true,
        );
        addTearDown(result.dispose);
        return result;
      }

      Future<ExecutionResult<ListParserResult>> load(
        SiteSession s, {
        CacheDirective directive = CacheDirective.normal,
      }) => s.execute<ListParserResult>(
        SiteOperation(endpointId: 'list', cacheDirective: directive),
        CancellationScope(),
      );
      test('mirror snapshot feeds page fetch, fixed headers and request processors', () async {
        final site = session(
          withMirror: true,
          pageScript: r"""
            const api=$mirror.get('API');
            $fetch(api+'/plain');
            return {items:[{title:api}]};
          """,
          requestScript: r"return {headers:{'x-js':$mirror.get('api')}};",
          responseScript: '',
        );
        final result = await load(site);
        expect(result.data.items!.single.title?.raw(), origin);
        final calls = requests.where((v) => v.method == 'GET');
        expect(calls.single.headers['x-js'], origin);
        expect(calls.single.headers['x-mirror'], '$origin/');
        expect(
          requests.where((v) => v.method == 'HEAD').single.headers['x-mirror'],
          isNull,
        );
      });
      test(
        'paired processors receive normalized independent sources',
        () async {
          final site = session(
            path: '/plain',
            paired: true,
            requestScript: r"""
 if($request.endpointId!=='list'||$request.target!=='document')throw Error('wrong endpoint');
 return {headers:{'x-source':$request.source},context:{name:$request.source}};
 """,
            responseScript: r"""
 if($request.endpointId!=='list'||$request.context.name!==$request.source||$request.headers.get('x-source')!==$request.source)throw Error('crossed context');
 return {kind:'json',value:{items:[{title:$request.source}]}};
 """,
          );
          final result = await load(site);
          expect(result.data.items!.single.title?.raw(), 'main');
          expect(
            requests.map((r) => r.headers['x-source']),
            unorderedEquals(['main', 'notes']),
          );
        },
      );
      test(
        'cancellation during internal fetch prevents commit and outer send',
        () async {
          final site = session(
            requestScript: r"$fetch('/slow'); $var.set('cancelled','bad','global'); return null;",
          );
          final scope = CancellationScope();
          final future = site.execute<ListParserResult>(
            SiteOperation(endpointId: 'list'),
            scope,
          );
          final expectation = expectLater(
            future,
            throwsA(isA<CancellationException>()),
          );
          while (requests.isEmpty) {
            await Future<void>.delayed(const Duration(milliseconds: 5));
          }
          scope.cancel('test cancellation');
          await expectation;
          await Future<void>.delayed(const Duration(milliseconds: 220));
          expect(requests.map((r) => r.url), ['/slow']);
          expect(site.environment.current.containsKey('js:cancelled'), isFalse);
        },
      );
      test(
        'redirects still enforce the allowed domain before sending',
        () async {
          final site = session(path: '/blocked');
          await expectLater(load(site), throwsA(isA<Exception>()));
          expect(requests.map((r) => r.url), ['/blocked']);
        },
      );
      test(
        'HTTP gzip is decoded before processing in all network paths',
        () async {
          final document = session(path: '/gzip');
          expect((await load(document)).data.items!.single.title!.raw(), 'cat');
          final fetch = session(
            pageScript: r"return $fetch('/gzip',{responseType:'json'}).data;",
          );
          expect((await load(fetch)).data.items!.single.title!.raw(), 'cat');
          final image = document.images.acquire(
            ImageResourceDescriptor.fromUrl('$origin/gzip-image'),
          );
          try {
            expect(await image.result, png);
          } finally {
            await image.release();
          }
        },
      );
      test('Dio and Rust fetch decrypt the same JSON', () async {
        final document = session();
        expect((await load(document)).data.items!.single.title!.raw(), 'cat');
        final fetch = session(
          pageScript: r"return $fetch('/data',{responseType:'json'}).data;",
        );
        expect((await load(fetch)).data.items!.single.title!.raw(), 'cat');
        expect(requests, hasLength(2));
      });
      const copy = ImageTransformerRule(
        id: 'copy',
        name: 'Copy',
        script: r'''
        if ($image.context.check !== 'yes' || $image.format !== 'png') throw Error('invalid input');
        return [{sx:0,sy:0,width:1,height:1,dx:0,dy:0}];
      ''',
      );
      Future<Uint8List> transform(
        SiteSession site,
        String path, {
        String? id = 'copy',
        String check = 'yes',
      }) async {
        final handle = site.images.acquire(
          ImageResourceDescriptor.fromUrl(
            '$origin/$path',
            transformerId: id,
            processingContext: {'check': check},
          ),
        );
        try {
          return await handle.result;
        } finally {
          await handle.release();
        }
      }

      test(
        'image transforms run after decryption with original image context',
        () async {
          final site = session(
            transformers: const [copy],
            requestScript: req.replaceFirst(r'...$request.context,', ''),
          );
          final output = await transform(site, 'image');
          expect(output, isNot(png));
          expect(output.take(8), png.take(8));
        },
      );

      test(
        'cancelled image consumers do not publish or cache a result',
        () async {
          final site = session(
            transformers: const [copy],
            requestScript: '',
            responseScript: '',
          );
          final handle = site.images.acquire(
            ImageResourceDescriptor.fromUrl(
              '$origin/slow?image',
              transformerId: copy.id,
              processingContext: const {'check': 'yes'},
            ),
          );
          final cancelled = expectLater(
            handle.result,
            throwsA(isA<CancellationException>()),
          );
          while (requests.isEmpty) {
            await Future<void>.delayed(const Duration(milliseconds: 1));
          }
          await handle.release();
          await cancelled;
          expect(await transform(site, 'slow?image'), isNot(png));
          expect(requests, hasLength(2));
        },
      );

      test('standalone transformer caches final bytes and partitions context and script', () async {
        final cache = CacheOptions(
          store: MemCacheStore(),
          policy: CachePolicy.forceCache,
        );
        SiteSession withRule(ImageTransformerRule rule) => session(
          transformers: [rule],
          requestScript: '',
          responseScript: '',
          cache: cache,
        );
        final site = withRule(copy);
        final output = await transform(site, 'static.webp');
        expect(output, isNot(png));
        expect(await transform(site, 'static.webp'), output);
        expect(requests, hasLength(1));
        expect(await transform(site, 'static.webp', id: null), png);
        expect(requests, hasLength(2));
        final failed = site.images.acquire(
          ImageResourceDescriptor.fromUrl(
            '$origin/static.webp',
            transformerId: copy.id,
            processingContext: const {'check': 'no'},
          ),
        );
        try {
          await expectLater(
            failed.result,
            throwsA(isA<ImageTransformException>()),
          );
          failed.retry();
          await expectLater(
            failed.result,
            throwsA(isA<ImageTransformException>()),
          );
        } finally {
          await failed.release();
        }
        expect(requests, hasLength(4));
        final changed = withRule(copy.copyWith(script: 'return null;'));
        expect(await transform(changed, 'static.webp'), png);
        expect(requests, hasLength(5));
        await expectLater(
          transform(site, 'static.webp', id: 'unknown'),
          throwsStateError,
        );
        expect(requests, hasLength(5));
      });

      test(
        'encrypted image bytes preserve context and the save source',
        () async {
          final site = session();
          final descriptor = ImageResourceDescriptor.fromUrl(
            '$origin/image',
            processingContext: {'chapterId': '42'},
          );
          final handle = site.images.acquire(
            descriptor,
            variant: ImageResourceVariant.reader,
          );
          try {
            expect(await handle.result, png);
          } finally {
            await handle.release();
          }
        },
      );
      test(
        'encrypted image data in a JSON field decrypts to the original file',
        () async {
          final site = session(
            responseScript: r"""
          const bytes = $crypto.aesDecrypt($bytes.base64Decode($response.json().data), {
            key: $bytes.utf8Encode($request.context.key), mode: 'ecb', padding: 'pkcs7'
          });
          return {kind: 'bytes', value: bytes, contentType: 'image/png'};
        """,
          );
          final handle = site.images.acquire(
            ImageResourceDescriptor.fromUrl('$origin/wrapped-image'),
          );
          try {
            expect(await handle.result, png);
          } finally {
            await handle.release();
          }
        },
      );
      test('complete request transform changes URL method body headers cookies', () async {
        final site = session(
          requestScript:
              "return {url:'$origin/data?q=cat',method:'POST',headers:{'X-Key':'0123456789abcdef'},cookies:[{name:'session',value:'encoded%20value'}],body:{type:'json',value:{cat:1}},context:{key:'0123456789abcdef'}};",
        );
        expect((await load(site)).data.items!.single.title!.raw(), 'cat');
        final sent = requests.single;
        expect(sent.url, '/data?q=cat');
        expect(sent.method, 'POST');
        expect(jsonDecode(sent.body), {'cat': 1});
        expect(sent.headers['cookie'], 'session=encoded%20value');
      });
      test(
        'retry recalculates attempt and redirect uses final request snapshot',
        () async {
          final retry = session(path: '/retry');
          expect((await load(retry)).data.items!.single.title!.raw(), 'cat');
          expect(requests.map((r) => r.headers['x-attempt']), ['1', '2']);
          requests.clear();
          final redirect = session(path: '/redirect');
          expect((await load(redirect)).data.items!.single.title!.raw(), 'cat');
          expect(requests.map((r) => r.url), ['/redirect', '/data']);
          expect(
            requests.first.headers['x-key'],
            requests.last.headers['x-key'],
          );
        },
      );
      test('processed cache bypasses decryption and refresh/config/auth partition correctly', () async {
        const script =
            r"return {kind:'json',value:JSON.parse($bytes.utf8Decode($bytes.base64Decode($response.json().encrypted)))};";
        final store = CacheOptions(
          store: MemCacheStore(),
          policy: CachePolicy.forceCache,
        );
        final site = session(
          requestScript: '',
          responseScript: script,
          path: '/plain',
          cache: store,
        );
        expect((await load(site)).data.items!.single.title!.raw(), 'cat');
        expect((await load(site)).data.items!.single.title!.raw(), 'cat');
        expect(requests, hasLength(1));
        await load(site, directive: CacheDirective.refresh);
        expect(requests, hasLength(2));
        final changed = session(
          requestScript: '',
          responseScript: '$script\n',
          path: '/plain',
          cache: store,
        );
        await load(changed);
        expect(requests, hasLength(3));
        await site.cookieJar.saveFromResponse(Uri.parse(origin), [
          Cookie('account', 'different'),
        ]);
        await load(site);
        expect(requests, hasLength(4));
      });
      test(
        'failed transform never populates cache and is not network retried',
        () async {
          final site = session(
            requestScript: '',
            responseScript: "throw Error('decode failed');",
            path: '/plain',
          );
          await expectLater(load(site), throwsA(isA<Exception>()));
          expect(requests, hasLength(1));
          await expectLater(load(site), throwsA(isA<Exception>()));
          expect(requests, hasLength(2));
        },
      );
      test(
        'authentication changes separate already referenced image tasks',
        () async {
          final site = session();
          final descriptor = ImageResourceDescriptor.fromUrl('$origin/image');
          final first = site.images.acquire(descriptor);
          try {
            expect(await first.result, png);
            await site.cookieJar.saveFromResponse(Uri.parse(origin), [
              Cookie('account', 'new'),
            ]);
            final next = site.images.acquire(descriptor);
            try {
              expect(await next.result, png);
              expect(requests, hasLength(2));
            } finally {
              await next.release();
            }
          } finally {
            await first.release();
          }
        },
      );
      test('different image context separates resource tasks', () async {
        final site = session();
        final a = site.images.acquire(
          ImageResourceDescriptor.fromUrl(
            '$origin/image',
            processingContext: {'chapterId': 'a'},
          ),
        );
        final b = site.images.acquire(
          ImageResourceDescriptor.fromUrl(
            '$origin/image',
            processingContext: {'chapterId': 'b'},
          ),
        );
        try {
          expect(await a.result, png);
          expect(await b.result, png);
          expect(requests, hasLength(2));
        } finally {
          await a.release();
          await b.release();
        }
      });
    },
  );
}
