import 'package:catweb/data/cache/site_cache.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:test/test.dart';

void main() {
  test('cache flag maps to a max age and leaves the default untouched', () {
    const standard = SiteOptions();
    expect(standard.cacheMaxStale, isNull);
    expect(
      const SiteOptions(cacheMode: SiteCacheMode.temporary).cacheMaxStale,
      Duration.zero,
    );
    expect(
      const SiteOptions(cacheMode: SiteCacheMode.permanent).cacheMaxStale,
      const Duration(days: 36500),
    );
    expect(
      const SiteOptions(
        cacheMode: SiteCacheMode.days,
        cacheDays: 7,
      ).cacheMaxStale,
      const Duration(days: 7),
    );

    final store = MemCacheStore();
    addTearDown(store.close);
    final options = CacheOptions(
      store: store,
      maxStale: const Duration(days: 14),
    );
    expect(applySiteCacheFlag(options, standard).maxStale, options.maxStale);
    expect(
      applySiteCacheFlag(
        options,
        const SiteOptions(cacheMode: SiteCacheMode.days, cacheDays: 3),
      ).maxStale,
      const Duration(days: 3),
    );
  });

  test('site options no longer serialize a flags string', () {
    final json = const SiteOptions(ignoreCertificate: true).toJson();
    expect(json.containsKey('flags'), isFalse);
    expect(json['ignoreCertificate'], isTrue);
    expect(json['cacheMode'], 'standard');
  });

  test('days cache requires a positive day count', () {
    expect(
      () => const SiteCompiler().compile(
        SiteDefinition(
          schemaVersion: SiteDefinition.currentSchemaVersion,
          meta: SiteMeta(
            id: 'site',
            name: 'Site',
            baseUrl: 'https://example.com',
          ),
          options: SiteOptions(cacheMode: SiteCacheMode.days, cacheDays: 0),
        ),
      ),
      throwsA(isA<SiteCompileException>()),
    );
  });
}
