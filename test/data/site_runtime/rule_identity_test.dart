import 'dart:typed_data';

import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/site_runtime/rule_identity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rule id and namespace match saved sites and ignores blank or invalid rules', () {
    final sites = [
      _site(1, 'a', _blueprint('jmcomic', name: '禁漫天堂')),
      _site(
        2,
        'b',
        _blueprint(' jmcomic ', name: '禁漫天堂', baseUrl: 'https://b/'),
      ),
      _site(3, 'c', _blueprint('ehentai', name: 'E-Hentai')),
      _site(4, 'd', '{'),
      _site(5, 'e', _blueprint('  ', name: '空')),
      _site(6, 'f', '{"meta":{"id":"jmcomic","namespace":" Foo "}}'),
    ];

    expect(matchingRuleSites(sites, ' jmcomic ', 'Foo ').single.site.uuid, 'f');
    expect(matchingRuleSites(sites, 'jmcomic', 'foo'), isEmpty);
    expect(matchingRuleSites(sites, 'JMComic', ''), isEmpty);
    final matches = matchingRuleSites(sites, 'jmcomic', '');
    expect(matches.map((site) => site.site.uuid), ['a', 'b']);
    expect(matchingRuleSites(sites, '  ', ''), isEmpty);
    expect(matchingRuleSites(sites, 'missing', ''), isEmpty);

    expect(
      ruleInstallTitle(matches[0], matches),
      '禁漫天堂 · 0.0.0 · https://jmcomic/',
    );
    expect(ruleInstallTitle(matches[1], matches), '禁漫天堂 · 0.0.0 · https://b/');
    final other = matchingRuleSites(sites, 'ehentai', '');
    expect(ruleInstallTitle(other.single, other), 'E-Hentai · 0.0.0');

    final sameName = matchingRuleSites(
      [
        _site(6, 'u1', '{"meta":{"id":"x","name":"同名","baseUrl":""}}'),
        _site(7, 'u2', '{"meta":{"id":"x","name":"同名"}}'),
      ],
      'x',
      '',
    );
    expect(ruleInstallTitle(sameName[0], sameName), '同名 · 0.0.0 · u1');
    expect(ruleInstallTitle(sameName[1], sameName), '同名 · 0.0.0 · u2');
  });
}

WebTableData _site(int id, String uuid, String blueprint) {
  return WebTableData(
    id: id,
    uuid: uuid,
    blueprint: blueprint,
    env: '{}',
    favicon: Uint8List(0),
    lastOpen: 0,
    settings: '{}',
    loginCookies: '',
  );
}

String _blueprint(String id, {required String name, String baseUrl = ''}) {
  final url = baseUrl.isEmpty ? 'https://$id/' : baseUrl;
  return '{"meta":{"id":"$id","name":"$name","baseUrl":"$url"}}';
}
