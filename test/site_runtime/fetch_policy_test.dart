import 'dart:convert';
import 'dart:typed_data';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:test/test.dart';

void main() {
  test('safe mode keeps the site host for registrable-domain checks', () {
    expect(
      fetchAllowedDomain(Uri.parse('https://e-hentai.org/g')),
      'e-hentai.org',
    );
    expect(
      fetchAllowedDomain(Uri.parse('https://abc.e-hentai.org/g')),
      'abc.e-hentai.org',
    );
    expect(
      fetchAllowedDomain(Uri.parse('https://API.Example.COM:8443/x')),
      'api.example.com',
    );
    expect(
      fetchAllowedDomain(Uri.parse('https://a.example.com.cn/x')),
      'a.example.com.cn',
    );
    expect(fetchAllowedDomain(Uri.parse('http://127.0.0.1:9/')), '127.0.0.1');
  });

  test(
    'fetch sends request headers and does not read the cookie jar',
    () async {
      final transport = _HeaderTransport();
      final parser = _CaptureParser();
      final site = _site(
        EndpointRule(
          id: 'read',
          name: 'Read',
          source: EndpointSource.fetch(
            request: RequestRule(
              method: RequestMethod.get,
              url: '/g/1',
              headers: {'X-Site': 'secret'},
            ),
            parserId: 'page',
          ),
          config: const EndpointConfig.reader(),
        ),
      );
      final executor = DefaultSiteExecutor(
        site: site,
        transport: transport,
        parser: parser,
        environment: InMemoryEnvironmentStore(),
        safeMode: true,
        readCookies: () async =>
            throw StateError('fetch does not read cookies'),
      );

      await executor.execute<String>(
        SiteOperation(endpointId: 'read'),
        CancellationScope(),
      );

    expect(transport.sentHeaders['X-Site'], 'secret');
    expect(parser.parsed, isTrue);
    expect(parser.pageJob, isNull);
    },
  );

  test('script receives cookies and the site URL without a request', () async {
    final transport = _HeaderTransport();
    final parser = _CaptureParser();
    final site = _site(
      const EndpointRule(
        id: 'read',
        name: 'Read',
        source: EndpointSource.script(
          source: 'return { image: { url: "a" } };',
        ),
        config: EndpointConfig.reader(),
      ),
    );
    const cookie = (
      domain: 'e-hentai.org',
      path: '/',
      name: 'session',
      value: 'token',
      hostOnly: false,
      secure: true,
    );
    final executor = DefaultSiteExecutor(
      site: site,
      transport: transport,
      parser: parser,
      environment: InMemoryEnvironmentStore(),
      safeMode: true,
      readCookies: () async => const [cookie],
    );

    await executor.execute<String>(
      SiteOperation(endpointId: 'read'),
      CancellationScope(),
    );

    expect(transport.sent, isFalse);
    final job = parser.pageJob!;
    expect(job.pageUrl, 'https://abc.e-hentai.org');
    expect(job.allowedDomain, 'abc.e-hentai.org');
    expect(job.cookies, [cookie]);
    expect(job.source, contains('image'));
  });
}

CompiledSite _site(EndpointRule endpoint) {
  return const SiteCompiler().compile(
    SiteDefinition(
      schemaVersion: SiteDefinition.currentSchemaVersion,
      meta: const SiteMeta(
        id: 'site',
        name: 'Site',
        baseUrl: 'https://abc.e-hentai.org',
      ),
      parsers: [ParserRule(id: 'page', kind: EndpointKind.reader)],
      endpoints: [endpoint],
    ),
  );
}

final class _HeaderTransport implements HttpTransport {
  Map<String, String> sentHeaders = const {};
  var sent = false;

  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) async {
    sent = true;
    sentHeaders = request.headers;
    return RawResponse(
      statusCode: 200,
      body: Uint8List.fromList(utf8.encode('<p></p>')),
    );
  }
}

final class _CaptureParser implements ParserEngine {
  var parsed = false;
  PageScriptJob<Never>? pageJob;

  @override
  Future<ParsedPayload<T>> parse<T>(
    ParseJob<T> job,
    CancellationScope cancellation,
  ) async {
    parsed = true;
    return ParsedPayload<T>(data: 'ok' as T);
  }

  @override
  Future<ParsedPayload<T>> runPage<T>(
    PageScriptJob<T> job,
    CancellationScope cancellation,
  ) async {
    pageJob = PageScriptJob<Never>(
      endpoint: job.endpoint,
      source: job.source,
      pageUrl: job.pageUrl,
      allowedDomain: job.allowedDomain,
      cookies: job.cookies,
    );
    return ParsedPayload<T>(data: 'ok' as T);
  }
}
