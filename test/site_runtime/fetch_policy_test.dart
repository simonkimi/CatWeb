import 'dart:convert';
import 'dart:typed_data';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/site_runtime/active_request_hosts.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:test/test.dart';

void main() {
  test('safe mode keeps the site host and listed hosts only', () {
    expect(
      activeRequestHosts(
        baseUri: Uri.parse('https://abc.e-hentai.org/g'),
        extraDomains: ['https://api.e-hentai.org/api.php', 'API.Example.COM'],
      ),
      {'abc.e-hentai.org', 'api.e-hentai.org', 'api.example.com'},
    );
    expect(normalizeActiveDomain('http://127.0.0.1:9/'), '127.0.0.1');
    expect(normalizeActiveDomain('a.example.com.cn'), 'a.example.com.cn');
    expect(normalizeActiveDomain('not a host'), isNull);
    expect(
      activeRequestAllowList(
        baseUri: Uri.parse('https://e-hentai.org/'),
        extraDomains: const ['api.e-hentai.org'],
      ),
      'e-hentai.org\napi.e-hentai.org',
    );
  });

  test('compiler rejects an active domain that is not a host', () {
    expect(
      () => const SiteCompiler().compile(
        SiteDefinition(
          schemaVersion: SiteDefinition.currentSchemaVersion,
          meta: const SiteMeta(
            id: 'site',
            name: 'Site',
            baseUrl: 'https://example.com',
          ),
          options: const SiteOptions(activeDomains: ['not a host']),
        ),
      ),
      throwsA(isA<SiteCompileException>()),
    );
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

  test(
    'safe mode passes the whitelist to fetch and blocks other page hosts',
    () async {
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
        activeDomains: const ['https://api.e-hentai.org/api.php'],
      );
      final executor = DefaultSiteExecutor(
        site: site,
        transport: transport,
        parser: parser,
        environment: InMemoryEnvironmentStore(),
        safeMode: true,
      );

      await executor.execute<String>(
        SiteOperation(endpointId: 'read'),
        CancellationScope(),
      );

      expect(
        parser.pageJob!.allowedDomain,
        'abc.e-hentai.org\napi.e-hentai.org',
      );

      final blocked = DefaultSiteExecutor(
        site: _site(
          EndpointRule(
            id: 'read',
            name: 'Read',
            source: EndpointSource.fetch(
              request: const RequestRule(
                method: RequestMethod.get,
                url: 'https://evil.test/page',
              ),
              parserId: 'page',
            ),
            config: const EndpointConfig.reader(),
          ),
        ),
        transport: transport,
        parser: parser,
        environment: InMemoryEnvironmentStore(),
        safeMode: true,
      );
      expect(
        () => blocked.execute<String>(
          SiteOperation(endpointId: 'read'),
          CancellationScope(),
        ),
        throwsA(isA<SiteRuntimeException>()),
      );
      expect(transport.sent, isFalse);
    },
  );

  test('disabling safe mode allows a page request to any host', () async {
    final transport = _HeaderTransport();
    final executor = DefaultSiteExecutor(
      site: _site(
        EndpointRule(
          id: 'read',
          name: 'Read',
          source: EndpointSource.fetch(
            request: const RequestRule(
              method: RequestMethod.get,
              url: 'https://evil.test/page',
            ),
            parserId: 'page',
          ),
          config: const EndpointConfig.reader(),
        ),
      ),
      transport: transport,
      parser: _CaptureParser(),
      environment: InMemoryEnvironmentStore(),
    );

    await executor.execute<String>(
      SiteOperation(endpointId: 'read'),
      CancellationScope(),
    );

    expect(transport.sent, isTrue);
    expect(transport.sentUri, Uri.parse('https://evil.test/page'));
  });
}

CompiledSite _site(
  EndpointRule endpoint, {
  List<String> activeDomains = const [],
}) {
  return const SiteCompiler().compile(
    SiteDefinition(
      schemaVersion: SiteDefinition.currentSchemaVersion,
      meta: const SiteMeta(
        id: 'site',
        name: 'Site',
        baseUrl: 'https://abc.e-hentai.org',
      ),
      options: SiteOptions(activeDomains: activeDomains),
      parsers: [ParserRule(id: 'page', kind: EndpointKind.reader)],
      endpoints: [endpoint],
    ),
  );
}

final class _HeaderTransport implements HttpTransport {
  Map<String, String> sentHeaders = const {};
  Uri? sentUri;
  var sent = false;

  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) async {
    sent = true;
    sentUri = request.uri;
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
