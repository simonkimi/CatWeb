import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/javascript_editor/editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_parser_editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart' show Icons;

void main() {
  testWidgets(
    'Result script saves, reopens and clears without changing extras',
    (tester) async {
      final editor = RulesEditorController.fromDefinition(
        const SiteDefinition(
          parsers: [
            ParserRule(
              id: 'list',
              name: '列表规则',
              kind: EndpointKind.list,
              config: ParserConfig(
                format: DocumentFormat.html,
                extras: [ExtraSelectorRule(id: 'token')],
              ),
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
            child: const CupertinoPageScaffold(child: RulesParserList()),
          ),
        ),
      );
      Future<void> openExtras() async {
        await tester.tap(find.text('列表规则'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('附加字段'));
        await tester.pumpAndSettle();
        expect(find.text('token'), findsOneWidget);
      }

      await openExtras();
      expect(
        tester.getTopLeft(find.text('脚本')).dy,
        greaterThan(tester.getTopLeft(find.text('添加规则')).dy),
      );
      await tester.tap(find.text('脚本'));
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .descendant(
              of: find.byType(JavaScriptEditor),
              matching: find.byType(CupertinoButton),
            )
            .last,
      );
      await tester.pumpAndSettle();
      const source = r'$arg.items = []; return $arg;';
      await tester.enterText(find.byType(CupertinoTextField), source);
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(CupertinoIcons.back));
      await tester.pumpAndSettle();
      expect(find.text('已配置'), findsOneWidget);
      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();
      expect(editor.definition.parsers.single.config.postProcessScript, source);

      await openExtras();
      await tester.tap(find.text('脚本'));
      await tester.pumpAndSettle();
      final scriptEditor = tester.widget<JavaScriptEditor>(
        find.byType(JavaScriptEditor),
      );
      expect(scriptEditor.script.value, source);
      final label = I.of(tester.element(find.byType(JavaScriptEditor)));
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
      expect(find.text('未配置'), findsOneWidget);
      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();
      final config = editor.definition.parsers.single.config;
      expect(config.postProcessScript, isEmpty);
      expect(config.extras.single.id, 'token');
    },
  );
}
