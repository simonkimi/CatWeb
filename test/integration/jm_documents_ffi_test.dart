import 'dart:convert';
import 'dart:ui' as ui;

import 'package:catweb/data/demo_sites/jmcomic_definition.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/gallery_models.dart';
import 'package:catweb/data/reader/image_resolver.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/src/rust/api/parser.dart' as native;
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mime/mime.dart';

void main() {
  const library = String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY');
  group(
    'JM documents',
    skip: library.isEmpty ? 'build native library' : false,
    () {
      setUpAll(
        () => RustLib.init(externalLibrary: ExternalLibrary.open(library)),
      );
      tearDownAll(RustLib.dispose);
      test(
        'JM strip boundaries and remainder match Python row order',
        () async {
          final rule = buildJmcomicDefinition('jm').imageTransformers.single;
          // Grayscale PNGs with one pixel per row whose value is its row index.
          for (final (height, fixture) in [
            (
              37,
              'iVBORw0KGgoAAAANSUhEUgAAAAEAAAAlCAAAAACmQ9x1AAAAO0lEQVR4nAXBBwJCAAAAwCM0rIwyQ/j/G90hELqJxBJ3D08vqUyuUHqr1Bqtj69ObzCazH4Wq83f7nBeP5gCm7Sv5HAAAAAASUVORK5CYII=',
            ),
            (
              40,
              'iVBORw0KGgoAAAANSUhEUgAAAAEAAAAoCAAAAAAa3c+rAAAAP0lEQVR4nAXBBwJCAAAAwKNSQlPZZOX/P3SHQOjg6CRydhG7SqQyN3cPTy9vuY+vQqlSa7Q6vcHPaDJbrP62HVCMAw1qdN6TAAAAAElFTkSuQmCC',
            ),
          ]) {
            // JmImageTool.get_num(220980, chapterId, "00001")
            for (final (id, count) in [
              (220979, 0),
              (220980, 10),
              (268849, 10),
              (268850, 6),
              (421925, 18),
              (421926, 14),
              (450000, 10),
            ]) {
              final output = await native.runImageTransformer(
                source: rule.script,
                bytes: base64Decode(fixture),
                url:
                    'https://cdn.example.com/media/photos/$id/00001.webp?v=123',
                variant: 'reader',
                contextJson: jsonEncode({
                  'chapterId': id,
                  'scrambleId': 220980,
                  'filename': '00001',
                }),
              );
              if (count == 0) {
                expect(output, isNull);
                continue;
              }
              expect(
                lookupMimeType('00001.webp', headerBytes: output!),
                'image/png',
              );
              final codec = await ui.instantiateImageCodec(output);
              final image = (await codec.getNextFrame()).image;
              final pixels = (await image.toByteData())!;
              final size = height ~/ count;
              final rows = [
                for (var block = count - 1; block >= 0; block--)
                  for (
                    var y = block * size;
                    y < (block == count - 1 ? height : (block + 1) * size);
                    y++
                  )
                    y,
              ];
              expect(
                [for (var y = 0; y < image.height; y++) pixels.getUint8(y * 4)],
                rows,
                reason: 'chapter $id, height $height',
              );
              image.dispose();
              codec.dispose();
            }
          }
        },
      );
      test(
        'autocomplete uses additional HTML with explicit main JSON',
        () async {
          final result = await const RustParserEngine().parse(
            ParseJob<AutoCompleteResult>(
              mainFormat: DocumentFormat.json,
              endpoint: const EndpointRule(
                id: 'search',
                name: 'search',
                source: EndpointSource.fetch(
                  parserId: 'search',
                  main: PageRequestRule(
                    format: DocumentFormat.json,
                    request: RequestRule(method: RequestMethod.get, url: '/'),
                  ),
                ),
                config: EndpointConfig.autocomplete(),
              ),
              parser: const ParserRule(
                id: 'search',
                name: 'search',
                kind: EndpointKind.autocomplete,
                config: ParserConfig(
                  selectors: {
                    'item': SelectorRule(source: 'suggestions', selector: 'li'),
                    'title': SelectorRule(queryType: SelectorQueryType.self),
                    'subtitle': SelectorRule(
                      source: 'main',
                      queryType: SelectorQueryType.jsonPath,
                      selector: 'category',
                    ),
                  },
                ),
              ),
              response: RawResponse(
                statusCode: 200,
                body: utf8.encode('{"category":"books"}'),
              ),
              additional: {
                'suggestions': (
                  format: DocumentFormat.html,
                  isRequired: true,
                  response: RawResponse(
                    statusCode: 200,
                    body: utf8.encode('<ul><li>cat</li></ul>'),
                  ),
                  error: null,
                ),
              },
            ),
            CancellationScope(),
          );
          expect(result.data.items!.single.title, 'cat');
          expect(result.data.items!.single.subtitle, 'books');
        },
      );

      test('comments, chapter extra and missing sources', () async {
        final transport = _Fixture();
        final executor = DefaultSiteExecutor(
          site: const SiteCompiler().compile(buildJmcomicDefinition('jm')),
          transport: transport,
          parser: const RustParserEngine(),
          environment: InMemoryEnvironmentStore(),
        );
        Future<DetailParserResult> detail(
          String page,
          String id, [
          RequestContext? context,
        ]) async => (await executor.execute(
          SiteOperation<DetailParserResult>(
            endpointId: 'jm-$page',
            inputs: {'idCode': id},
            context: context,
          ),
          CancellationScope(),
        )).data;
        final album = await detail('album', '42');
        expect(album.title?.raw(), 'A');
        expect(album.coverImage?.url, r'${mirror:cdn}/media/albums/42_3x4.jpg');
        expect(album.groups.single.target, '81');
        final c = album.comments!.single;
        expect(
          [c.username?.raw(), c.content?.raw(), c.score?.raw(), c.time?.raw()],
          ['用户甲', '你好', '0', '今天'],
        );
        final chapter = await executor.execute(
          SiteOperation<DetailParserResult>(
            endpointId: 'jm-chapter',
            inputs: {'idCode': '81'},
          ),
          CancellationScope(),
        );
        expect(chapter.data.previews, hasLength(2));
        expect(
          chapter.data.previews!.first.previewImage?.url,
          r'${mirror:cdn}/media/photos/81/01.jpg',
        );
        expect(transport.templates, 1);
        expect(chapter.context.environment['extra:scramble_id'], '12345');
        for (final preview in chapter.data.previews!) {
          expect(preview.previewImage?.transformerId, 'jm-unscramble');
          expect(preview.previewImage?.processingContext, {
            'chapterId': 81,
            'scrambleId': 12345,
            'filename': preview == chapter.data.previews!.first ? '01' : '02',
          });
          expect(preview.parentData, isNull);
          final target = ReaderTarget.fromItem(
            GalleryItemModel(preview, chapter.context),
            executor.site.endpoint('jm-reader'),
            chapter.context,
          );
          expect(target, isA<DirectImageTarget>());
          final reader = await ImageResolver(executor)
              .resolve(target, CancellationScope());
          expect(reader.image, same(preview.previewImage));
          expect(reader.image?.url, isNotEmpty);
        }
        transport.emptyTemplate = true;
        final missing = await detail('chapter', '83', chapter.context);
        expect(missing.envs.single.value, isNull);
        expect(missing.previews!.first.previewImage?.processingContext, {
          'chapterId': 83,
          'scrambleId': 220980,
          'filename': '01',
        });
        expect(missing.errors, isNotEmpty);
        transport.fail = true;
        expect((await detail('album', '42')).comments, isEmpty);
        final failed = await executor.execute(
          SiteOperation<DetailParserResult>(
            endpointId: 'jm-chapter',
            inputs: {'idCode': '82'},
            context: chapter.context,
          ),
          CancellationScope(),
        );
        expect(failed.context.environment['extra:scramble_id'], isNull);
        expect(failed.data.previews, hasLength(2));
      });
    },
  );
}

class _Fixture implements HttpTransport {
  bool fail = false;
  bool emptyTemplate = false;
  int templates = 0;
  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) async {
    if (fail && request.source != 'main') {
      throw const SiteRuntimeException('offline');
    }
    if (request.source == 'template') templates++;
    final body = switch (request.uri.path) {
      '/album' => '{"id":"42","name":"A","series":[{"id":"81","name":"第1话"}],"list":[{"content":"错源"}]}',
      '/forum' => '{"list":[{"nickname":"","username":"用户甲","content":"<b>你好</b>","addtime":"今天","likes":0}]}',
      '/chapter' => '{"id":"81","name":"第1话","images":["01.jpg","02.jpg"]}',
      '/chapter_view_template' =>
        emptyTemplate ? '<html><body>no template</body></html>' : '<html><head><script>var scramble_id = 12345;</script></head></html>',
      _ => throw StateError(request.uri.path),
    };
    return RawResponse(statusCode: 200, body: utf8.encode(body));
  }
}
