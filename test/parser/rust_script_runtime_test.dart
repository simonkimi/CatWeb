@Timeout(Duration(minutes: 10))
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/models/ffi/result/result.dart' as model;
import 'package:catweb/data/site_runtime/persistent_environment_store.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/src/rust/api/parser.dart' as native;
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:test/test.dart';

import 'native_test_support.dart';

void main() {
  setUpAll(initializeNativeParser);
  tearDownAll(RustLib.dispose);

  for (final kind in [
    EndpointKind.list,
    EndpointKind.gallery,
    EndpointKind.reader,
  ]) {
    test(
      '${kind.name}: native fields commit typed patches independently',
      () async {
        final writes = <Map<String, Object?>>[];
        final store = PersistentEnvironmentStore(
          initial: {'key': 'global', 'untouched': 9},
          persist: (values) async => writes.add(Map.of(values)),
        );
        final transport = _Transport();
        final executor = _executor(kind, store, transport);
        final result = await executor.execute<Object>(
          _operation(),
          CancellationScope(),
        );
        final values = await store.snapshot();
        final page = kind == EndpointKind.reader ? 99 : 2;
        expect(transport.request!.uri.path, '/input/$page');
        expect(_content(result.data), 'input:local:global:$page:Page');
        expect(_errors(result.data), hasLength(1));
        expect(values, {
          'key': 'global',
          'untouched': 9,
          'persist': 42,
          'ratio': 1.25,
          'text': '中文',
          'extracted': 'token',
        });
        expect(values['persist'], isA<int>());
        expect(values['ratio'], isA<double>());
        expect(result.context.variables, {
          'key': 'local',
          'localResult': false,
          'nothing': null,
        });
        expect(writes, hasLength(1));
      },
    );

    test(
      '${kind.name}: failed page discards successful native field writes',
      () async {
        final store = InMemoryEnvironmentStore({'key': 'global'});
        final executor = _executor(kind, store, _Transport(), failure: true);
        await expectLater(
          executor.execute<Object>(_operation(), CancellationScope()),
          throwsA(isA<ParserException>()),
        );
        expect(await store.snapshot(), {'key': 'global'});
      },
    );

    test(
      '${kind.name}: cancellation after native completion discards patches',
      () async {
        final scope = CancellationScope();
        final store = InMemoryEnvironmentStore({'key': 'global'});
        final engine = RustParserEngine(
          listParser: ({required html, required config, runtime}) async {
            final result = await native.parseList(
              html: html,
              config: config,
              runtime: runtime,
            );
            scope.cancel();
            return result;
          },
          galleryParser: ({required html, required config, runtime}) async {
            final result = await native.parseGallery(
              html: html,
              config: config,
              runtime: runtime,
            );
            scope.cancel();
            return result;
          },
          readerParser: ({required html, required config, runtime}) async {
            final result = await native.parseReader(
              html: html,
              config: config,
              runtime: runtime,
            );
            scope.cancel();
            return result;
          },
        );
        await expectLater(
          _executor(
            kind,
            store,
            _Transport(),
            engine: engine,
          ).execute<Object>(_operation(), scope),
          throwsA(isA<CancellationException>()),
        );
        expect(await store.snapshot(), {'key': 'global'});
      },
    );
  }

  test('gallery pagination validation discards native writes', () async {
    final store = InMemoryEnvironmentStore({'key': 'global'});
    final executor = _executor(
      EndpointKind.gallery,
      store,
      _Transport(),
      invalidPagination: true,
    );
    await expectLater(
      executor.execute<Object>(_operation(), CancellationScope()),
      throwsA(isA<SiteRuntimeException>()),
    );
    expect(await store.snapshot(), {'key': 'global'});
  });

  test(
    'native input scalars retain their JS types and original values',
    () async {
      final job = ParseJob<model.ImageReaderResult>(
        endpoint: _endpoint(EndpointKind.reader),
        parser: ParserRule(
          id: 'parser',
          kind: EndpointKind.reader,
          config: ParserConfig(
            selectors: {
              'image.url': _js(
                r"$vars.set('nullCopy', $vars.get('nil')); $vars.set('boolCopy', $vars.get('flag')); $vars.set('intCopy', $vars.get('integer')); $vars.set('floatCopy', $vars.get('fraction')); $vars.set('stringCopy', $vars.get('text')); '/image'",
              ),
            },
          ),
        ),
        response: RawResponse(statusCode: 200, body: Uint8List(0)),
        runtime: ParserRuntimeContext(
          global: {
            'nil': null,
            'flag': true,
            'integer': 4294967296,
            'fraction': 1.5,
            'text': '中文',
          },
        ),
      );
      final payload = await const RustParserEngine().parse(
        job,
        CancellationScope(),
      );
      expect(payload.environment.local, {
        'nullCopy': null,
        'boolCopy': true,
        'intCopy': 4294967296,
        'floatCopy': 1.5,
        'stringCopy': '中文',
      });
    },
  );
}

SelectorRule _js(String source) => SelectorRule(
  queryType: SelectorQueryType.self,
  script: SelectorScript.javaScript(source: source),
);

SiteOperation<Object> _operation() => SiteOperation<Object>(
  endpointId: 'endpoint',
  context: RequestContext({'key': 'local'}),
  inputs: {'key': 'input', 'page': 99},
);

EndpointRule _endpoint(EndpointKind kind) => EndpointRule(
  id: 'endpoint',
  name: 'Endpoint',
  kind: kind,
  parserId: 'parser',
  request: RequestRule(method: RequestMethod.get, url: '/{{key}}/{{page}}'),
  pagination: kind == EndpointKind.reader
      ? const PaginationRule.none()
      : const PaginationRule.pageNumber(
          variable: 'page',
          initial: 2,
          step: 1,
          pageSize: 10,
          endCondition: PageEndCondition.shortPage,
        ),
);

DefaultSiteExecutor _executor(
  EndpointKind kind,
  EnvironmentStore store,
  _Transport transport, {
  bool failure = false,
  bool invalidPagination = false,
  RustParserEngine engine = const RustParserEngine(),
}) {
  final contentKey = kind == EndpointKind.reader ? 'source' : 'title';
  final badKey = kind == EndpointKind.reader ? 'rating' : 'subtitle';
  final parser = ParserRule(
    id: 'parser',
    kind: kind,
    config: ParserConfig(
      selectors: {
        if (kind == EndpointKind.list)
          'item': const SelectorRule(selector: 'li'),
        contentKey: _js(
          r"$vars.set('persist', 42, 'global'); $vars.set('ratio', 1.25, 'global'); $vars.set('text', '中文', 'global'); $vars.set('localResult', false); $vars.set('nothing', null); [$vars.get('key'), $vars.get('key','local'), $vars.get('key','global'), $vars.get('page'), $css($root,'h1')[0].text()].join(':')",
        ),
        badKey: _js(
          r"$vars.set('persist', 'bad', 'global'); $vars.set('leak', true, 'global'); $vars.set('localResult', true); throw 'bad-field'",
        ),
        if (kind == EndpointKind.reader) 'image.url': _js("'/image'"),
        if (failure) 'failure': _js("'blocked'"),
        if (invalidPagination) ...{
          'thumbnail': const SelectorRule(selector: 'li'),
          'imageCount': _js("'0'"),
        },
      },
      extras: const [
        ExtraSelectorRule(
          id: 'extracted',
          persistent: true,
          selector: SelectorRule(selector: '#token'),
        ),
      ],
    ),
  );
  final site = const SiteCompiler().compile(
    SiteDefinition(
      schemaVersion: 2,
      id: 'script',
      name: 'Script',
      baseUrl: 'https://example.test/',
      parsers: [parser],
      endpoints: [_endpoint(kind)],
    ),
  );
  return DefaultSiteExecutor(
    site: site,
    transport: transport,
    parser: engine,
    environment: store,
  );
}

String? _content(Object data) => switch (data) {
  model.ListParserResult data => data.items!.single.title,
  model.DetailParserResult data => data.title,
  model.ImageReaderResult data => data.source,
  _ => throw StateError('unexpected result'),
};

List<Object?> _errors(Object data) => switch (data) {
  model.ListParserResult data => data.errors,
  model.DetailParserResult data => data.errors,
  model.ImageReaderResult data => data.errors,
  _ => throw StateError('unexpected result'),
};

class _Transport implements HttpTransport {
  ResolvedRequest? request;
  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) async {
    this.request = request;
    return RawResponse(
      statusCode: 200,
      body: Uint8List.fromList(
        utf8.encode('<h1>Page</h1><b id="token">token</b><li><a>item</a></li>'),
      ),
    );
  }
}
