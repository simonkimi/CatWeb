import 'dart:convert';
import 'dart:typed_data';

import 'package:catweb/data/site_runtime/rule_import.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('resolves an http link and a catweb import link', () {
    final direct = resolveRuleImportLink(
      '  https://example.test/rules/site.json  ',
    );
    expect(direct.toString(), 'https://example.test/rules/site.json');

    final deep = Uri(
      scheme: 'catweb',
      host: 'import',
      queryParameters: {'url': 'https://example.test/rule.json?x=1&y=2'},
    );
    expect(
      resolveRuleImportLink(deep.toString()).toString(),
      'https://example.test/rule.json?x=1&y=2',
    );
  });

  test('rejects links that cannot be downloaded', () {
    expect(
      () => resolveRuleImportLink('file:///tmp/rule.json'),
      throwsA(isA<RuleImportException>()),
    );
    expect(
      () => resolveRuleImportLink('https://user:secret@example.test/rule.json'),
      throwsA(
        isA<RuleImportException>().having(
          (error) => error.message,
          'message',
          '链接不能包含账号密码',
        ),
      ),
    );
    expect(
      () => resolveRuleImportLink('catweb://import'),
      throwsA(
        isA<RuleImportException>().having(
          (error) => error.message,
          'message',
          '导入链接缺少 url',
        ),
      ),
    );
    expect(
      () => resolveRuleImportLink('catweb://import?url=javascript:alert(1)'),
      throwsA(
        isA<RuleImportException>().having(
          (error) => error.message,
          'message',
          '只支持 http 或 https 链接',
        ),
      ),
    );
  });

  test('stops reading once the body exceeds 1MB', () async {
    final exact = await readAtMost(Stream.value(Uint8List(maxRuleImportBytes)));
    expect(exact.length, maxRuleImportBytes);

    expect(
      readAtMost(
        Stream.fromIterable([Uint8List(maxRuleImportBytes), Uint8List(1)]),
      ),
      throwsA(
        isA<RuleImportException>().having(
          (error) => error.message,
          'message',
          ruleTooLargeMessage,
        ),
      ),
    );
  });

  test('compiles rule JSON and rejects oversized documents', () {
    final compiled = compileRuleDocument(utf8.encode(_ruleJson()));
    expect(compiled.definition.meta.name, 'Example Site');
    expect(compiled.definition.meta.baseUrl, 'https://example.test');
    expect(compiled.definition.parsers, hasLength(1));
    expect(compiled.definition.endpoints, isEmpty);

    expect(
      () => compileRuleDocument(Uint8List(maxRuleImportBytes + 1)),
      throwsA(
        isA<RuleImportException>().having(
          (error) => error.message,
          'message',
          ruleTooLargeMessage,
        ),
      ),
    );
    expect(
      () => compileRuleDocument(utf8.encode('[]')),
      throwsA(
        isA<RuleImportException>().having(
          (error) => error.message,
          'message',
          '规则 JSON 必须是对象',
        ),
      ),
    );
  });

  test('downloads at most 1MB and compiles the body', () async {
    final tooLarge = RuleDocumentClient(
      dio: Dio()
        ..httpClientAdapter = _BytesAdapter(
          utf8.encode('{}'),
          contentLength: maxRuleImportBytes + 1,
        ),
    );
    addTearDown(tooLarge.close);
    expect(
      tooLarge.download(Uri.parse('https://example.test/rule.json')),
      throwsA(
        isA<RuleImportException>().having(
          (error) => error.message,
          'message',
          ruleTooLargeMessage,
        ),
      ),
    );

    final json = utf8.encode(_ruleJson());
    final client = RuleDocumentClient(
      dio: Dio()
        ..httpClientAdapter = _BytesAdapter(json, contentLength: json.length),
    );
    addTearDown(client.close);
    final compiled = compileRuleDocument(
      await client.downloadLink(
        'catweb://import?url=${Uri.encodeComponent('https://example.test/rule.json')}',
      ),
    );
    expect(compiled.definition.meta.author, 'Ada');

    final missing = RuleDocumentClient(
      dio: Dio()
        ..httpClientAdapter = _BytesAdapter(
          utf8.encode('missing'),
          statusCode: 404,
        ),
    );
    addTearDown(missing.close);
    expect(
      missing.download(Uri.parse('https://example.test/missing.json')),
      throwsA(
        isA<RuleImportException>().having(
          (error) => error.message,
          'message',
          '下载失败（404）',
        ),
      ),
    );
  });
}

String _ruleJson() {
  return jsonEncode(
    const SiteDefinition(
      schemaVersion: SiteDefinition.currentSchemaVersion,
      meta: SiteMeta(
        id: 'example',
        name: 'Example Site',
        namespace: 'ex',
        baseUrl: 'https://example.test',
        version: '1.2.0',
        description: '说明',
        author: 'Ada',
      ),
      parsers: [ParserRule(id: 'page', kind: EndpointKind.list)],
    ).toJson(),
  );
}

final class _BytesAdapter implements HttpClientAdapter {
  _BytesAdapter(this.body, {this.contentLength, this.statusCode = 200});

  final List<int> body;
  final int? contentLength;
  final int statusCode;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final headers = <String, List<String>>{
      Headers.contentTypeHeader: ['application/json'],
    };
    if (contentLength != null) {
      headers[Headers.contentLengthHeader] = ['$contentLength'];
    }
    return ResponseBody.fromBytes(body, statusCode, headers: headers);
  }

  @override
  void close({bool force = false}) {}
}
