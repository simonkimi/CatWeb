import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'both processor configurations round-trip with explicit target selection',
    () {
      final options = SiteOptions(
        requestProcessor: const NetworkProcessorOptions(
          enabled: true,
          script: 'return null;',
          targets: ProcessorTarget.values,
          cacheable: true,
        ),
        responseProcessor: const NetworkProcessorOptions(
          enabled: true,
          script: 'return {kind:"json",value:{}};',
          targets: [ProcessorTarget.image],
        ),
      );
      expect(SiteOptions.fromJson(options.toJson()), options);
      expect(options.requestProcessor.toJson(), isNot(contains('version')));
      expect(options.responseProcessor.toJson(), isNot(contains('version')));
      expect(options.requestProcessor.applies(ProcessorTarget.fetch), isTrue);
      expect(
        options.responseProcessor.applies(ProcessorTarget.document),
        isFalse,
      );
      expect(const SiteOptions().requestProcessor.enabled, isFalse);
    },
  );
  test('schema 6 and legacy headerScript are rejected before import', () {
    expect(
      () => const SiteCompiler().compileJson({'schemaVersion': 6}),
      throwsA(isA<SiteCompileException>()),
    );
    expect(
      () => const SiteCompiler().compileJson({
        'schemaVersion': SiteDefinition.currentSchemaVersion,
        'options': {'headerScript': 'return {};'},
      }),
      throwsA(
        isA<SiteCompileException>().having(
          (e) => e.toString(),
          'message',
          contains('headerScript'),
        ),
      ),
    );
  });
  test(
    'image processing context is immutable and enters resource identity',
    () {
      final data = <String, Object?>{
        'chapter': '1',
        'params': <String, Object?>{'keyId': 'chapter-key'},
      };
      final a = ImageResourceDescriptor.fromUrl(
        'https://example.com/a',
        processingContext: data,
      );
      data['chapter'] = '2';
      expect(a.processingContext['chapter'], '1');
      expect(() => a.processingContext['x'] = 1, throwsUnsupportedError);
      ImageResourceKey key(Map<String, Object?> c, String processor) =>
          ImageResourceKey(
            siteId: 's',
            uri: a.uri,
            cacheIdentity: 'a',
            variant: ImageResourceVariant.reader,
            processingContext: c,
            processorIdentity: processor,
          );
      expect(key({'a': 1, 'b': 2}, 'v1'), key({'b': 2, 'a': 1}, 'v1'));
      expect(key({'a': 1}, 'v1'), isNot(key({'a': 2}, 'v1')));
      expect(key({'a': 1}, 'v1'), isNot(key({'a': 1}, 'v2')));
    },
  );
}
