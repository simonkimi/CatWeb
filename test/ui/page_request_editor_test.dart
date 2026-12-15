import 'package:catweb/data/demo_sites/jmcomic_definition.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_endpoint_editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_form_fields.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('阅读器直连模式不需要请求或解析器，可切回父数据', (tester) async {
    final site = buildJmcomicDefinition('jm');
    final reader = site.endpoints.singleWhere((e) => e.id == 'jm-reader');
    await tester.pumpWidget(
      CupertinoApp(
        locale: const Locale('zh'),
        supportedLocales: I.supportedLocales,
        localizationsDelegates: I.localizationsDelegates,
        home: RulesEndpointEditorPage(
          endpoint: reader,
          mirrorGroups: site.options.mirrorGroups,
          parsers: site.parsers,
          endpoints: site.endpoints,
        ),
      ),
    );
    expect(find.text('2:3'), findsOneWidget);
    await tester.tap(find.text('2:3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('16:9'));
    await tester.pumpAndSettle();
    expect(find.text('16:9'), findsOneWidget);
    expect(find.text('直接使用条目图片'), findsOneWidget);
    expect(find.text('解析器'), findsNothing);
    expect(find.text('URL'), findsNothing);
    await tester.tap(find.text('直接使用条目图片'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('父页面数据').last);
    await tester.pumpAndSettle();
    expect(find.text('解析器'), findsOneWidget);
  });

  testWidgets(
    'additional request edits and cancellation keep independent drafts',
    (tester) async {
      final site = buildJmcomicDefinition('jm');
      var page = site.endpoints.singleWhere((e) => e.id == 'jm-album');
      await tester.binding.setSurfaceSize(const Size(640, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        CupertinoApp(
          locale: const Locale('zh'),
          supportedLocales: I.supportedLocales,
          localizationsDelegates: I.localizationsDelegates,
          home: Builder(
            builder: (context) => CupertinoPageScaffold(
              child: CupertinoButton(
                onPressed: () async {
                  page =
                      await Navigator.of(context).push<EndpointRule>(
                        CupertinoPageRoute(
                          builder: (_) => RulesEndpointEditorPage(
                            endpoint: page,
                            mirrorGroups: site.options.mirrorGroups,
                            parsers: site.parsers,
                            endpoints: site.endpoints,
                          ),
                        ),
                      ) ??
                      page;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      Future<void> tap(String text) async {
        await tester.tap(find.text(text).last);
        await tester.pumpAndSettle();
      }

      TextEditingController url() => tester
          .widgetList<RuleTextField>(find.byType(RuleTextField))
          .lastWhere((w) => w.label == 'URL')
          .controller;
      await tap('open');
      expect(url().text, '/album');
      await tap('3:4');
      await tap('自定义');
      final inputs = find.descendant(
        of: find.byType(CupertinoAlertDialog),
        matching: find.byType(CupertinoTextField),
      );
      await tester.enterText(inputs.first, '7');
      await tester.enterText(inputs.last, '0');
      await tap('确定');
      expect(find.text('请输入有效的正数'), findsOneWidget);
      await tester.enterText(inputs.last, '5');
      await tap('确定');
      expect(find.text('7:5'), findsOneWidget);
      await tap('comments');
      expect(url().text, '/forum');
      url().text = '/discard';
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap('comments');
      expect(url().text, '/forum');
      await tap('接口线路 (api)');
      await tap('图片线路 (cdn)');
      expect(url().text, '/forum');
      url().text = '/edited';
      await tap('完成');
      expect(url().text, '/album');
      await tap('完成');
      expect(page.defaultAspectRatio, 7 / 5);
      final source = page.source as FetchEndpointSource;
      expect(source.main.request.mirrorGroup, 'api');
      expect(source.additional['comments']!.request.mirrorGroup, 'cdn');
      expect(
        (page.source as FetchEndpointSource)
            .additional['comments']!
            .request
            .url,
        '/edited',
      );
      await tap('open');
      await tap('comments');
      expect(url().text, '/edited');
    },
  );
}
