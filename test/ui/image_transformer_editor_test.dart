import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_parser_editor.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets(
    'reader image bindings are independent and block referenced deletion',
    (tester) async {
      final editor = RulesEditorController.fromDefinition(
        const SiteDefinition(
          imageTransformers: [
            ImageTransformerRule(
              id: 'grid',
              name: '网格',
              script: 'return null;',
            ),
          ],
          parsers: [
            ParserRule(id: 'reader', name: '阅读规则', kind: EndpointKind.reader),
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
      Future<void> tap(String title) async {
        await tester.tap(find.text(title).first);
        await tester.pumpAndSettle();
      }

      await tap('阅读规则');
      await tester.ensureVisible(find.text('图片转换器').first);
      await tester.pumpAndSettle();
      await tap('图片转换器');
      await tap('网格');
      expect(editor.definition.parsers.single.config.imageTransforms, isEmpty);
      await tap('完成');
      expect(editor.definition.parsers.single.config.imageTransforms, {
        'image': 'grid',
      });
      editor.removeTransformer('grid');
      expect(editor.definition.imageTransformers, hasLength(1));
      await tap('阅读规则');
      await tester.ensureVisible(find.text('网格'));
      await tester.pumpAndSettle();
      await tap('网格');
      await tester.tap(find.text('无').last);
      await tester.pumpAndSettle();
      await tap('完成');
      expect(editor.definition.parsers.single.config.imageTransforms, isEmpty);
      editor.removeTransformer('grid');
      expect(editor.definition.imageTransformers, isEmpty);
    },
  );
}
