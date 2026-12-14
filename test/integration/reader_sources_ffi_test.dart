import 'dart:convert';

import 'package:catweb/data/demo_sites/ehentai_debug_definition.dart';
import 'package:catweb/data/demo_sites/safebooru_definition.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/gallery_models.dart';
import 'package:catweb/data/models/subpage_models.dart';
import 'package:catweb/data/reader/image_resolver.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

class _Fixture implements HttpTransport {
  final paths = <String>[];
  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) async {
    paths.add(request.uri.path);
    final body = switch (request.uri.path) {
      '/s/abc/1-1' => '<html><body><div id="i3"><img src="https://test/image"/></div><div id="i7"><a href="https://test/raw">raw</a></div></body></html>',
      '/index.php' => '<posts count="1"><post id="99" preview_url="https://test/preview" sample_url="https://test/image" file_url="https://test/raw" width="400" height="200" sample_width="200" sample_height="100" source="test"/></posts>',
      _ => throw StateError(request.uri.path),
    };
    return RawResponse(statusCode: 200, body: utf8.encode(body));
  }
}

void main() {
  const lib = String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY');
  group('阅读器端点', skip: lib.isEmpty ? 'build native library' : false, () {
    setUpAll(() => RustLib.init(externalLibrary: ExternalLibrary.open(lib)));
    tearDownAll(RustLib.dispose);
    late _Fixture transport;
    setUp(() => transport = _Fixture());
    DefaultSiteExecutor create(SiteDefinition rule) => DefaultSiteExecutor(
      site: const SiteCompiler().compile(rule),
      transport: transport,
      parser: const RustParserEngine(),
      environment: InMemoryEnvironmentStore(),
    );

    test('EH 请求条目目标并解析普通图和原图', () async {
      final executor = create(buildEhentaiDebugDefinition('eh'));
      final target = ReaderTarget.fromItem(
        GalleryItemModel(const DetailPreviewItem(target: 'abc/1-1')),
        executor.site.endpoint('eh-reader'),
        RequestContext({'idCode': 'gallery'}),
      );
      final result = await ImageResolver(executor)
          .resolve(target, CancellationScope());
      expect(transport.paths, ['/s/abc/1-1']);
      expect(result.image?.url, 'https://test/image');
      expect(result.rawImage?.url, 'https://test/raw');
    });

    test('Safebooru 使用帖子 XML 解析多画质，无额外文档请求', () async {
      final executor = create(buildSafebooruDefinition('safe'));
      final list = await executor.execute(
        SiteOperation<ListParserResult>(endpointId: 'safebooru-posts'),
        CancellationScope(),
      );
      final item = ListItemModel(list.data.items!.single, list.context);
      final target = ReaderTarget.fromItem(
        item,
        executor.site.endpoint('safebooru-reader'),
        RequestContext(),
      );
      final result = await ImageResolver(executor)
          .resolve(target, CancellationScope());
      expect(transport.paths, ['/index.php']);
      expect(item.previewImage?.url, 'https://test/preview');
      expect(result.image?.url, 'https://test/image');
      expect(result.rawImage?.url, 'https://test/raw');
      expect(result.rawImage?.width, 400);
    });

    test('已有 v8 JM 规则仍能解析父数据中的地址', () async {
      const rule = SiteDefinition(
        schemaVersion: 8,
        meta: SiteMeta(id: 'jm', name: 'JM', baseUrl: 'https://test/'),
        parsers: [
          ParserRule(
            id: 'jm-reader-parser',
            name: '阅读器',
            kind: EndpointKind.reader,
            config: ParserConfig(
              selectors: {
                ParserSelectorKey.imageUrl: SelectorRule(
                  selector: 'url',
                  queryType: SelectorQueryType.jsonPath,
                ),
              },
            ),
          ),
        ],
        endpoints: [
          EndpointRule(
            id: 'jm-reader',
            name: '阅读器',
            source: EndpointSource.parent(parserId: 'jm-reader-parser'),
            config: EndpointConfig.reader(),
          ),
        ],
      );
      final executor = create(
        const SiteCompiler()
            .compileJson(jsonDecode(jsonEncode(rule)))
            .definition,
      );
      final target = ReaderTarget.fromItem(
        GalleryItemModel(
          const DetailPreviewItem(
            parentData: DocumentFragment(
              format: DocumentFormat.json,
              content: '{"url":"https://test/jm.jpg"}',
            ),
          ),
        ),
        executor.site.endpoint('jm-reader'),
        RequestContext(),
      );
      final result = await ImageResolver(executor)
          .resolve(target, CancellationScope());
      expect(result.image?.url, 'https://test/jm.jpg');
      expect(transport.paths, isEmpty);
    });
  });
}
