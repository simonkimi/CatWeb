import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/javascript_editor/editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_advanced_editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:provider/provider.dart';

void main() {
  test('new rules retain the E-Hentai development template', () {
    final editor = RulesEditorController.fromDatabase(null);
    addTearDown(editor.dispose);
    expect(
      editor.definition.schemaVersion,
      SiteDefinition.currentSchemaVersion,
    );
    expect(editor.definition.meta.id, startsWith('ehentai-debug-'));
    expect(editor.definition.meta.name, 'E-Hentai');
    expect(editor.definition.meta.baseUrl, 'https://e-hentai.org/');
    expect(editor.definition.parsers, isNotEmpty);
    expect(editor.definition.endpoints, isNotEmpty);
  });

  for (final response in [false, true]) {
    testWidgets(
      '${response ? 'Response' : 'Request'} processor edits and clearing survive reopening',
      (tester) async {
        final editor = RulesEditorController.fromDefinition(
          const SiteDefinition(
            options: SiteOptions(
              headers: [
                DomainValueRule(
                  mode: DomainMatchMode.all,
                  value: 'X-Fixed=yes',
                ),
              ],
            ),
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
              child: const RulesAdvancedEditor(),
            ),
          ),
        );
        await tester.tap(find.text(response ? '响应处理器' : '请求处理器'));
        await tester.pumpAndSettle();

        expect(find.text('版本'), findsNothing);
        expect(find.text('样本预览'), findsNothing);
        expect(find.textContaining(r'$request'), findsNothing);
        expect(find.textContaining('模板解析 →'), findsNothing);
        await tester.tap(find.text('脚本'));
        await tester.pumpAndSettle();
        expect(find.byType(JavaScriptEditor), findsOneWidget);
        final state = tester.state<State<JavaScriptEditor>>(
          find.byType(JavaScriptEditor),
        );
        final label = I.of(state.context);
        final buttons = find.descendant(
          of: find.byType(JavaScriptEditor),
          matching: find.byType(CupertinoButton),
        );
        await tester.tap(buttons.last);
        await tester.pumpAndSettle();
        final source = response
            ? r"return {kind:'text',value:'ok'};"
            : r"return {headers:{'X-Url': $request.url}};";
        await tester.enterText(find.byType(CupertinoTextField), source);
        await tester.tap(find.byIcon(Icons.check));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(CupertinoIcons.back));
        await tester.pumpAndSettle();
        expect(
          (response
              ? editor.definition.options.responseProcessor.script
              : editor.definition.options.requestProcessor.script),
          source,
        );
        expect(editor.definition.options.headers.single.value, 'X-Fixed=yes');
        expect(find.text('已配置'), findsOneWidget);

        await tester.tap(find.text('脚本'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<JavaScriptEditor>(find.byType(JavaScriptEditor))
              .script
              .value,
          source,
        );
        await tester.tap(
          find.descendant(
            of: find.byType(JavaScriptEditor),
            matching: find.byIcon(CupertinoIcons.clear),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(label.positive));
        await tester.pumpAndSettle();
        Navigator.of(tester.element(find.byType(JavaScriptEditor))).pop();
        await tester.pumpAndSettle();
        expect(
          (response
              ? editor.definition.options.responseProcessor.script
              : editor.definition.options.requestProcessor.script),
          isEmpty,
        );
        expect(editor.definition.options.headers.single.value, 'X-Fixed=yes');
      },
    );
  }
}
