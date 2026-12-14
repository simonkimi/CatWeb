import 'package:catweb/data/demo_sites/ehentai_debug_definition.dart';
import 'package:catweb/data/demo_sites/safebooru_definition.dart';
import 'package:catweb/data/site_runtime/request_resolver.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:flutter_test/flutter_test.dart';

const _resolver = RequestResolver();

EndpointRule _endpoint(RequestRule request) => EndpointRule(
  id: 'reader',
  name: 'Reader',
  source: EndpointSource.fetch(
    main: PageRequestRule(format: DocumentFormat.json, request: request),
    parserId: 'parser',
  ),
  config: const EndpointConfig.reader(),
);

ResolvedRequest _resolve(
  RequestRule request, {
  Map<String, Object?> variables = const {},
  Map<String, Object?> parent = const {},
}) => _resolver.resolve(
  baseUri: Uri.parse('https://example.com/'),
  endpointId: 'reader',
  source: 'main',
  request: request,
  cachePolicy: EndpointCachePolicy.networkFirst,
  variables: variables,
  parent: parent,
);

SiteDefinition _definition(RequestRule request) => SiteDefinition(
  schemaVersion: SiteDefinition.currentSchemaVersion,
  meta: const SiteMeta(
    id: 'test',
    name: 'Test',
    baseUrl: 'https://example.com/',
  ),
  endpoints: [_endpoint(request)],
  parsers: const [
    ParserRule(
      id: 'parser',
      name: 'Parser',
      kind: EndpointKind.reader,
      config: ParserConfig(),
    ),
  ],
);

void main() {
  group('case-insensitive matching', () {
    test('matches every variable mode without changing values or prefixes', () {
      expect(
        _resolver.resolveText(
          r'${idcode}|${IDCODE!}|${IdCode??fallback}|${PreFix?IDcode}|${?IDCODE}|${MISSING??DeFault}',
          {'idCode': 'AbC'},
        ),
        'AbC|AbC|AbC|PreFixAbC|AbC|DeFault',
      );
      expect(
        _resolver.resolveText(r'${LOCAL.VALUE}', {'local.Value': 'Kept'}),
        'Kept',
      );
    });

    test('matches the parent namespace and each nested property', () {
      expect(
        _resolver.resolveText(
          r'${PARENT:META.TOKEN!}|${_P?Parent:PART}',
          {},
          parent: {
            'Meta': {'Token': 'AbC'},
            'part': 1,
          },
        ),
        'AbC|_P1',
      );
    });

    test('later keys win even when an earlier spelling matches exactly', () {
      expect(
        _resolver.resolveText(r'${idcode}|${IDCODE}|${idCode}', {
          'idcode': 'first',
          'idCode': 'last',
        }),
        'last|last|last',
      );
    });
  });

  group('optional interpolation', () {
    test('renders a literal prefix and multiple placeholders', () {
      expect(
        _resolver.resolveText(r'post${_p?part}-${?name}${/page/?page}', {
          'part': 1,
          'name': 'cat',
          'page': 2,
        }),
        'post_p1-cat/page/2',
      );
    });

    for (final variables in <Map<String, Object?>>[
      {},
      {'part': null},
      {'part': ''},
    ]) {
      test('omits empty optional segments for $variables', () {
        final result = _resolve(
          const RequestRule(
            method: RequestMethod.get,
            url: r'/post${_p?part}.json',
            query: {'q': r'before${?part}after'},
            headers: {'X-Part': r'part${_p?part}'},
            body: RequestBodyRule.text(r'before${_p?part}after'),
          ),
          variables: variables,
        );
        expect(result.uri.toString(), 'https://example.com/post.json');
        expect(result.headers, isEmpty);
        expect((result.body as TextResolvedRequestBody).value, 'beforeafter');
        expect(_resolver.resolveText(r'${?part}', variables), '');
      });
    }

    test('zero and false remain present and render with prefixes', () {
      final result = _resolve(
        const RequestRule(
          method: RequestMethod.get,
          url: r'/post${_p?part}',
          query: {'enabled': r'${?enabled}'},
          headers: {'X-Enabled': r'flag=${?enabled}'},
          body: RequestBodyRule.json({
            'part': r'${?part}',
            'enabled': r'${?enabled}',
            'prefixed': r'${_p?part}',
          }),
        ),
        variables: {'part': 0, 'enabled': false},
      );
      expect(result.uri.path, '/post_p0');
      expect(result.uri.queryParameters, {'enabled': 'false'});
      expect(result.headers, {'X-Enabled': 'flag=false'});
      expect((result.body as JsonResolvedRequestBody).value, {
        'part': 0,
        'enabled': false,
        'prefixed': '_p0',
      });
    });

    test('any empty optional removes the entire query or header entry', () {
      final result = _resolve(
        const RequestRule(
          method: RequestMethod.get,
          url: '/posts',
          query: {'drop': r'${?part}-${?missing}', 'keep': r'${_p?part}'},
          headers: {'X-Drop': r'${?part}-${?missing}', 'X-Keep': r'${_p?part}'},
        ),
        variables: {'part': 1},
      );
      expect(result.uri.queryParameters, {'keep': '_p1'});
      expect(result.headers, {'X-Keep': '_p1'});
    });

    test('removes an omitted query even when it was already in the URL', () {
      final result = _resolve(
        const RequestRule(
          method: RequestMethod.get,
          url: '/posts?part=old#images',
          query: {'part': r'${?part}'},
        ),
      );
      expect(result.uri.toString(), 'https://example.com/posts#images');
      expect(result.uri.hasQuery, isFalse);
    });

    test(
      'renders optional URL query segments without dropping surrounding text',
      () {
        final result = _resolve(
          const RequestRule(
            method: RequestMethod.get,
            url: r'/posts?fixed=1${&part=?part}',
          ),
        );
        expect(result.uri.queryParameters, {'fixed': '1'});
        final present = _resolve(
          const RequestRule(
            method: RequestMethod.get,
            url: r'/posts?fixed=1${&part=?part}',
          ),
          variables: {'part': 2},
        );
        expect(present.uri.queryParameters, {'fixed': '1', 'part': '2'});
        final first = _resolve(
          const RequestRule(
            method: RequestMethod.get,
            url: r'/posts${?part=?part}',
          ),
          variables: {'part': 2},
        );
        expect(first.uri.toString(), 'https://example.com/posts?part=2');
        final missing = _resolve(
          const RequestRule(
            method: RequestMethod.get,
            url: r'/posts${?part=?part}',
          ),
        );
        expect(missing.uri.toString(), 'https://example.com/posts');
      },
    );

    test('omits JSON and form fields and JSON list elements', () {
      final json = _resolve(
        const RequestRule(
          method: RequestMethod.get,
          url: '/',
          body: RequestBodyRule.json({
            'drop': r'${_p?missing}',
            'nested': {'drop': r'x${?missing}', 'keep': r'${?part}'},
            'items': [r'${?missing}', r'${?part}'],
          }),
        ),
        variables: {'part': 1},
      );
      expect((json.body as JsonResolvedRequestBody).value, {
        'nested': {'keep': 1},
        'items': [1],
      });
      final form = _resolve(
        const RequestRule(
          method: RequestMethod.get,
          url: '/',
          body: RequestBodyRule.form({
            'drop': r'${?missing}',
            'keep': r'${_p?part}',
          }),
        ),
        variables: {'part': 1},
      );
      expect((form.body as FormResolvedRequestBody).fields, {'keep': '_p1'});
    });

    test(
      'an empty root JSON template resolves without leaking an omission marker',
      () {
        final result = _resolve(
          const RequestRule(
            method: RequestMethod.get,
            url: '/',
            body: RequestBodyRule.json(r'${?part}'),
          ),
        );
        expect((result.body as JsonResolvedRequestBody).value, '');
      },
    );

    test(
      'preserves existing required, default and dotted variable behavior',
      () {
        expect(
          _resolver.resolveText(
            r'${name}|${name??}|${name??default}|${part??0}|${local.value!}',
            {'part': 0, 'local.value': 'literal key'},
          ),
          '||default|0|literal key',
        );
        expect(_resolver.resolveText(r'${name!}', {'name': ''}), '');
        for (final variables in <Map<String, Object?>>[
          {},
          {'name': null},
        ]) {
          expect(
            () => _resolver.resolveText(r'${name!}', variables),
            throwsA(isA<SiteRuntimeException>()),
          );
        }
      },
    );
  });

  group('parent properties', () {
    test('resolves nested raw JSON properties in every request component', () {
      final result = _resolve(
        const RequestRule(
          method: RequestMethod.get,
          url: r'/post${_p?parent:part}',
          query: {'token': r'${parent:meta.token!}'},
          headers: {'X-Token': r'Bearer ${parent:meta.token!}'},
          body: RequestBodyRule.json({
            'part': r'${?parent:part}',
            'flag': r'${parent:flag}',
          }),
        ),
        variables: {'parent:part': 'must not override the object'},
        parent: {
          'part': 1,
          'flag': false,
          'meta': {'token': 'a&b'},
        },
      );
      expect(result.uri.path, '/post_p1');
      expect(result.uri.queryParameters, {'token': 'a&b'});
      expect(result.headers, {'X-Token': 'Bearer a&b'});
      expect((result.body as JsonResolvedRequestBody).value, {
        'part': 1,
        'flag': false,
      });
    });

    test('missing or non-object intermediate properties follow template modes', () {
      expect(
        _resolver.resolveText(
          r'${parent:missing}|${parent:meta.token??fallback}${_p?parent:part}',
          {},
          parent: {'meta': 'not an object'},
        ),
        '|fallback',
      );
      expect(
        () => _resolver.resolveText(r'${parent:missing!}', {}),
        throwsA(isA<SiteRuntimeException>()),
      );
    });
  });

  group('compiler', () {
    test('accepts new templates and built-in definitions', () {
      const compiler = SiteCompiler();
      compiler.compile(
        _definition(
          const RequestRule(
            method: RequestMethod.get,
            url: r'/post${_p?parent:part}',
            query: {'q': r'${?search}'},
            headers: {'X-Token': r'${Bearer ?parent:token}'},
            body: RequestBodyRule.text(r'${?parent:part} ${name??default}'),
          ),
        ),
      );
      compiler.compile(buildSafebooruDefinition('safebooru'));
      compiler.compile(buildEhentaiDebugDefinition('ehentai'));
    });

    for (final request in [
      const RequestRule(method: RequestMethod.get, url: r'/post${part?}'),
      const RequestRule(
        method: RequestMethod.get,
        url: '/',
        query: {'q': r'${part?}'},
      ),
      const RequestRule(
        method: RequestMethod.get,
        url: '/',
        headers: {'X-Part': r'${part?}'},
      ),
      const RequestRule(
        method: RequestMethod.get,
        url: '/',
        body: RequestBodyRule.text(r'${part?}'),
      ),
      const RequestRule(method: RequestMethod.get, url: r'/${prefix?}'),
      const RequestRule(method: RequestMethod.get, url: r'/${?}'),
      const RequestRule(method: RequestMethod.get, url: r'/${_p?part!}'),
    ]) {
      test('rejects legacy or malformed templates in $request', () {
        expect(
          () => const SiteCompiler().compile(_definition(request)),
          throwsA(isA<SiteCompileException>()),
        );
      });
    }
  });
}
