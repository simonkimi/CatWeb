import 'dart:async';
import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/demo_sites/safebooru_definition.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/site_runtime/rule_import.dart';
import 'package:catweb/data/site_runtime/rule_risk.dart';
import 'package:catweb/data/site_runtime/rule_update.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_update_flow.dart';
import 'package:catweb/ui/pages/site_config/site_settings_section.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBundledPublicSuffixList);
  final local = buildSafebooruDefinition('site').copyWith(
    update: const SiteUpdate(updateURL: 'info', downloadURL: 'local'),
  );
  final newer = local.copyWith(meta: local.meta.copyWith(version: '2.0.0'));
  List<int> bytes(Object data) => utf8.encode(jsonEncode(data));
  final calls = <String>[];
  Future<List<int>> download(String url) async {
    calls.add(url);
    return url == 'info'
        ? bytes({
            'meta': newer.meta,
            'update': {'downloadURL': 'remote'},
          })
        : bytes(newer);
  }

  setUp(calls.clear);
  test('精简信息指定下载地址，当前版本和跳过版本不下载正文', () async {
    expect(
      (await checkRuleUpdate(local, download: download))?.definition.meta,
      newer.meta,
    );
    expect(await checkRuleUpdate(newer, download: download), isNull);
    expect(
      await checkRuleUpdate(
        local,
        download: download,
        skippedVersion: () => '2.0.0',
      ),
      isNull,
    );
    expect(calls, ['info', 'remote', 'info', 'info']);
  });
  test('本地下载地址回退或直连，拒绝身份和版本冲突及缺失地址', () async {
    Future<List<int>> fallback(String url) async {
      calls.add(url);
      return url == 'info'
          ? bytes({'meta': newer.meta, 'update': {}})
          : bytes(newer);
    }

    await checkRuleUpdate(local, download: fallback);
    await checkRuleUpdate(
      local.copyWith(update: const SiteUpdate(downloadURL: 'local')),
      download: fallback,
    );
    expect(calls, ['info', 'local', 'local']);
    final error = throwsA(isA<RuleImportException>());
    await expectLater(
      checkRuleUpdate(
        local.copyWith(update: const SiteUpdate(updateURL: 'info')),
        download: fallback,
      ),
      error,
    );
    for (final meta in [
      newer.meta.copyWith(namespace: 'other'),
      newer.meta.copyWith(id: 'other'),
      newer.meta.copyWith(version: '3.0.0'),
    ]) {
      await expectLater(
        checkRuleUpdate(
          local,
          download: (url) async => url == 'info'
              ? bytes({'meta': meta, 'update': {}})
              : bytes(newer),
        ),
        error,
      );
    }
  });

  late DbService db;
  late WebTableData site;
  late BuildContext root;
  Future<void> mount(WidgetTester tester, RuleUpdateFlow flow) async {
    db = DbService(database: AppDataBase.forTesting(NativeDatabase.memory()));

    await db.webDao.insert(
      WebTableCompanion.insert(blueprint: jsonEncode(local), env: '{}'),
    );
    site = (await db.webDao.getAll()).single;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider.value(value: db),
          Provider.value(value: flow),
        ],
        child: CupertinoApp(
          locale: const Locale('zh'),
          supportedLocales: I.supportedLocales,
          localizationsDelegates: I.localizationsDelegates,
          builder: BotToastInit(),
          navigatorObservers: [BotToastNavigatorObserver()],
          home: Builder(
            builder: (context) {
              root = context;
              return CupertinoPageScaffold(
                child: StreamBuilder<WebTableData?>(
                  stream: db.webDao.watch(site.id),
                  initialData: site,
                  builder: (_, snapshot) => SiteSettingsSection(
                    site: snapshot.data!,
                    definition: local,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<CupertinoSwitch>(find.byType(CupertinoSwitch)).value,
      isFalse,
    );
    await tester.tap(find.byType(CupertinoSwitch));
    await tester.pumpAndSettle();
    site = (await db.webDao.getAll()).single;
    expect(SiteSettings.parse(site.settings).autoUpdate, isTrue);
  }

  for (final action in ['下次再说', '跳过此版本', '且以后不再更新']) {
    testWidgets('自动检查取消升级，$action，手动检查仍可升级', (tester) async {
      final flow = RuleUpdateFlow(download: download);
      await mount(tester, flow);
      flow.activate(root, site, local);
      await tester.pumpAndSettle();
      final button = find.text('取消升级，$action');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      site = (await db.webDao.getAll()).single;
      final settings = SiteSettings.parse(site.settings);
      expect(settings.autoUpdate, action != '且以后不再更新');
      expect(settings.skippedUpdateVersion, action == '跳过此版本' ? '2.0.0' : null);
      flow.activate(root, null, null);
      flow.activate(root, site, local);
      await tester.pumpAndSettle();
      expect(calls, ['info', 'remote']);
      if (action != '下次再说') {
        RuleUpdateFlow(download: download).activate(root, site, local);
        await tester.pumpAndSettle();
        expect(calls.length, action == '跳过此版本' ? 3 : 2);
      }
      await tester.tap(find.text('检查更新'));
      await tester.pumpAndSettle();
      expect(find.textContaining('取消升级'), findsNothing);
      await tester.tap(find.text('升级'));
      await tester.pumpAndSettle();
      final saved = (await db.webDao.getAll()).single;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await db.dispose();
      expect(saved.settings, site.settings);
      expect(jsonDecode(saved.blueprint)['meta']['version'], '2.0.0');
    });
  }
  testWidgets('自动检查失败可手动重试，手动接管进行中的检查只打开一个预览', (tester) async {
    final gate = Completer<void>();
    var failed = false;
    final flow = RuleUpdateFlow(
      download: (url) async {
        if (!failed) {
          failed = true;
          throw const RuleImportException('下载超时');
        }
        await gate.future;
        return download(url);
      },
    );
    await mount(tester, flow);
    flow.activate(root, site, local);
    await tester.pumpAndSettle();
    expect(find.text('下载超时'), findsNothing);
    await tester.tap(find.text('检查更新'));
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('升级'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    final nextGate = Completer<void>();
    final next = RuleUpdateFlow(
      download: (url) async {
        await nextGate.future;
        return download(url);
      },
    );
    next.activate(root, site, local);
    unawaited(next.check(root, site, local));
    nextGate.complete();
    await tester.pumpAndSettle();
    expect(find.textContaining('取消升级'), findsNothing);
    expect(find.text('升级'), findsOneWidget);
    expect(calls, ['info', 'remote', 'info', 'remote']);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await db.dispose();
  });

  testWidgets('快速切换时丢弃旧结果，同一规则的各站点单独检查', (tester) async {
    final gate = Completer<void>();
    final flow = RuleUpdateFlow(
      download: (url) async {
        await gate.future;
        return download(url);
      },
    );
    await mount(tester, flow);
    await db.webDao.insert(
      WebTableCompanion.insert(blueprint: site.blueprint, env: '{}'),
    );
    final second = (await db.webDao.getAll()).last;
    await db.webDao.editSettings(second, (s) => s.withUpdates(enabled: true));
    flow.activate(root, site, local);
    flow.activate(root, (await db.webDao.get(second.id))!, local);
    gate.complete();
    await tester.pumpAndSettle();
    expect(calls.where((url) => url == 'info'), hasLength(2));
    await tester.tap(find.text('升级'));
    await tester.pumpAndSettle();
    expect(find.text('升级'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect((await db.webDao.get(site.id))!.blueprint, site.blueprint);
    expect((await db.webDao.get(second.id))!.blueprint, isNot(site.blueprint));
    await db.dispose();
  });
}
