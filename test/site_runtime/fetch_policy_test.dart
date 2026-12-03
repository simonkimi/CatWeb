import 'dart:convert';
import 'dart:typed_data';

import 'package:catweb/data/database/cookie_jar_storage.dart';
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

  test('executor passes cookies and page URL without request headers', () async {
    final transport = _HeaderTransport();
    final parser = _CaptureParser();
    final site = const SiteCompiler().compile(
      SiteDefinition(
        schemaVersion: SiteDefinition.currentSchemaVersion,
        id: 'site',
        name: 'Site',
        baseUrl: 'https://abc.e-hentai.org',
        parsers: const [ParserRule(id: 'page', kind: EndpointKind.reader)],
        endpoints: const [
          EndpointRule(
            id: 'read',
            name: 'Read',
            request: RequestRule(
              method: RequestMethod.get,
              url: '/g/1',
              headers: {'X-Site': 'secret'},
            ),
            parserId: 'page',
            config: EndpointConfig.reader(),
          ),
        ],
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

    expect(transport.sentHeaders['X-Site'], 'secret');
    final job = parser.job!;
    expect(job.documentUri, Uri.parse('https://abc.e-hentai.org/g/1'));
    expect(job.allowedDomain, 'abc.e-hentai.org');
    expect(job.cookies, [cookie]);
    expect(job.cookies.single.secure, isTrue);
  });
}

final class _HeaderTransport implements HttpTransport {
  Map<String, String> sentHeaders = const {};

  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) async {
    sentHeaders = request.headers;
    return RawResponse(
      statusCode: 200,
      body: Uint8List.fromList(utf8.encode('<p></p>')),
    );
  }
}

final class _CaptureParser implements ParserEngine {
  ParseJob<String>? job;

  @override
  Future<ParsedPayload<T>> parse<T>(
    ParseJob<T> job,
    CancellationScope cancellation,
  ) async {
    this.job = ParseJob<String>(
      endpoint: job.endpoint,
      parser: job.parser,
      response: job.response,
      documentUri: job.documentUri,
      cookies: job.cookies,
      allowedDomain: job.allowedDomain,
    );
    return ParsedPayload<T>(data: 'ok' as T);
  }
}
