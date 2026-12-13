import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('group link must target a gallery that has a reader and no group', () {
    expect(
      () => const SiteCompiler().compile(_site(group: 'chapter')),
      returnsNormally,
    );
    expect(
      () => const SiteCompiler().compile(_site(group: 'reader')),
      throwsA(
        isA<SiteCompileException>().having(
          (error) => error.toString(),
          'message',
          contains('group link must target a gallery'),
        ),
      ),
    );
    expect(
      () => const SiteCompiler().compile(
        _site(group: 'nested', nestedGroup: 'chapter'),
      ),
      throwsA(
        isA<SiteCompileException>().having(
          (error) => error.toString(),
          'message',
          contains('cannot contain another group'),
        ),
      ),
    );
    expect(
      () => const SiteCompiler().compile(_site(group: 'bare')),
      throwsA(
        isA<SiteCompileException>().having(
          (error) => error.toString(),
          'message',
          contains('must configure a reader'),
        ),
      ),
    );
  });

  test('retarget rewrites a gallery group link', () {
    const endpoint = EndpointRule(
      id: 'album',
      name: 'Album',
      source: EndpointSource.script(source: 'return {};'),
      config: EndpointConfig.gallery(
        pagination: PaginationRule.none(),
        reader: 'reader',
        group: 'chapter',
      ),
    );
    final moved = endpoint.retarget('chapter', 'next');
    final config = moved.config as GalleryEndpointConfig;
    expect(config.group, 'next');
    expect(config.reader, 'reader');
  });
}

SiteDefinition _site({required String group, String? nestedGroup}) {
  return SiteDefinition(
    schemaVersion: SiteDefinition.currentSchemaVersion,
    meta: const SiteMeta(
      id: 'groups',
      name: 'Groups',
      baseUrl: 'https://example.com/',
    ),
    endpoints: [
      EndpointRule(
        id: 'album',
        name: 'Album',
        source: const EndpointSource.script(source: 'return {};'),
        config: EndpointConfig.gallery(
          pagination: const PaginationRule.none(),
          group: group,
        ),
      ),
      const EndpointRule(
        id: 'chapter',
        name: 'Chapter',
        source: EndpointSource.script(source: 'return {};'),
        config: EndpointConfig.gallery(
          pagination: PaginationRule.none(),
          reader: 'reader',
        ),
      ),
      EndpointRule(
        id: 'nested',
        name: 'Nested',
        source: const EndpointSource.script(source: 'return {};'),
        config: EndpointConfig.gallery(
          pagination: const PaginationRule.none(),
          reader: 'reader',
          group: nestedGroup,
        ),
      ),
      const EndpointRule(
        id: 'bare',
        name: 'Bare',
        source: EndpointSource.script(source: 'return {};'),
        config: EndpointConfig.gallery(pagination: PaginationRule.none()),
      ),
      const EndpointRule(
        id: 'reader',
        name: 'Reader',
        source: EndpointSource.script(source: 'return {};'),
        config: EndpointConfig.reader(),
      ),
    ],
  );
}
