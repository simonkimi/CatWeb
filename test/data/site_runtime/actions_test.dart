import 'dart:convert';

import 'package:catweb/data/site_runtime/rule_import.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const rule = ActionRule(
    id: 'save',
    title: '收藏',
    icon: 'heart',
    selectedTitle: '已收藏',
    selectedIcon: 'heart_fill',
    script: 'return {};',
  );
  const binding = ActionBinding(
    actionId: 'save',
    trigger: ActionTrigger.galleryButton,
    selectedVariable: 'extra:favorite',
  );
  const gallery = EndpointRule(
    id: 'detail',
    name: '详情',
    source: EndpointSource.script(source: 'return {};'),
    config: EndpointConfig.gallery(pagination: PaginationRule.none()),
    actionBindings: [binding],
  );
  const definition = SiteDefinition(
    schemaVersion: 8,
    meta: SiteMeta(id: 'test', name: 'Test', baseUrl: 'https://example.org/'),
    actions: [rule],
    endpoints: [gallery],
  );
  test('schema 8 with and without action fields', () {
    final encoded = jsonEncode(definition);
    final compiled = compileRuleDocument(utf8.encode(encoded));
    expect(compiled.actions[rule.id], rule);
    expect(compiled.endpoint('detail'), gallery);
    final old = jsonDecode(encoded) as Map<String, dynamic>;
    old.remove('actions');
    old['endpoints'].single.remove('actionBindings');
    final legacy = const SiteCompiler().compileJson(old);
    expect(legacy.actions, isEmpty);
    expect(legacy.endpoint('detail').actionBindings, isEmpty);
  });
  test('reject invalid actions, bindings and duplicate tag handlers', () {
    SiteDefinition withBindings(List<ActionBinding> list) => definition
        .copyWith(endpoints: [gallery.copyWith(actionBindings: list)]);
    final tag = binding.copyWith(trigger: ActionTrigger.tagTap);
    for (final invalid in [
      definition.copyWith(actions: [rule, rule]),
      definition.copyWith(actions: [rule.copyWith(script: ' ')]),
      definition.copyWith(actions: [rule.copyWith(title: '')]),
      definition.copyWith(actions: []),
      withBindings([binding, binding]),
      withBindings([binding.copyWith(trigger: ActionTrigger.readerToolbar)]),
      withBindings([binding.copyWith(selectedVariable: 'bad:name')]),
      withBindings([tag, tag.copyWith(actionId: 'another')]).copyWith(
        actions: [
          rule,
          rule.copyWith(id: 'another'),
        ],
      ),
    ]) {
      expect(
        () => const SiteCompiler().compile(invalid),
        throwsA(isA<SiteCompileException>()),
      );
    }
  });
  test(
    'selection reads default, parent, extra, local and shared js values',
    () {
      final context = RequestContext(
        {'saved': true},
        const DocumentFragment(
          format: DocumentFormat.json,
          content: '{"flag":"yes"}',
        ),
        {'extra:favorite': '1', 'js:local': 1},
      );
      for (final key in [
        'saved',
        'default:saved',
        'extra:favorite',
        'js:local',
        'js:shared',
      ]) {
        expect(
          actionSelected(binding.copyWith(selectedVariable: key), context, {
            'js:shared': 'true',
          }),
          true,
        );
      }
      expect(
        actionSelected(
          binding.copyWith(
            selectedVariable: 'parent:flag',
            selectedValue: 'yes',
          ),
          context,
          {},
        ),
        true,
      );
      expect(
        actionSelected(
          binding.copyWith(selectedVariable: 'parent:flag'),
          context,
          {},
        ),
        false,
      );
    },
  );
}
