import 'dart:typed_data';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_variable_store.dart';
import 'package:catweb/network/interceptor/site_option_rules_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fixed request Headers merge case insensitively', () async {
    final adapter = _CaptureAdapter();
    final dio = Dio()..httpClientAdapter = adapter;
    addTearDown(() => dio.close(force: true));
    dio.interceptors.add(
      SiteOptionRulesInterceptor(
        const SiteOptions(
          headers: [
            DomainValueRule(mode: DomainMatchMode.all, value: 'X-Token=fixed'),
          ],
        ),
      ),
    );
    await dio.get<String>(
      'https://example.com/',
      options: Options(headers: {'x-token': 'request', 'X-Keep': 'yes'}),
    );
    expect(adapter.requests.single.headers['X-Token'], 'fixed');
    expect(adapter.requests.single.headers['X-Keep'], 'yes');
    expect(
      adapter.requests.single.headers.keys.where(
        (k) => k.toLowerCase() == 'x-token',
      ),
      hasLength(1),
    );
  });

  test('Request processor variable commits migrate lifetimes and retain concurrent unrelated keys', () async {
    final environment = InMemoryEnvironmentStore({'js:token': 'old'});
    final store = SiteVariableStore(environment);
    final context = ProcessorRequestContext(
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

  test('failed request processor persistence does not publish operation-local writes', () async {
    final context = ProcessorRequestContext(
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
  });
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
