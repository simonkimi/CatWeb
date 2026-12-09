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

  test('empty whitelist is low and a foreign host names both sides', () {
    expect(assessRuleRisk(_definition()).level, RuleRisk.low);
    expect(
      assessRuleRisk(
        _definition(domains: const ['https://api.e-hentai.org/api.php']),
      ).level,
      RuleRisk.low,
    );
    final mismatched = assessRuleRisk(
      _definition(domains: const ['api.e-hentai.org', 'evil.example.com']),
    );
    expect(mismatched.level, RuleRisk.medium);
    expect(mismatched.reasons.map((reason) => reason.message), [
      '白名单 evil.example.com 与主域名 e-hentai.org 不匹配',
    ]);
  });

  test('certificate is medium and disabling safe mode is high', () {
    final certificate = assessRuleRisk(_definition(ignoreCertificate: true));
    expect(certificate.level, RuleRisk.medium);
    expect(certificate.reasons.single.message, '已开启忽略证书错误');

    final disabled = assessRuleRisk(
      _definition(
        ignoreCertificate: true,
        disableSafeMode: true,
        domains: const ['cdn.example.net'],
      ),
    );
    expect(disabled.level, RuleRisk.high);
    expect(disabled.reasons.map((reason) => reason.message), [
      '已开启禁用安全模式，导入后默认关闭安全模式',
      '已开启忽略证书错误',
      '白名单 cdn.example.net 与主域名 e-hentai.org 不匹配',
    ]);
  });

  testWidgets('import preview shows each risk reason', (tester) async {
    await tester.pumpWidget(_preview(_definition()));
    await tester.pump();
    expect(find.text('低风险'), findsOneWidget);

    await tester.pumpWidget(
      _preview(
        _definition(
          ignoreCertificate: true,
          domains: const ['cdn.example.net'],
        ),
      ),
    );
    await tester.pump();
    expect(find.text('中风险'), findsOneWidget);
    expect(find.text('已开启忽略证书错误'), findsOneWidget);
    expect(
      find.text('白名单 cdn.example.net 与主域名 e-hentai.org 不匹配'),
      findsOneWidget,
    );

    await tester.pumpWidget(_preview(_definition(disableSafeMode: true)));
    await tester.pump();
    expect(find.text('高风险'), findsOneWidget);
    expect(find.text('已开启禁用安全模式，导入后默认关闭安全模式'), findsOneWidget);
  });
}

SiteDefinition _definition({
  List<String> domains = const [],
  bool ignoreCertificate = false,
  bool disableSafeMode = false,
}) {
  return SiteDefinition(
    meta: const SiteMeta(baseUrl: 'https://e-hentai.org/'),
    options: SiteOptions(
      activeDomains: domains,
      ignoreCertificate: ignoreCertificate,
      disableSafeMode: disableSafeMode,
    ),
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
