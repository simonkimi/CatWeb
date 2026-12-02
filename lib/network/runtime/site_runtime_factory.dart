import 'package:catweb/data/cache/site_cache.dart';
import 'package:catweb/data/database/cookie_jar_storage.dart';
import 'package:catweb/data/database/daos/cookie_jar_dao.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/data/translation/site_translation_parser.dart';
import 'package:catweb/data/translation/site_translation_service.dart';
import 'package:catweb/network/interceptor/http_dump_interceptor.dart';
import 'package:catweb/network/runtime/dio_http_transport.dart';
import 'package:catweb/network/runtime/site_dio_factory.dart';
import 'package:catweb/network/runtime/site_session.dart';
import 'package:cookie_jar/cookie_jar.dart';

final class SiteRuntimeFactory {
  const SiteRuntimeFactory({
    required this.cacheForSite,
    required this.imageConcurrency,
    required this.cookieJarDao,
    this.translations,
    this.isDark = parserUsesLightTheme,
  });

  final SiteCache Function(String uuid) cacheForSite;
  final int Function() imageConcurrency;
  final CookieJarDao cookieJarDao;
  final SiteTranslationService? translations;
  final bool Function() isDark;

  SiteSession create({
    required SiteDefinition definition,
    required WebTableData entity,
    required ParserEngine parser,
    required EnvironmentStore environment,
  }) {
    final cache = cacheForSite(entity.uuid);
    final configuredConcurrency =
        SiteSettings.parse(entity.settings).concurrencyCount ??
        imageConcurrency();
    final cookieJar = PersistCookieJar(
      ignoreExpires: false,
      storage: CookieJarStorage(entity.uuid, cookieJarDao),
    );
    final clients = const SiteDioFactory().create(
      definition: definition,
      cookieJar: cookieJar,
      documentCacheOptions: cache.documentOptions,
      imageCacheOptions: cache.imageOptions,
      dumpHttp: debugHttpDumpEnabled,
    );
    return SiteSession(
      definition: definition,
      parser:
          translations != null &&
              parser is RustParserEngine &&
              parser.dictionary == null
          ? SiteTranslationParser(
              uuid: entity.uuid,
              translations: translations!,
              parser: parser,
            )
          : parser,
      environment: environment,
      documentDio: clients.document,
      imageDio: clients.image,
      cookieJar: cookieJar,
      documentCacheOptions: cache.documentOptions,
      imageCacheOptions: cache.imageOptions,
      imageConcurrency: configuredConcurrency < 1 ? 1 : configuredConcurrency,
      failureMapper: const SiteRuntimeFailureMapper(),
      isDark: isDark,
    );
  }
}
