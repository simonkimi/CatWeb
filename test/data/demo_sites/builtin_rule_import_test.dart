import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_import_flow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('builtin import templates are distinct and ready to import', () {
    final empty = buildBuiltinRule(BuiltinRuleTemplate.empty);
    expect(empty.meta.id, startsWith('site-'));
    expect(empty.meta.name, isEmpty);
    expect(empty.parsers, isEmpty);

    for (final template in [
      BuiltinRuleTemplate.ehentai,
      BuiltinRuleTemplate.jmcomic,
      BuiltinRuleTemplate.safebooru,
    ]) {
      final definition = buildBuiltinRule(template);
      final compiled = const SiteCompiler().compile(definition);
      expect(compiled.definition.meta.name, isNotEmpty);
      expect(compiled.endpoints, isNotEmpty);
    }

    expect(buildBuiltinRule(BuiltinRuleTemplate.ehentai).meta.id, 'ehentai');
    expect(buildBuiltinRule(BuiltinRuleTemplate.jmcomic).meta.id, 'jmcomic');
    expect(
      buildBuiltinRule(BuiltinRuleTemplate.safebooru).meta.id,
      'safebooru',
    );
  });
}
