import 'dart:io';

import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/network/interceptor/encode_transform.dart';
import 'package:catweb/network/interceptor/http_dump_interceptor.dart';
import 'package:catweb/network/interceptor/network_processor_interceptor.dart';
import 'package:catweb/network/interceptor/site_option_rules_interceptor.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:dio_http_formatter/dio_http_formatter.dart';

import 'session_cookie_jar.dart';

/// 一个站点会话使用的文档与图片 Dio 客户端。
final class SiteDioClients {
  const SiteDioClients({required this.document, required this.image});

  final Dio document;
  final Dio image;
}

/// 按站点定义创建隔离 Dio 客户端的工厂。
///
/// 文档与图片共享 cookie jar，但使用各自的缓存配置和生命周期。
final class SiteDioFactory {
  const SiteDioFactory();

  /// 创建站点专用客户端。
  ///
  /// [siteId] 写入处理器缓存键。正式会话传数据库 uuid，不使用规则 id。
  SiteDioClients create({
    required SiteDefinition definition,
    required CookieJar cookieJar,
    required CacheOptions documentCacheOptions,
    required CacheOptions imageCacheOptions,
    required String siteId,
    bool dumpHttp = false,
    HttpDumpSink? dumpSink,
  }) {
    final sessionCookies = cookieJar is SessionCookieJar
        ? cookieJar
        : SessionCookieJar(cookieJar);
    final sink = dumpSink ?? (dumpHttp ? HttpDumpSink() : null);
    return SiteDioClients(
      document: _createClient(
        definition: definition,
        cookieJar: sessionCookies,
        cacheOptions: documentCacheOptions,
        image: false,
        siteId: siteId,
        dumpSink: sink,
      ),
      image: _createClient(
        definition: definition,
        cookieJar: sessionCookies,
        cacheOptions: imageCacheOptions,
        image: true,
        siteId: siteId,
        dumpSink: sink,
      ),
    );
  }

  Dio _createClient({
    required SiteDefinition definition,
    required CookieJar cookieJar,
    required CacheOptions cacheOptions,
    required bool image,
    required String siteId,
    HttpDumpSink? dumpSink,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: definition.meta.baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(minutes: 5),
        sendTimeout: const Duration(seconds: 60),
      ),
    );
    if (definition.options.ignoreCertificate) {
      dio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.badCertificateCallback = (_, _, _) => true;
          return client;
        },
      );
    }
    dio.transformer = EncodeTransformer();
    dio.interceptors.add(SiteOptionRulesInterceptor(definition.options));
    dio.interceptors.add(CookieManager(cookieJar));
    dio.interceptors.add(
      NetworkProcessorInterceptor(
        dio: dio,
        options: definition.options,
        cacheOptions: cacheOptions,
        siteId: siteId,
        defaultTarget: image ? ProcessorTarget.image : ProcessorTarget.document,
      ),
    );
    if (dumpSink != null &&
        !image &&
        !definition.options.requestProcessor.enabled &&
        !definition.options.responseProcessor.enabled) {
      dio.interceptors.add(
        HttpDumpInterceptor(
          cookieJar: cookieJar,
          sink: dumpSink,
          channel: 'document',
        ),
      );
    }
    dio.interceptors.add(DioCacheInterceptor(options: cacheOptions));
    if (!image &&
        !definition.options.requestProcessor.enabled &&
        !definition.options.responseProcessor.enabled) {
      dio.interceptors.add(HttpFormatter(includeResponseBody: false));
    }
    return dio;
  }
}
