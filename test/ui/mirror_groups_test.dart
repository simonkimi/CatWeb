import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_mirror_groups.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('镜像组编辑器补齐协议并保存调整后的地址顺序', (tester) async {
    final editor = RulesEditorController.fromDefinition(const SiteDefinition());
    addTearDown(editor.dispose);
    await tester.pumpWidget(
      CupertinoApp(
        locale: const Locale('zh'),
        supportedLocales: I.supportedLocales,
        localizationsDelegates: I.localizationsDelegates,
        home: ChangeNotifierProvider.value(
          value: editor,
          child: CupertinoPageScaffold(
            child: ListView(children: const [RulesMirrorGroups()]),
          ),
        ),
      ),
    );
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('添加镜像组'));
    await tester.enterText(find.byType(EditableText).first, 'api');
    for (final host in ['a.example', 'b.example/']) {
      await tap(find.text('添加地址'));
      await tester.enterText(find.byType(EditableText).last, host);
      await tap(find.text('确定'));
    }
    await tap(find.byIcon(CupertinoIcons.arrow_up));
    await tap(find.text('完成'));
    final group = editor.definition.options.mirrorGroups.single;
    expect(group.id, 'api');
    expect(group.origins, ['https://b.example', 'https://a.example']);
  });
}
