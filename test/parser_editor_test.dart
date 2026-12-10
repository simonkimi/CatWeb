import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_parser_editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_form_fields.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  for (final format in DocumentFormat.values) {
    testWidgets(
      '${format.name} selector editor only offers supported query types',
      (tester) async {
        final config = ParserConfig(format: format);
        final controller = RulesEditorController.fromDefinition(
          SiteDefinition(
            schemaVersion: SiteDefinition.currentSchemaVersion,
            parsers: [
              ParserRule(
                id: 'parser',
                name: 'Test Parser',
                kind: EndpointKind.list,
                config: config.copyWith(
                  selectors: {
                    'item': config.emptySelector.copyWith(
                      selector: format == DocumentFormat.json ? r'$[*]' : '//*',
                    ),
                  },
                ),
              ),
            ],
          ),
        );
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: controller,
            child: const CupertinoApp(
              home: CupertinoPageScaffold(child: RulesParserList()),
            ),
          ),
        );
        await tester.tap(find.text('Test Parser'));
        await tester.pumpAndSettle();
        expect(find.text(format.name.toUpperCase()), findsOneWidget);
        await tester.tap(find.text('项目选择器'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('类型'));
        await tester.pumpAndSettle();
        for (final type in SelectorQueryType.values) {
          final action = find.widgetWithText(
            CupertinoActionSheetAction,
            type.name,
          );
          expect(
            action,
            config.allowedQueries.contains(type)
                ? findsOneWidget
                : findsNothing,
          );
        }
        await tester.tap(
          find.widgetWithText(CupertinoActionSheetAction, 'self'),
        );
        await tester.pumpAndSettle();
        final selectorInput = find.byWidgetPredicate(
          (widget) => widget is RuleTextField && widget.label == '选择器',
        );
        expect(selectorInput, findsNothing);
        await tester.tap(find.text('类型'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(
            CupertinoActionSheetAction,
            config.allowedQueries.first.name,
          ),
        );
        await tester.pumpAndSettle();
        expect(selectorInput, findsOneWidget);
        await tester.tap(find.text('类型'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(CupertinoActionSheetAction, 'self'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('完成').hitTestable().last);
        await tester.pumpAndSettle();
        // Reopen the selector to verify self was saved with no expression.
        await tester.tap(find.text('项目选择器'));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(RuleSelectField, 'self'), findsOneWidget);
        expect(selectorInput, findsNothing);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        controller.dispose();
      },
    );
  }
}
