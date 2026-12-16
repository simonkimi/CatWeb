import 'dart:convert';

import 'package:catweb/data/demo_sites/safebooru_definition.dart';
import 'package:catweb/data/site_runtime/rule_changes.dart';
import 'package:catweb/data/site_runtime/rule_import.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final original = buildSafebooruDefinition('test');
  SiteDefinition version(String text) =>
      original.copyWith(meta: original.meta.copyWith(version: text));

  test('导入和保存只接受空版本或三段数字', () {
    for (final raw in [
      '1',
      '1.2',
      '1.2.3.4',
      'v1.2.3',
      '01.0.0',
      '1.0.0-beta',
      '1.0.0+3',
      ' 1.2.3',
      '1.0.-1',
    ]) {
      expect(
        () => const SiteCompiler().compile(version(raw)),
        throwsA(isA<SiteCompileException>()),
      );
      expect(
        () => compileRuleDocument(utf8.encode(jsonEncode(version(raw)))),
        throwsA(isA<RuleImportException>()),
      );
    }
    for (final raw in ['', '0.0.0', '12.0.300']) {
      expect(
        compileRuleDocument(utf8.encode(jsonEncode(version(raw))))
            .definition
            .meta
            .version,
        raw,
      );
    }
  });

  test('版本按段比较，空版本等价于 0.0.0', () {
    for (final (a, b, action) in [
      ('', '0.0.0', '覆盖'),
      ('', '0.0.1', '升级'),
      ('1.0.0', '', '降级'),
      ('1.10.0', '1.9.99', '降级'),
      ('1.10.0', '2.0.0', '升级'),
      ('1.1.9', '1.1.10', '升级'),
      ('2.1.1', '2.1.1', '覆盖'),
    ]) {
      final changes = RuleChanges(version(a), version(b));
      expect(changes.action, action);
      expect(changes.groups, isEmpty);
    }
  });

  test('按 ID 汇总变化，隐藏脚本、图标、请求头和 Cookie', () {
    final copy = const SiteCompiler()
        .compileJson(jsonDecode(jsonEncode(original)))
        .definition;
    expect(RuleChanges(original, copy).groups, isEmpty);
    final next = copy.copyWith(
      meta: copy.meta.copyWith(name: '新名称'),
      actions: const [ActionRule(id: 'a', title: '收藏', script: 'secret')],
      imageTransformers: const [
        ImageTransformerRule(id: 'i', name: '转换', script: 'secret'),
      ],
      endpoints: [
        for (final e in copy.endpoints.reversed) e.copyWith(name: '新${e.name}'),
      ],
      parsers: [copy.parsers.last.copyWith(id: 'new', name: '新解析器')],
      options: const SiteOptions(
        headers: [DomainValueRule(value: 'secret')],
        cookies: [DomainValueRule(value: 'secret')],
        icon: 'secret',
        ignoreCertificate: true,
        disableSafeMode: true,
        requestProcessor: NetworkProcessorOptions(script: 'secret'),
        activeDomains: ['example.org'],
        mirrorGroups: [
          MirrorGroup(id: 'test', origins: ['https://example.com']),
        ],
      ),
    );
    final groups = RuleChanges(original, next).groups;
    expect(groups['页面'], contains('顺序已调整'));
    expect(groups['页面']!.first, startsWith('修改'));
    expect(groups['解析器'], contains('新增 · 新解析器'));
    expect(groups['解析器']!.first, startsWith('删除'));
    expect(groups['网络配置'], containsAll(['Cookie 已修改', '请求头已修改', '请求处理器已修改']));
    expect(groups['安全选项'], hasLength(2));
    expect(groups.toString(), isNot(contains('secret')));
    for (final label in [
      '新名称',
      '收藏',
      '转换',
      'example.org',
      'https://example.com',
    ]) {
      expect(groups.toString(), contains(label));
    }
  });
}
