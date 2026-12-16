import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_parser_editor.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  Future<void> mount(WidgetTester tester, RulesEditorController editor) async {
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
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String title) async {
    await tester.tap(find.text(title).first);
    await tester.pumpAndSettle();
  }

  const groups = {
    EndpointKind.list: {'封面': 'preview'},
    EndpointKind.gallery: {
      '封面': 'cover',
      '评论头像': 'comment.avatar',
      '缩略图设置': 'thumbnail',
      '章节封面': 'group',
    },
    EndpointKind.reader: {
      '图片': 'image',
      '大图': 'largerImage',
      '原图': 'rawImage',
      '评论头像': 'comment.avatar',
    },
  };

  for (final kind in groups.keys) {
    testWidgets('${kind.name} opens each image group with its own fields', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 3200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final editor = RulesEditorController.fromDefinition(
        SiteDefinition(
          parsers: [
            ParserRule(
              id: 'p',
              name: '测试规则',
              kind: kind,
              config: ParserConfig(
                selectors: {
                  for (final key in groups[kind]!.values)
                    '$key.url': SelectorRule(selector: 'img.$key'),
                },
              ),
            ),
          ],
        ),
      );
      await mount(tester, editor);
      await tap(tester, '测试规则');
      expect(find.text('图片处理参数'), findsNothing);
      expect(find.text('图片转换器'), findsNothing);
      for (final entry in groups[kind]!.entries) {
        expect(find.text('img.${entry.value}'), findsOneWidget);
        await tap(tester, entry.key);
        expect(find.text('img.${entry.value}'), findsOneWidget);
        for (final label in [
          '地址',
          '宽度',
          '高度',
          'X 偏移',
          'Y 偏移',
          '图片处理参数',
          '图片转换器',
        ]) {
          expect(find.text(label), findsOneWidget);
        }
        expect(
          find.text('缓存键'),
          kind == EndpointKind.list ? findsNothing : findsOneWidget,
        );
        await back(tester);
      }
    });
  }

  testWidgets('image address edits stay in the draft until parser completion', (
    tester,
  ) async {
    final editor = RulesEditorController.fromDefinition(
      const SiteDefinition(
        parsers: [ParserRule(id: 'p', name: '阅读规则', kind: EndpointKind.reader)],
      ),
    );
    await mount(tester, editor);
    final address = 'img.${'raw' * 30}';
    for (final save in [false, true]) {
      await tap(tester, '阅读规则');
      expect(find.text(address), findsNothing);
      await tap(tester, '原图');
      await tap(tester, '地址');
      await tester.enterText(find.byType(CupertinoTextField).at(1), address);
      await tap(tester, '完成');
      await back(tester);
      expect(
        tester.widget<Text>(find.text(address)).overflow,
        TextOverflow.ellipsis,
      );
      await tap(tester, '原图');
      expect(find.text(address), findsOneWidget);
      await back(tester);
      expect(editor.definition.parsers.single.config.selectors, isEmpty);
      if (save) {
        await tap(tester, '完成');
      } else {
        await back(tester);
      }
    }
    expect(editor.definition.parsers.single.config.selectors, {
      ParserSelectorKey.rawImageUrl: SelectorRule(selector: address),
    });
  });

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
      await mount(tester, editor);
      await tap(tester, '阅读规则');
      await tap(tester, '图片');
      await tester.ensureVisible(find.text('图片转换器').first);
      await tester.pumpAndSettle();
      await tap(tester, '图片转换器');
      await tap(tester, '网格');
      expect(editor.definition.parsers.single.config.imageTransforms, isEmpty);
      await back(tester);
      expect(find.text('已设置'), findsOneWidget);
      await tap(tester, '完成');
      expect(editor.definition.parsers.single.config.imageTransforms, {
        'image': 'grid',
      });
      editor.removeTransformer('grid');
      expect(editor.definition.imageTransformers, hasLength(1));
      await tap(tester, '阅读规则');
      await tap(tester, '图片');
      await tester.ensureVisible(find.text('网格'));
      await tester.pumpAndSettle();
      await tap(tester, '网格');
      await tap(tester, '编辑当前转换器（所有引用生效）');
      await tester.enterText(find.byType(CupertinoTextField), '网格修改');
      await tap(tester, '确定');
      await back(tester);
      expect(editor.definition.imageTransformers.single.name, '网格');
      await tap(tester, '网格修改');
      await tester.tap(find.text('无').last);
      await tester.pumpAndSettle();
      await back(tester);
      await tap(tester, '完成');
      expect(editor.definition.parsers.single.config.imageTransforms, isEmpty);
      expect(editor.definition.imageTransformers.single.name, '网格修改');
      editor.removeTransformer('grid');
      expect(editor.definition.imageTransformers, isEmpty);
    },
  );
}
