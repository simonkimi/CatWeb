import 'package:catweb/data/site_runtime/ehentai_debug_definition.dart';
import 'package:catweb/data/site_runtime/request_resolver.dart';
import 'package:catweb/data/site_runtime/safebooru_definition.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const compiler = SiteCompiler();

  test('current built-in definitions compile and round-trip', () {
    for (final definition in [
      buildSafebooruDefinition('safe'),
      buildEhentaiDebugDefinition('eh'),
    ]) {
      expect(compiler.compileJson(definition.toJson()).definition, definition);
    }
  });

  test('old schema and missing format are rejected while self is accepted', () {
    final json = buildSafebooruDefinition('safe').toJson();
    expect(
      () => compiler.compileJson({...json, 'schemaVersion': 4}),
      throwsA(isA<SiteCompileException>()),
    );
    final parsers = json['parsers'] as List;
    final config = (parsers.first as Map)['config'] as Map;
    config.remove('format');
    expect(
      () => compiler.compileJson(json),
      throwsA(isA<SiteCompileException>()),
    );
    config['format'] = 'json';
    (config['selectors'] as Map)['item'] = {'queryType': 'self'};
    expect(() => compiler.compileJson(json), returnsNormally);
  });

  test('query types and JSON attribute extraction are checked on import', () {
    final base = buildSafebooruDefinition('safe');
    for (final format in DocumentFormat.values) {
      for (final type in SelectorQueryType.values) {
        final parser = base.parsers.first.copyWith(
          config: ParserConfig(
            format: format,
            selectors: {'item': SelectorRule(selector: 'x', queryType: type)},
          ),
        );
        final site = base.copyWith(parsers: [parser, base.parsers.last]);
        final allowed = parser.config.allowedQueries.contains(type);
        if (allowed) {
          expect(() => compiler.compileJson(site.toJson()), returnsNormally);
        } else {
          expect(
            () => compiler.compileJson(site.toJson()),
            throwsA(isA<SiteCompileException>()),
          );
        }
      }
    }
    final parser = base.parsers.first.copyWith(
      config: const ParserConfig(
        format: DocumentFormat.json,
        selectors: {
          'item': SelectorRule(
            selector: r'$[*]',
            queryType: SelectorQueryType.jsonPath,
            function: SelectorFunctionType.attribute,
          ),
        },
      ),
    );
    expect(
      () =>
          compiler.compile(base.copyWith(parsers: [parser, base.parsers.last])),
      throwsA(isA<SiteCompileException>()),
    );
  });

  test('format changes keep compatible paths and reset incompatible paths and extras', () {
    const original = ParserConfig(
      format: DocumentFormat.html,
      selectors: {
        'title': SelectorRule(selector: 'h1'),
        'subtitle': SelectorRule(
          selector: './Title',
          queryType: SelectorQueryType.xpath,
        ),
      },
      extras: [
        ExtraSelectorRule(
          id: 'token',
          selector: SelectorRule(
            selector: 'input',
            function: SelectorFunctionType.attribute,
            parameter: 'value',
            defaultValue: 'fallback',
          ),
        ),
      ],
    );
    final xml = original.withFormat(DocumentFormat.xml);
    expect(xml.selectors['title']!.selector, isEmpty);
    expect(xml.selectors['title']!.queryType, SelectorQueryType.xpath);
    expect(xml.selectors['subtitle']!.selector, './Title');
    final json = xml.withFormat(DocumentFormat.json);
    expect(
      json.selectors.values.every(
        (rule) => rule.queryType == SelectorQueryType.jsonPath,
      ),
      isTrue,
    );
    expect(json.extras.single.selector.function, SelectorFunctionType.text);
    expect(json.extras.single.selector.defaultValue, 'fallback');
  });

  test('self remains configured across formats and JSON clears attribute extraction', () {
    const rule = SelectorRule(queryType: SelectorQueryType.self);
    expect(rule.isEmpty, isFalse);
    for (final format in DocumentFormat.values) {
      final config = const ParserConfig(
        format: DocumentFormat.html,
        selectors: {'title': rule},
      ).withFormat(format);
      expect(config.selectors['title'], rule);
    }
    final json = const ParserConfig(
      format: DocumentFormat.xml,
      selectors: {
        'title': SelectorRule(
          queryType: SelectorQueryType.self,
          function: SelectorFunctionType.attribute,
          parameter: 'value',
        ),
      },
    ).withFormat(DocumentFormat.json);
    expect(json.selectors['title']!.queryType, SelectorQueryType.self);
    expect(json.selectors['title']!.function, SelectorFunctionType.text);
    expect(json.selectors['title']!.parameter, isEmpty);
  });

  test(
    'list may target a reader or gallery but cannot target autocomplete',
    () {
      final site = buildSafebooruDefinition('safe');
      final target = site.endpoints.last;
      final gallery = target.copyWith(
        source: const EndpointSource.script(source: 'return {};'),
        config: const EndpointConfig.gallery(pagination: PaginationRule.none()),
      );
      expect(
        () => compiler.compile(
          site.copyWith(endpoints: [site.endpoints.first, gallery]),
        ),
        returnsNormally,
      );
      final autocomplete = target.copyWith(
        source: const EndpointSource.script(source: 'return {};'),
        config: const EndpointConfig.autocomplete(),
      );
      expect(
        () => compiler.compile(
          site.copyWith(endpoints: [site.endpoints.first, autocomplete]),
        ),
        throwsA(isA<SiteCompileException>()),
      );
    },
  );

  test(
    'Safebooru requests encode tags and pass numeric post id and cursor',
    () {
      final site = compiler.compile(buildSafebooruDefinition('safe'));
      const resolver = RequestResolver();
      final home = resolver.resolve(
        baseUri: site.baseUri,
        endpoint: site.endpoint('safebooru-posts'),
        variables: {},
      );
      expect(home.uri.queryParameters['pid'], '0');
      expect(home.uri.queryParameters.containsKey('tags'), isFalse);
      const tags = 'cat girl + rating:general & blue_eyes';
      final search = resolver.resolve(
        baseUri: site.baseUri,
        endpoint: site.endpoint('safebooru-posts'),
        variables: {'search': tags, 'pid': '1'},
      );
      expect(search.uri.queryParameters['tags'], tags);
      expect(search.uri.queryParameters['pid'], '1');
      final reader = resolver.resolve(
        baseUri: site.baseUri,
        endpoint: site.endpoint('safebooru-reader'),
        variables: {'idCode': '7398826'},
      );
      expect(reader.uri.queryParameters['id'], '7398826');
    },
  );
}
