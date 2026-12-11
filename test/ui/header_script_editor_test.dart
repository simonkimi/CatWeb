import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/javascript_editor/editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_advanced_editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart' show Icons;

void main() {
  testWidgets(
    'Header script edits and clearing survive reopening while fixed rules remain',
    (tester) async {
      final editor = RulesEditorController.fromDefinition(
        const SiteDefinition(
          options: SiteOptions(
            headers: [
              DomainValueRule(mode: DomainMatchMode.all, value: 'X-Fixed=yes'),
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
      await tester.tap(find.text('Headers'));
      await tester.pumpAndSettle();
      expect(find.text('固定规则'), findsOneWidget);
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
      const source = r"return {'X-Url': $url};";
      await tester.enterText(find.byType(CupertinoTextField), source);
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(CupertinoIcons.back));
      await tester.pumpAndSettle();
      expect(editor.definition.options.headerScript, source);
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
      expect(editor.definition.options.headerScript, isEmpty);
      expect(editor.definition.options.headers.single.value, 'X-Fixed=yes');
    },
  );
}
