import 'dart:convert';

import 'package:catweb/data/demo_sites/jmcomic_definition.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('页面比例独立保存，旧规则可缺省，非法比例不能导入', () {
    const compiler = SiteCompiler();
    final rule = buildJmcomicDefinition('jm');
    final json = jsonDecode(jsonEncode(rule)) as Map<String, dynamic>;
    final pages = json['endpoints'] as List;
    final decoded = compiler.compileJson(json);
    expect(decoded.endpoint('jm-category').defaultAspectRatio, 3 / 4);
    expect(decoded.endpoint('jm-chapter').defaultAspectRatio, 3 / 4);
    expect(decoded.endpoint('jm-reader').defaultAspectRatio, 2 / 3);
    for (final page in pages) {
      page['config'].remove('defaultAspectRatio');
    }
    final legacy = compiler.compileJson(json);
    for (final page in legacy.endpoints.values) {
      expect(page.defaultAspectRatio, isNull);
      expect(page.config.toJson(), isNot(contains('defaultAspectRatio')));
    }
    for (final ratio in [0, -1, double.nan, double.infinity]) {
      pages.first['config']['defaultAspectRatio'] = ratio;
      expect(
        () => compiler.compileJson(json),
        throwsA(isA<SiteCompileException>()),
      );
    }
  });

  test('直连来源只允许阅读器，JSON 导入与导出保留来源', () {
    const compiler = SiteCompiler();
    final rule = buildJmcomicDefinition('jm');
    final decoded = compiler.compileJson(jsonDecode(jsonEncode(rule)));
    expect(decoded.endpoint('jm-reader').source.toJson(), {
      'type': 'directImage',
    });
    expect(decoded.parsers.containsKey('jm-reader-parser'), isFalse);
    for (final endpoint in rule.endpoints.where(
      (page) => page.kind != EndpointKind.reader,
    )) {
      expect(
        () => compiler.compile(
          rule.copyWith(
            endpoints: [
              for (final page in rule.endpoints)
                page.id == endpoint.id
                    ? page.copyWith(source: const EndpointSource.directImage())
                    : page,
            ],
          ),
        ),
        throwsA(isA<SiteCompileException>()),
      );
    }
  });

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
