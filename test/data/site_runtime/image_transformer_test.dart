import 'dart:convert';

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/demo_sites/jmcomic_definition.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/reader/reader_quality_selector.dart';
import 'package:catweb/data/site_runtime/page_script_result.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const compiler = SiteCompiler();
  final jm = buildJmcomicDefinition('test');
  test('only chapter thumbnails are bound and v8 rules need no migration', () {
    final json = jsonDecode(jsonEncode(jm)) as Map<String, dynamic>;
    final compiled = compiler.compileJson(json);
    expect(compiled.definition.imageTransformers, jm.imageTransformers);
    expect(compiled.parsers['jm-chapter-parser']!.config.imageTransforms, {
      'thumbnail': 'jm-unscramble',
    });
    for (final p in compiled.parsers.values) {
      if (p.id != 'jm-chapter-parser') {
        expect(p.config.imageTransforms, isEmpty);
      }
    }
    expect(
      compiled.definition.options.requestProcessor.applies(
        ProcessorTarget.image,
      ),
      isFalse,
    );
    json.remove('imageTransformers');
    for (final p in json['parsers']) {
      p['config'].remove('imageTransforms');
    }
    expect(compiler.compileJson(json).definition.imageTransformers, isEmpty);
  });

  test('rejects missing, duplicate, empty and non-image bindings', () {
    final rule = jm.imageTransformers.single;
    final invalid = [
      jm.copyWith(imageTransformers: []),
      jm.copyWith(imageTransformers: [rule, rule]),
      jm.copyWith(imageTransformers: [rule.copyWith(script: ' ')]),
      jm.copyWith(
        parsers: [
          for (final p in jm.parsers)
            p.copyWith(
              config: p.config.copyWith(imageTransforms: {'title': rule.id}),
            ),
        ],
      ),
    ];
    for (final site in invalid) {
      expect(
        () => compiler.compile(site),
        throwsA(isA<SiteCompileException>()),
      );
    }
  });

  test('page scripts preserve arbitrary metadata and same-URL qualities', () {
    final decoded =
        decodePageScript(
              EndpointKind.reader,
              jsonEncode({
                'image': {'url': 'same'},
                'largerImage': {
                  'url': 'same',
                  'transformerId': 'grid',
                  'processingContext': {'title': 'raw'},
                },
                'rawImage': {
                  'url': 'same',
                  'transformerId': 'grid',
                  'processingContext': {'title': 'other'},
                },
              }),
            ).data
            as ImageReaderResult;
    final quality = ReaderQualitySelector(decoded, ImageQuality.defaultQ);
    expect(quality.canLoad(ImageQuality.larger), isTrue);
    quality.selected = ImageQuality.larger;
    expect(
      quality.image,
      const ImageResult(
        url: 'same',
        transformerId: 'grid',
        processingContext: {'title': 'raw'},
      ),
    );
    expect(quality.canLoad(ImageQuality.original), isTrue);
  });
}
