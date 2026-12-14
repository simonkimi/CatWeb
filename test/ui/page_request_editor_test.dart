import 'package:catweb/data/demo_sites/jmcomic_definition.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_endpoint_editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_form_fields.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
      await tap('comments');
      expect(url().text, '/forum');
      url().text = '/discard';
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap('comments');
      expect(url().text, '/forum');
      url().text = '/edited';
      await tap('完成');
      expect(url().text, '/album');
      await tap('完成');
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
