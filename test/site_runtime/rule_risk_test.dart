import 'dart:io';

import 'package:catweb/data/site_runtime/rule_risk.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_import_preview_page.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:public_suffix/public_suffix.dart';

void main() {
  setUpAll(() {
    DefaultSuffixRules.initFromString(
      File('assets/public_suffix_list.dat').readAsStringSync(),
    );
  });

  test('asset list is the public suffix list', () async {
    final bundled = await rootBundle.loadString(publicSuffixListAsset);
    expect(bundled, contains('BEGIN ICANN DOMAINS'));
    expect(bundled, contains('BEGIN PRIVATE DOMAINS'));
  });

  test('registrable domains follow the public suffix list', () {
    expect(sameRegistrableDomain('e-hentai.org', 'api.e-hentai.org'), isTrue);
    expect(
      sameRegistrableDomain('www.example.com.cn', 'api.example.com.cn'),
      isTrue,
    );
    expect(
      sameRegistrableDomain('blog.example.co.uk', 'cdn.example.co.uk'),
      isTrue,
    );
    expect(sameRegistrableDomain('user.github.io', 'a.user.github.io'), isTrue);
    expect(sameRegistrableDomain('co.uk', 'co.uk'), isTrue);
    expect(sameRegistrableDomain('127.0.0.1', '127.0.0.1'), isTrue);

    expect(sameRegistrableDomain('e-hentai.org', 'e-hentai.org.cn'), isFalse);
    expect(sameRegistrableDomain('www.example.com.cn', 'evil.com.cn'), isFalse);
    expect(sameRegistrableDomain('example.co.uk', 'evil.co.uk'), isFalse);
    expect(sameRegistrableDomain('user.github.io', 'other.github.io'), isFalse);
    expect(sameRegistrableDomain('co.uk', 'evil.co.uk'), isFalse);
    expect(sameRegistrableDomain('127.0.0.1', '127.0.0.2'), isFalse);
    expect(sameRegistrableDomain('e-hentai.org', '1.2.3.4'), isFalse);
  });

  test('empty whitelist is low and a foreign host is medium', () {
    expect(assessRuleRisk(_definition()), RuleRisk.low);
    expect(
      assessRuleRisk(
        _definition(domains: const ['https://api.e-hentai.org/api.php']),
      ),
      RuleRisk.low,
    );
    expect(
      assessRuleRisk(
        _definition(domains: const ['api.e-hentai.org', 'evil.com']),
      ),
      RuleRisk.medium,
    );
    expect(RuleRisk.high.label, '高风险');
  });

  testWidgets('import preview shows the risk', (tester) async {
    await tester.pumpWidget(_preview(_definition()));
    await tester.pump();
    expect(find.text('低风险'), findsOneWidget);

    await tester.pumpWidget(
      _preview(_definition(domains: const ['cdn.example.net'])),
    );
    await tester.pump();
    expect(find.text('中风险'), findsOneWidget);
    expect(find.text('白名单域名与站点地址不在同一注册域'), findsOneWidget);
  });
}

SiteDefinition _definition({List<String> domains = const []}) {
  return SiteDefinition(
    meta: const SiteMeta(baseUrl: 'https://e-hentai.org/'),
    options: SiteOptions(activeDomains: domains),
  );
}

Widget _preview(SiteDefinition definition) {
  return CupertinoApp(
    home: RuleImportPreviewPage(
      compiled: CompiledSite(
        definition: definition,
        endpoints: const {},
        parsers: const {},
      ),
    ),
  );
}
