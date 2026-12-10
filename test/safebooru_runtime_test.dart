import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/safebooru_definition.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/data/site_runtime/site_page_source.dart';
import 'package:catweb/network/runtime/dio_http_transport.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object> post(int id, {bool sample = true}) => {
  'id': id,
  'preview_url': 'https://safebooru.org/thumbnails/$id.jpg',
  'sample_url': 'https://safebooru.org/samples/$id.jpg',
  'file_url': 'https://safebooru.org/images/$id.png',
  'width': 1200,
  'height': 1800,
  'sample': sample,
  'sample_width': sample ? 600 : 0,
  'sample_height': sample ? 900 : 0,
  'source': 'https://example.com/$id',
};

class FakeTransport implements HttpTransport {
  final requests = <ResolvedRequest>[];
  String body = '';
  bool fail = false;

  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) async {
    requests.add(request);
    if (fail) {
      throw const TransportException(
        message: 'HTTP 503',
        statusCode: 503,
        retryable: true,
      );
    }
    return RawResponse(
      statusCode: 200,
      body: Uint8List.fromList(utf8.encode(body)),
    );
  }
}

void main() {
  setUpAll(() async {
    final library =
        Platform.environment['CATWEB_RUST_LIB'] ??
        (Platform.isWindows
            ? 'rust/target/debug/rust_lib_catweb.dll'
            : 'rust/target/debug/librust_lib_catweb.${Platform.isMacOS ? 'dylib' : 'so'}');
    await RustLib.init(externalLibrary: ExternalLibrary.open(library));
  });

  DefaultSiteExecutor executor(
    FakeTransport transport, {
    SiteDefinition? definition,
  }) => DefaultSiteExecutor(
    site: const SiteCompiler().compile(
      definition ?? buildSafebooruDefinition('safe'),
    ),
    transport: transport,
    parser: const RustParserEngine(),
    environment: InMemoryEnvironmentStore(),
  );

  test(
    'real parser maps posts, produces next pid and stops on a partial page',
    () async {
      final transport = FakeTransport()
        ..body = jsonEncode(List.generate(50, (i) => post(100 - i)));
      final runner = executor(transport);
      final first = await runner.execute<ListParserResult>(
        SiteOperation(endpointId: 'safebooru-posts'),
        CancellationScope(),
      );
      expect(first.data.items, hasLength(50));
      expect(first.data.items!.first.idCode, '100');
      expect(first.data.items!.first.previewImage!.width, 1200);
      expect(first.data.items!.first.parentData?.format, DocumentFormat.json);
      expect(
        jsonDecode(first.data.items!.first.parentData!.content),
        post(100),
      );
      final requestCount = transport.requests.length;
      final reader = await runner.execute<ImageReaderResult>(
        SiteOperation(
          endpointId: 'safebooru-reader',
          context: RequestContext({}, first.data.items!.first.parentData),
        ),
        CancellationScope(),
      );
      expect(reader.data.rawImage?.url, endsWith('/100.png'));
      expect(transport.requests.length, requestCount);
      expect(first.nextCursor, const PageCursor.token('1'));
      transport.body = jsonEncode([post(50)]);
      final next = await runner.execute<ListParserResult>(
        SiteOperation(
          endpointId: 'safebooru-posts',
          pageRequest: PageRequest.next(first.nextCursor!),
        ),
        CancellationScope(),
      );
      expect(transport.requests.last.uri.queryParameters['pid'], '1');
      expect(next.isLast, isTrue);
      expect(next.nextCursor, isNull);
      expect(jsonDecode(next.data.items!.single.parentData!.content), post(50));
      final nextReader = await runner.execute<ImageReaderResult>(
        SiteOperation(
          endpointId: 'safebooru-reader',
          context: RequestContext({}, next.data.items!.single.parentData),
        ),
        CancellationScope(),
      );
      expect(nextReader.data.rawImage?.url, endsWith('/50.png'));
      expect(transport.requests, hasLength(2));
    },
  );

  test('empty and malformed bodies end pagination and do not throw', () async {
    for (final body in ['', ' ', '[]', '{invalid', '<html>Blocked</html>']) {
      final transport = FakeTransport()..body = body;
      final result = await executor(transport).execute<ListParserResult>(
        SiteOperation(endpointId: 'safebooru-posts'),
        CancellationScope(),
      );
      expect(result.data.items, isEmpty, reason: body);
      expect(result.isLast, isTrue);
    }
  });

  test('self queries round-trip through the native bridge for collections and fields', () async {
    final base = buildSafebooruDefinition('safe');
    final parser = base.parsers.first.copyWith(
      config: const ParserConfig(
        format: DocumentFormat.json,
        selectors: {
          'item': SelectorRule(queryType: SelectorQueryType.self),
          'idCode': SelectorRule(
            selector: 'id',
            queryType: SelectorQueryType.jsonPath,
          ),
          'title': SelectorRule(
            queryType: SelectorQueryType.self,
            script: SelectorScript.javaScript(
              source: r'return "#" + JSON.parse($arg).id;',
            ),
          ),
        },
      ),
    );
    final transport = FakeTransport()..body = jsonEncode(post(42));
    final result =
        await executor(
          transport,
          definition: base.copyWith(parsers: [parser, base.parsers.last]),
        ).execute<ListParserResult>(
          SiteOperation(endpointId: 'safebooru-posts'),
          CancellationScope(),
        );
    expect(result.data.errors, isEmpty);
    expect(result.data.items, hasLength(1));
    expect(result.data.items!.single.idCode, '42');
    expect(result.data.items!.single.title!.rawValue, '#42');
  });

  test(
    'a failed collection ends fixed pagination without metadata errors',
    () async {
      final base = buildSafebooruDefinition('safe');
      final broken = base.parsers.first.copyWith(
        config: base.parsers.first.config.copyWith(
          selectors: {
            'item': const SelectorRule(
              selector: '[[[',
              queryType: SelectorQueryType.jsonPath,
            ),
          },
        ),
      );
      final home = base.endpoints.first.copyWith(
        config: const EndpointConfig.list(
          pagination: PaginationRule.fixed(
            variable: 'pid',
            initial: 0,
            step: 1,
          ),
          item: 'safebooru-reader',
        ),
      );
      final transport = FakeTransport()..body = '[]';
      final result =
          await executor(
            transport,
            definition: base.copyWith(
              parsers: [broken, base.parsers.last],
              endpoints: [home, base.endpoints.last],
            ),
          ).execute<ListParserResult>(
            SiteOperation(endpointId: home.id),
            CancellationScope(),
          );
      expect(result.isLast, isTrue);
      expect(result.data.errors, isNotEmpty);
    },
  );

  test('reader extracts sample and original dimensions and returns an empty missing post', () async {
    final transport = FakeTransport();
    final runner = executor(transport);
    for (final sample in [true, false]) {
      transport.body = jsonEncode([post(42, sample: sample)]);
      final result = await runner.execute<ImageReaderResult>(
        SiteOperation(
          endpointId: 'safebooru-reader',
          context: RequestContext(
            {},
            DocumentFragment(
              format: DocumentFormat.json,
              content: jsonEncode(post(42, sample: sample)),
            ),
          ),
        ),
        CancellationScope(),
      );
      expect(result.data.image!.width, sample ? 600 : 1200);
      expect(result.data.rawImage!.height, 1800);
      expect(result.data.rawImage!.url, endsWith('/42.png'));
    }
    transport.body = '';
    final missing = await runner.execute<ImageReaderResult>(
      SiteOperation(
        endpointId: 'safebooru-reader',
        inputs: {'idCode': 'missing'},
      ),
      CancellationScope(),
    );
    expect(missing.data.image, isNull);
    expect(missing.data.errors, isNotEmpty);
    expect(transport.requests, isEmpty);
  });

  test(
    'append network failure keeps prior images and retries the same cursor',
    () async {
      final transport = FakeTransport()
        ..body = jsonEncode(List.generate(50, (i) => post(i)));
      final loader = PagedLoader<ListParserResultItem>(
        source: MappedSitePageSource<ListParserResult, ListParserResultItem>(
          executor: executor(transport),
          endpointId: 'safebooru-posts',
          itemsOf: (payload) => payload.items!,
        ),
        failureMapper: const SiteRuntimeFailureMapper(),
      );
      await loader.loadInitial();
      transport.fail = true;
      await loader.loadNext();
      expect(loader.state.loadedCount, 50);
      expect(loader.state.failure!.retryable, isTrue);
      expect(loader.state.failure!.kind.name, 'http');
      transport
        ..fail = false
        ..body = jsonEncode([post(50)]);
      await loader.retry();
      expect(loader.state.loadedCount, 51);
      expect(loader.state.hasNext, isFalse);
      expect(
        transport.requests
            .skip(1)
            .map((request) => request.uri.queryParameters['pid']),
        ['1', '1'],
      );
      await loader.dispose();
    },
  );

  test('a configured site failure remains an error', () async {
    final base = buildSafebooruDefinition('safe');
    final parser = base.parsers.first.copyWith(
      config: base.parsers.first.config.copyWith(
        selectors: {
          ...base.parsers.first.config.selectors,
          'failure': const SelectorRule(
            selector: r'$.error',
            queryType: SelectorQueryType.jsonPath,
          ),
        },
      ),
    );
    final transport = FakeTransport()..body = '{"error":"rate limited"}';
    await expectLater(
      executor(
        transport,
        definition: base.copyWith(parsers: [parser, base.parsers.last]),
      ).execute<ListParserResult>(
        SiteOperation(endpointId: 'safebooru-posts'),
        CancellationScope(),
      ),
      throwsA(isA<ParserException>()),
    );
  });

  test(
    'a malformed success selector leaves a diagnostic without throwing',
    () async {
      final base = buildSafebooruDefinition('safe');
      final parser = base.parsers.first.copyWith(
        config: base.parsers.first.config.copyWith(
          selectors: {
            ...base.parsers.first.config.selectors,
            'success': const SelectorRule(
              selector: '[[[',
              queryType: SelectorQueryType.jsonPath,
            ),
          },
        ),
      );
      final transport = FakeTransport()..body = jsonEncode([post(42)]);
      final result =
          await executor(
            transport,
            definition: base.copyWith(parsers: [parser, base.parsers.last]),
          ).execute<ListParserResult>(
            SiteOperation(endpointId: 'safebooru-posts'),
            CancellationScope(),
          );
      expect(result.data.items, hasLength(1));
      expect(result.data.isSuccess, isNull);
      expect(result.data.errors, isNotEmpty);
    },
  );

  test(
    'live Safebooru list, reader and empty search use the exported rule',
    () async {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 20);
      final runner = DefaultSiteExecutor(
        site: const SiteCompiler().compile(buildSafebooruDefinition('live')),
        transport: LiveTransport(client),
        parser: const RustParserEngine(),
        environment: InMemoryEnvironmentStore(),
      );
      try {
        final first = await runner.execute<ListParserResult>(
          SiteOperation(endpointId: 'safebooru-posts'),
          CancellationScope(),
        );
        expect(first.data.items, hasLength(50));
        expect(first.nextCursor, const PageCursor.token('1'));
        final item = first.data.items![3];
        final reader = await runner.execute<ImageReaderResult>(
          SiteOperation(
            endpointId: 'safebooru-reader',
            context: RequestContext({}, item.parentData),
          ),
          CancellationScope(),
        );
        expect(reader.data.image!.url, startsWith('https://'));
        expect(reader.data.rawImage!.width, greaterThan(0));
        final next = await runner.execute<ListParserResult>(
          SiteOperation(
            endpointId: 'safebooru-posts',
            pageRequest: PageRequest.next(first.nextCursor!),
          ),
          CancellationScope(),
        );
        expect(next.data.items, isNotEmpty);
        final empty = await runner.execute<ListParserResult>(
          SiteOperation(
            endpointId: 'safebooru-posts',
            inputs: {'search': 'catweb_no_such_tag_654321'},
          ),
          CancellationScope(),
        );
        expect(empty.data.items, isEmpty);
        expect(empty.isLast, isTrue);
      } finally {
        client.close(force: true);
      }
    },
    skip: !const bool.fromEnvironment('SAFEBOORU_LIVE'),
  );
}

class LiveTransport implements HttpTransport {
  LiveTransport(this.client);
  final HttpClient client;
  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) async {
    final response = await (await client.getUrl(request.uri))
        .close()
        .timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode}');
    }
    final bytes = await response.fold<List<int>>(
      [],
      (bytes, chunk) => bytes..addAll(chunk),
    );
    return RawResponse(
      statusCode: response.statusCode,
      body: Uint8List.fromList(bytes),
    );
  }
}
