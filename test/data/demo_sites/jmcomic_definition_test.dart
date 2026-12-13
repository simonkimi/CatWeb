import 'package:catweb/data/demo_sites/jmcomic_definition.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('jmcomic definition compiles', () {
    final compiled = const SiteCompiler().compile(
      buildJmcomicDefinition('jmcomic'),
    );
    expect(compiled.endpoints['jm-category']?.kind, EndpointKind.list);
    expect(compiled.endpoints['jm-ranking']?.kind, EndpointKind.list);
    expect(compiled.endpoints['jm-search']?.kind, EndpointKind.list);
    expect(compiled.endpoints['jm-album']?.kind, EndpointKind.gallery);
    expect(compiled.endpoints['jm-album']?.source, isA<FetchEndpointSource>());
    final album =
        compiled.endpoints['jm-album']!.config as GalleryEndpointConfig;
    expect(album.group, 'jm-chapter');
    expect(compiled.endpoints['jm-chapter']?.kind, EndpointKind.gallery);
    final chapter =
        compiled.endpoints['jm-chapter']!.config as GalleryEndpointConfig;
    expect(chapter.reader, 'jm-reader');
    expect(chapter.group, isNull);
    expect(compiled.endpoints['jm-reader']?.kind, EndpointKind.reader);
    expect(
      compiled.endpoints['jm-category']?.pagination,
      isA<FixedPaginationRule>(),
    );
  });
}
