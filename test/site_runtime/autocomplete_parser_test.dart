import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/dictionary/site_dictionary_parser.dart';
import 'package:catweb/data/dictionary/site_dictionary_service.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/site_runtime/ehentai_debug_definition.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/src/rust/models/result.dart' as native;
import 'package:catweb/src/rust/models/runtime.dart' as native_runtime;
import 'package:flutter_test/flutter_test.dart';

import '../support/native_library.dart';

void main() {
  setUpAll(initializeNativeLibrary);

  test(
    'real bridge parses HTML and adapts diagnostics and environment',
    () async {
      final job = _job('<li data-value="cat:">cat</li>', {
        'item': const SelectorRule(selector: 'li'),
        'title': const SelectorRule(
          queryType: SelectorQueryType.self,
          script: SelectorScript.javaScript(
            source: r"$vars.set('last', $arg, 'global'); return $arg",
          ),
        ),
        'subtitle': const SelectorRule(selector: '[[['),
        'complete': const SelectorRule(
          queryType: SelectorQueryType.self,
          function: SelectorFunctionType.attribute,
          parameter: 'data-value',
        ),
      });
      final result = await const RustParserEngine().parse(
        job,
        CancellationScope(),
      );
      expect(result.data.items!.single.title, 'cat');
      expect(result.data.items!.single.complete, 'cat:');
      expect(
        result.data.errors.single.message,
        startsWith('items[0].subtitle:'),
      );
      expect(result.environment.global, {'last': 'cat'});
      expect(result.itemCount, 1);
      expect(result.isLast, isTrue);
      expect(result.continuation, isNull);
    },
  );

  test('existing E-Hentai JSON rules work without a migration', () async {
    final site = const SiteCompiler().compile(
      buildEhentaiDebugDefinition('eh'),
    );
    final result = await const RustParserEngine().parse<AutoCompleteResult>(
      ParseJob(
        endpoint: site.endpoint('eh-autocomplete'),
        parser: site.parser('eh-autocomplete-parser'),
        response: RawResponse(
          statusCode: 200,
          body: utf8.encode(
            jsonEncode({
              'tags': [
                {'ns': 'female', 'tn': 'cat', 'mns': '女性', 'mtn': '猫'},
              ],
            }),
          ),
        ),
      ),
      CancellationScope(),
    );
    expect(result.data.items!.single.title, 'female:cat');
    expect(result.data.items!.single.subtitle, '女性:猫');
    expect(result.data.errors, isEmpty);
  });

  test(
    'page failures and invalid main queries do not commit environment',
    () async {
      for (final selectors in [
        {'item': const SelectorRule(selector: '[[[')},
        {
          'item': const SelectorRule(selector: 'li'),
          'success': const SelectorRule(selector: '.missing'),
        },
        {
          'item': const SelectorRule(selector: 'li'),
          'failure': const SelectorRule(selector: 'li'),
        },
      ]) {
        final environment = InMemoryEnvironmentStore();
        final job = _job('<li>failed</li>', selectors);
        final site = const SiteCompiler().compile(
          SiteDefinition(
            schemaVersion: SiteDefinition.currentSchemaVersion,
            meta: const SiteMeta(
              id: 'site',
              name: 'Site',
              baseUrl: 'https://example.com',
            ),
            parsers: [
              job.parser.copyWith(
                config: job.parser.config.copyWith(
                  extras: const [
                    ExtraSelectorRule(
                      id: 'shouldNotCommit',
                      persistent: true,
                      selector: SelectorRule(queryType: SelectorQueryType.self),
                    ),
                  ],
                ),
              ),
            ],
            endpoints: [job.endpoint],
          ),
        );
        final executor = DefaultSiteExecutor(
          site: site,
          parser: const RustParserEngine(),
          transport: _Transport(job.response),
          environment: environment,
        );
        await expectLater(
          executor.execute<AutoCompleteResult>(
            SiteOperation(endpointId: 'suggest'),
            CancellationScope(),
          ),
          throwsA(isA<ParserException>()),
        );
        expect(await environment.snapshot(), isEmpty);
      }
    },
  );

  test(
    'empty results succeed and invalid JSON is a parser exception',
    () async {
      final empty = await const RustParserEngine().parse(
        _job('<p/>', {'item': const SelectorRule(selector: 'li')}),
        CancellationScope(),
      );
      expect(empty.itemCount, 0);
      expect(empty.data.items, isEmpty);
      await expectLater(
        const RustParserEngine().parse(
          _job('{bad', {
            'item': const SelectorRule(queryType: SelectorQueryType.self),
          }),
          CancellationScope(),
        ),
        throwsA(isA<ParserException>()),
      );
    },
  );

  test(
    'dictionary wrapper passes its binding and injected autocomplete parser',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'catweb_autocomplete_',
      );
      final dictionaries = SiteDictionaryService(directory: directory.path);
      try {
        await dictionaries.importDictionary(
          'site',
          File('test/fixtures/dictionary/one.json').openRead(),
        );
        var called = false;
        final parser = SiteDictionaryParser(
          uuid: 'site',
          dictionaries: dictionaries,
          parser: RustParserEngine(
            autoCompleteParser:
                ({required html, required config, runtime, dictionary}) async {
                  called = true;
                  expect(dictionary, isNotNull);
                  // Keep the test on the real bridge after checking wrapper forwarding.
                  return await _nativeParse(
                    html: html,
                    config: config,
                    runtime: runtime,
                    dictionary: dictionary,
                  );
                },
          ),
        );
        final result = await parser.parse(
          _job('["english"]', {
            'item': const SelectorRule(
              selector: r'$[*]',
              queryType: SelectorQueryType.jsonPath,
            ),
            'title': const SelectorRule(
              queryType: SelectorQueryType.self,
              script: SelectorScript.javaScript(
                source: r"return $dict.search('rows', $arg, {field:'key',mode:'exact'})[0].display",
              ),
            ),
          }),
          CancellationScope(),
        );
        expect(called, isTrue);
        expect(result.data.items!.single.title, '英语');
      } finally {
        await dictionaries.dispose();
        await directory.delete(recursive: true);
      }
    },
  );

  test('cancellation rejects a late native result', () async {
    final completion = Completer<native.AutoCompleteResult>();
    final parser = RustParserEngine(
      autoCompleteParser: ({
        required html,
        required config,
        runtime,
        dictionary,
      }) => completion.future,
    );
    final cancellation = CancellationScope();
    final future = parser.parse(
      _job('<p/>', {
        'item': const SelectorRule(queryType: SelectorQueryType.self),
      }),
      cancellation,
    );
    final assertion = expectLater(
      future,
      throwsA(isA<CancellationException>()),
    );
    cancellation.cancel();
    completion.complete(
      const native.AutoCompleteResult(
        items: [],
        envs: [],
        errors: [],
        environment: native_runtime.ParserEnvironmentPatch(
          global: {},
          local: {},
        ),
      ),
    );
    await assertion;
  });
}

final _nativeParse = const RustParserEngine().autoCompleteParser;

ParseJob<AutoCompleteResult> _job(
  String content,
  Map<String, SelectorRule> selectors,
) => ParseJob(
  endpoint: const EndpointRule(
    id: 'suggest',
    name: 'Suggest',
    source: EndpointSource.fetch(
      request: RequestRule(method: RequestMethod.get, url: '/suggest'),
      parserId: 'parser',
    ),
    config: EndpointConfig.autocomplete(),
  ),
  parser: ParserRule(
    id: 'parser',
    kind: EndpointKind.autocomplete,
    config: ParserConfig(selectors: selectors),
  ),
  response: RawResponse(statusCode: 200, body: utf8.encode(content)),
);

class _Transport implements HttpTransport {
  _Transport(this.response);
  final RawResponse response;

  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) async => response;
}
