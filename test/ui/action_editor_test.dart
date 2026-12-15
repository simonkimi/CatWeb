import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_advanced_editor.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_endpoint_editor.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets(
    'create an action from the advanced editor and save the JavaScript',
    (tester) async {
      final editor = RulesEditorController.fromDefinition(
        const SiteDefinition(),
      );
      addTearDown(editor.dispose);
      await tester.pumpWidget(
        CupertinoApp(
          locale: const Locale('zh'),
          supportedLocales: I.supportedLocales,
          localizationsDelegates: I.localizationsDelegates,
          home: ChangeNotifierProvider.value(
            value: editor,
            child: const RulesAdvancedEditor(),
          ),
        ),
      );
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.text('自定义动作'));
      await tap(find.text('新建动作'));
      await tester.enterText(find.byType(CupertinoTextField).first, 'save');
      await tester.enterText(find.byType(CupertinoTextField).at(1), '收藏');
      await tap(find.text('点击脚本'));
      await tap(find.byIcon(Icons.edit));
      const source = r'return {selected: !$event.selected};';
      await tester.enterText(find.byType(CupertinoTextField), source);
      await tap(find.byIcon(Icons.check));
      await tap(find.byIcon(CupertinoIcons.back));
      await tap(find.text('完成').last);
      expect(editor.definition.actions.single.script, source);
      expect(editor.definition.actions.single.id, 'save');
      expect(find.text('收藏'), findsOneWidget);
    },
  );

  testWidgets('bind, reorder, edit and unlink reusable actions', (
    tester,
  ) async {
    const save = ActionRule(id: 'save', title: '收藏', script: 'return {};');
    final editor = RulesEditorController.fromDefinition(
      const SiteDefinition(
        actions: [
          save,
          ActionRule(id: 'search', title: '搜索标签', script: 'return {};'),
        ],
        endpoints: [
          EndpointRule(
            id: 'detail',
            name: '测试详情',
            source: EndpointSource.script(source: 'return {};'),
            config: EndpointConfig.gallery(pagination: PaginationRule.none()),
          ),
        ],
      ),
    );
    addTearDown(editor.dispose);
    await tester.pumpWidget(
      CupertinoApp(
        locale: const Locale('zh'),
        supportedLocales: I.supportedLocales,
        localizationsDelegates: I.localizationsDelegates,
        home: ChangeNotifierProvider.value(
          value: editor,
          child: const CupertinoPageScaffold(child: RulesEndpointList()),
        ),
      ),
    );
    Future<void> tap(String label) async {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await tap('测试详情');
    await tap('动作');
    await tap('添加动作');
    await tap('收藏');
    await tap('添加动作');
    await tap('搜索标签');
    await tap('搜索标签');
    await tap('上移');
    expect(find.text('点击用户名（上传者）'), findsOneWidget);
    await tap('选择动作');
    await tap('搜索标签');
    await tap('选择动作');
    await tap('搜索标签');
    await tap('完成');
    expect(
      editor.definition.endpoints.single.actionBindings.map((a) => a.actionId),
      ['search', 'save', 'search', 'search'],
    );
    expect(editor.removeAction('save'), false);
    editor.upsertAction(save.copyWith(title: '喜欢'));
    await tester.pumpAndSettle();
    await tap('测试详情');
    await tap('动作');
    await tap('喜欢');
    await tap('解除绑定');
    await tap('完成');
    expect(editor.removeAction('save'), true);
  });
}
