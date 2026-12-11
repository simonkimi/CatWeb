import 'dart:typed_data';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_variable_store.dart';
import 'package:catweb/network/interceptor/site_option_rules_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'old options and Header scripts round trip without a schema migration',
    () {
      final old = SiteOptions.fromJson({
        'headers': [
          {'pattern': '*', 'value': 'X-Fixed=yes'},
        ],
      });
      expect(old.headerScript, isEmpty);
      final next = old.copyWith(headerScript: r"return {'X-Url': $url};");
      expect(SiteOptions.fromJson(next.toJson()), next);
      expect(next.headers, old.headers);
    },
  );

  test(
    'dynamic Headers merge with fixed and request Headers case insensitively',
    () async {
      final adapter = _CaptureAdapter();
      final dio = Dio()..httpClientAdapter = adapter;
      addTearDown(() => dio.close(force: true));
      final interceptor = SiteOptionRulesInterceptor(
        const SiteOptions(
          headerScript: 'script',
          headers: [
            DomainValueRule(
              mode: DomainMatchMode.exact,
              pattern: 'example.com',
              value: 'x-token=fixed',
            ),
            DomainValueRule(mode: DomainMatchMode.all, value: 'X-Fixed=kept'),
            DomainValueRule(
              mode: DomainMatchMode.exact,
              pattern: 'other.test',
              value: 'X-Other=no',
            ),
          ],
        ),
      );
      interceptor.runScript = (request) async {
        expect(request.uri.toString(), 'https://example.com/path?q=a+b');
        return {'X-TOKEN': 'dynamic', 'X-New': 'added'};
      };
      dio.interceptors.add(interceptor);
      await dio.get<String>(
        'https://example.com/path',
        queryParameters: {'q': 'a b'},
        options: Options(headers: {'X-Token': 'request', 'X-Keep': 'request'}),
      );
      final headers = adapter.requests.single.headers.map(
        (key, value) => MapEntry(key.toLowerCase(), value),
      );
      expect(headers['x-token'], 'dynamic');
      expect(headers['x-fixed'], 'kept');
      expect(headers['x-keep'], 'request');
      expect(headers['x-new'], 'added');
      expect(headers.containsKey('x-other'), isFalse);
      expect(
        adapter.requests.single.headers.keys.where(
          (key) => key.toLowerCase() == 'x-token',
        ),
        hasLength(1),
      );
    },
  );

  test('empty dynamic result preserves fixed rules and script failure prevents transport', () async {
    final adapter = _CaptureAdapter();
    final dio = Dio()..httpClientAdapter = adapter;
    addTearDown(() => dio.close(force: true));
    final interceptor = SiteOptionRulesInterceptor(
      const SiteOptions(
        headerScript: 'script',
        headers: [
          DomainValueRule(mode: DomainMatchMode.all, value: 'X-Fixed=yes'),
        ],
      ),
    );
    interceptor.runScript = (_) async => {};
    dio.interceptors.add(interceptor);
    await dio.get<String>('https://example.com/');
    expect(adapter.requests.single.headers['X-Fixed'], 'yes');
    interceptor.runScript = (_) async => throw StateError('invalid signature');
    await expectLater(
      dio.get<String>('https://example.com/'),
      throwsA(
        isA<DioException>().having(
          (e) => e.message,
          'message',
          contains('invalid signature'),
        ),
      ),
    );
    expect(adapter.requests, hasLength(1));
  });

  test('cancellation while computing Headers prevents transport', () async {
    final adapter = _CaptureAdapter();
    final dio = Dio()..httpClientAdapter = adapter;
    addTearDown(() => dio.close(force: true));
    final token = CancelToken();
    final interceptor = SiteOptionRulesInterceptor(
      const SiteOptions(headerScript: 'script'),
    );
    interceptor.runScript = (_) async {
      token.cancel('closed');
      return {'X-Test': 'value'};
    };
    dio.interceptors.add(interceptor);
    await expectLater(
      dio.get<String>('https://example.com/', cancelToken: token),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.cancel,
        ),
      ),
    );
    expect(adapter.requests, isEmpty);
  });

  test('Header variable commits migrate lifetimes and retain concurrent unrelated keys', () async {
    final environment = InMemoryEnvironmentStore({'js:token': 'old'});
    final store = SiteVariableStore(environment);
    final context = HeaderRequestContext(
      runtime: ParserRuntimeContext(
        global: environment.current,
        overrides: {'idCode': '42'},
      ),
      onCommit: (patch) => store.commit(patch, CancellationScope()),
    );
    await Future.wait([
      context.commit(
        EnvironmentPatch(
          scope: {'js:token': 'fresh'},
          local: {'js:local': 'here'},
        ),
      ),
      store.commit(
        EnvironmentPatch(global: {'js:other': 'concurrent'}),
        CancellationScope(),
      ),
    ]);
    expect(environment.current, {'js:other': 'concurrent'});
    expect(store.current['js:token'], 'fresh');
    expect(context.runtime.global.containsKey('js:token'), isFalse);
    expect(context.runtime.scope['js:token'], 'fresh');
    expect(context.runtime.local['js:local'], 'here');
    expect(context.runtime.overrides['idcode'], '42');
    expect(context.committed.keys, {'js:token', 'js:local'});
  });

  test(
    'failed Header persistence does not publish operation-local writes',
    () async {
      final context = HeaderRequestContext(
        runtime: ParserRuntimeContext(global: {'js:token': 'old'}),
        onCommit: (_) async =>
            throw const PersistenceException('disk full', 'test failure'),
      );
      await expectLater(
        context.commit(EnvironmentPatch(global: {'js:token': 'fresh'})),
        throwsA(isA<PersistenceException>()),
      );
      expect(context.runtime.global['js:token'], 'old');
      expect(context.committed.isEmpty, isTrue);
    },
  );
}

final class _CaptureAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      'ok',
      200,
      headers: {
        Headers.contentTypeHeader: ['text/plain'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
