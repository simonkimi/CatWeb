import 'package:catweb/data/database/cookie_jar_storage.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/src/rust/models/runtime.dart' as native;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('executor passes all cookie records and expiration through the Rust adapter', () async {
    const endpoint = EndpointRule(
      id: 'list',
      name: 'List',
      source: EndpointSource.script(source: 'return {items: []};'),
      config: EndpointConfig.list(pagination: PaginationRule.none()),
    );
    const cookies = <StoredFetchCookie>[
      (
        name: 'session',
        value: 'old',
        domain: 'other.test',
        path: '/private',
        secure: true,
        hostOnly: false,
        expired: true,
      ),
      (
        name: 'session',
        value: 'active',
        domain: 'example.com',
        path: '/',
        secure: false,
        hostOnly: true,
        expired: false,
      ),
    ];
    native.ParserFetchContext? received;
    final engine = RustParserEngine(
      pageScript: ({required source, runtime, dictionary, fetch}) async {
        received = fetch;
        return const native.PageScriptOutput(
          json: '{"items":[]}',
          environment: native.ParserEnvironmentPatch(
            scope: {},
            global: {},
            local: {},
          ),
        );
      },
    );
    var reads = 0;
    final executor = DefaultSiteExecutor(
      site: const SiteCompiler().compile(
        SiteDefinition(
          schemaVersion: SiteDefinition.currentSchemaVersion,
          meta: const SiteMeta(
            id: 'test',
            name: 'Test',
            baseUrl: 'https://example.com/',
          ),
          endpoints: const [endpoint],
        ),
      ),
      transport: _NoTransport(),
      parser: engine,
      environment: InMemoryEnvironmentStore(),
      safeMode: true,
      readCookies: () async {
        reads++;
        return cookies;
      },
    );
    final result = await executor.execute<ListParserResult>(
      SiteOperation(endpointId: 'list'),
      CancellationScope(),
    );
    expect(result.data.items, isEmpty);
    expect(reads, 1);
    expect(received!.pageUrl, 'https://example.com/');
    expect(received!.allowedDomain, contains('example.com'));
    expect(received!.cookies, hasLength(2));
    expect(received!.cookies.first.expired, isTrue);
    expect(received!.cookies.first.domain, 'other.test');
    expect(received!.cookies.first.path, '/private');
    expect(received!.cookies.first.secure, isTrue);
    expect(received!.cookies.first.hostOnly, isFalse);
    expect(received!.cookies.last.expired, isFalse);
  });
}

final class _NoTransport implements HttpTransport {
  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) => throw StateError('Page script must not use outer transport');
}
