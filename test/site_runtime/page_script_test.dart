import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/site_runtime/page_script_result.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:test/test.dart';

void main() {
  test('schema v3 endpoints migrate into a fetch source', () {
    final compiled = const SiteCompiler().compileJson({
      'schemaVersion': 3,
      'id': 'site',
      'name': 'Site',
      'baseUrl': 'https://example.com',
      'parsers': [
        {'id': 'list', 'kind': 'list'},
      ],
      'endpoints': [
        {
          'id': 'home',
          'name': 'Home',
          'request': {'method': 'get', 'url': '/'},
          'parserId': 'list',
          'cachePolicy': 'cacheFirst',
          'config': {
            'type': 'list',
            'pagination': {'type': 'none'},
          },
        },
      ],
    });

    expect(compiled.definition.schemaVersion, 4);
    expect(compiled.definition.meta.id, 'site');
    expect(compiled.definition.meta.baseUrl, 'https://example.com');
    expect(compiled.definition.toJson().containsKey('id'), isFalse);
    final source = compiled.endpoint('home').source;
    expect(source, isA<FetchEndpointSource>());
    final fetch = source as FetchEndpointSource;
    expect(fetch.parserId, 'list');
    expect(fetch.request.url, '/');
    expect(fetch.cachePolicy, EndpointCachePolicy.cacheFirst);
    expect(compiled.definition.toJson()['schemaVersion'], 4);
  });

  test('script pages cannot rewrite the request URL', () {
    expect(
      () => const SiteCompiler().compile(
        SiteDefinition(
          schemaVersion: SiteDefinition.currentSchemaVersion,
          meta: const SiteMeta(
            id: 'site',
            name: 'Site',
            baseUrl: 'https://example.com',
          ),
          endpoints: [
            EndpointRule(
              id: 'home',
              name: 'Home',
              source: EndpointSource.script(source: 'return { items: [] };'),
              config: EndpointConfig.list(
                pagination: PaginationRule.continuation(
                  target: ContinuationTarget.url,
                ),
              ),
            ),
          ],
        ),
      ),
      throwsA(
        isA<SiteCompileException>().having(
          (error) => error.errors.join('\n'),
          'errors',
          contains('cannot rewrite the request URL'),
        ),
      ),
    );
  });

  test('page script JSON accepts plain strings for text fields', () {
    final list = decodePageScript(
      EndpointKind.list,
      '{"items":[{"title":"Cat","idCode":"1"}]}',
    );
    final items = (list.data as ListParserResult).items!;
    expect(items.single.title!.raw(), 'Cat');
    expect(items.single.idCode, '1');

    final suggestions = decodePageScript(
      EndpointKind.autocomplete,
      '{"items":[{"title":"tag","complete":"tag:"}]}',
    );
    final suggestion = (suggestions.data as AutoCompleteResult).items!.single;
    expect(suggestion.title, 'tag');
    expect(suggestion.complete, 'tag:');
  });
}
