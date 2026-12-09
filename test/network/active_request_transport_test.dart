import 'dart:io';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/network/runtime/dio_http_transport.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:test/test.dart';

void main() {
  late HttpServer server;
  late int port;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    port = server.port;
    server.listen((request) {
      if (request.uri.path == '/jump') {
        request.response.statusCode = HttpStatus.found;
        request.response.headers.set('location', 'http://127.0.0.1:$port/ok');
        request.response.close();
        return;
      }
      if (request.uri.path == '/out') {
        request.response.statusCode = HttpStatus.found;
        request.response.headers.set('location', 'http://evil.test/x');
        request.response.close();
        return;
      }
      request.response.statusCode = HttpStatus.ok;
      request.response.write('ok');
      request.response.close();
    });
  });

  tearDown(() => server.close(force: true));

  test('safe mode page requests stay on listed hosts', () async {
    final transport = _transport({'127.0.0.1'});

    final sameHost = await transport.send(
      _request(Uri.parse('http://127.0.0.1:$port/jump')),
      CancellationScope(),
    );
    expect(sameHost.bodyText, 'ok');

    expect(
      () => transport.send(
        _request(Uri.parse('http://127.0.0.1:$port/out')),
        CancellationScope(),
      ),
      throwsA(isA<SiteRuntimeException>()),
    );
    expect(
      () => transport.send(
        _request(Uri.parse('https://evil.test/page')),
        CancellationScope(),
      ),
      throwsA(isA<SiteRuntimeException>()),
    );
  });

  test('without an allow list a page request may use any host', () async {
    final transport = _transport(null);
    final response = await transport.send(
      _request(Uri.parse('http://127.0.0.1:$port/ok')),
      CancellationScope(),
    );
    expect(response.bodyText, 'ok');
  });
}

DioHttpTransport _transport(Set<String>? allowedHosts) {
  return DioHttpTransport(
    dio: Dio(),
    cacheOptions: CacheOptions(
      store: MemCacheStore(),
      policy: CachePolicy.noCache,
    ),
    retryPolicy: const TransportRetryPolicy(maxAttempts: 1),
    allowedHosts: allowedHosts,
  );
}

ResolvedRequest _request(Uri uri) {
  return ResolvedRequest(
    method: RequestMethod.get,
    uri: uri,
    headers: const {},
    body: const ResolvedRequestBody.none(),
    cachePolicy: EndpointCachePolicy.noCache,
    cacheDirective: CacheDirective.normal,
    canRetryAutomatically: false,
  );
}
