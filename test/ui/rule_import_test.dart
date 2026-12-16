import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/demo_sites/safebooru_definition.dart';
import 'package:catweb/data/site_runtime/rule_risk.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_import_flow.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_install.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_add_page.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBundledPublicSuffixList);
  late DbService db;
  final rule = buildSafebooruDefinition('site');
  setUp(() {
    db = DbService(database: AppDataBase.forTesting(NativeDatabase.memory()));
    addTearDown(db.dispose);
  });
  Future<void> insert(String name, String version, {String namespace = ''}) =>
      db.webDao.insert(
        WebTableCompanion.insert(
          blueprint: jsonEncode(
            rule.copyWith(
              meta: rule.meta.copyWith(
                name: name,
                version: version,
                namespace: namespace,
              ),
            ),
          ),
          env: '{"test":1}',
        ),
      );

  test('规则写入保留最新站点数据，拒绝过期或已删除的目标', () async {
    await insert('A', '1.0.0');
    final site = (await db.webDao.getAll()).single;
    final changed = site.copyWith(
      settings: '{"protectCookie":true}',
      loginCookies: 'auth',
      env: '{"test":2}',
      lastOpen: 123,
    );
    await db.webDao.replace(changed);
    Future<void> save(WebTableData target) => applyRuleInstall(
      db: db,
      choice: RuleInstallOverwrite(target),
      serialized: jsonEncode(rule),
    );
    await save(site);
    final saved = (await db.webDao.getAll()).single;
    expect(saved, changed.copyWith(blueprint: jsonEncode(rule)));
    await expectLater(save(site), throwsA(isA<RuleInstallConflict>()));
    await db.webDao.remove(saved);
    await expectLater(save(saved), throwsA(isA<RuleInstallConflict>()));
    expect(await db.webDao.getAll(), isEmpty);
  });

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      Provider.value(
        value: db,
        child: CupertinoApp(
          locale: const Locale('zh'),
          supportedLocales: I.supportedLocales,
          localizationsDelegates: I.localizationsDelegates,
          builder: BotToastInit(),
          navigatorObservers: [BotToastNavigatorObserver()],
          home: Builder(
            builder: (context) => CupertinoPageScaffold(
              child: Center(
                child: CupertinoButton(
                  onPressed: () => previewRuleImport(
                    context,
                    const SiteCompiler().compile(rule),
                  ),
                  child: const Text('开始'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, '开始');
  }

  testWidgets('不同命名空间直接进入风险预览，导入创建新记录', (tester) async {
    await insert('A', '1.0.0', namespace: 'other');
    await open(tester);
    expect(find.text('风险'), findsOneWidget);
    await tap(tester, '导入');
    expect(await db.webDao.getAll(), hasLength(2));
  });
  testWidgets('单个匹配仍可取消或选择新建，编辑器保存不重复询问', (tester) async {
    await insert('A', '1.0.0');
    await open(tester);
    await tap(tester, '取消');
    expect(await db.webDao.getAll(), hasLength(1));
    await tap(tester, '开始');
    await tap(tester, '创建新配置');
    expect(find.text('风险'), findsOneWidget);
    await tap(tester, '填入编辑器');
    await tap(tester, '保存');
    expect(await db.webDao.getAll(), hasLength(2));
    expect(find.text('已有相同规则'), findsNothing);
  });
  for (final (version, action) in [
    ('0.9.0', '升级'),
    ('2.0.0', '降级'),
    ('1.0.0', '覆盖'),
  ]) {
    testWidgets('多匹配选择目标后$action，仅替换选中的站点', (tester) async {
      await insert('A', '1.0.0');
      await insert('B', version);
      final sites = await db.webDao.getAll();
      await open(tester);
      await tap(tester, 'B · $version');
      expect(find.text('$version → 1.0.0'), findsOneWidget);
      expect(find.text('导入编辑器'), findsOneWidget);
      await tap(tester, action);
      final saved = await db.webDao.getAll();
      expect(saved, hasLength(2));
      expect(saved.first, sites.first);
      expect(saved.last.uuid, sites.last.uuid);
      expect(jsonDecode(saved.last.blueprint)['meta']['name'], rule.meta.name);
    });
  }
  testWidgets('相同内容允许覆盖，返回不写入', (tester) async {
    await insert(rule.meta.name, rule.meta.version);
    final original = (await db.webDao.getAll()).single;
    await open(tester);
    await tap(tester, '${rule.meta.name} · ${rule.meta.version}');
    expect(find.text('规则内容无变化'), findsOneWidget);
    expect(find.text('覆盖'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('开始'), findsOneWidget);
    expect((await db.webDao.getAll()).single, original);
  });

  testWidgets('编辑器禁止保存非法版本', (tester) async {
    await insert('A', '');
    final original = (await db.webDao.getAll()).single;
    await open(tester);
    await tap(tester, 'A · 0.0.0');
    await tap(tester, '导入编辑器');
    await tester.enterText(
      find.widgetWithText(CupertinoTextField, '1.0.0'),
      '1.2',
    );
    await tap(tester, '保存');
    expect(find.textContaining('版本号必须'), findsOneWidget);
    expect((await db.webDao.getAll()).single, original);
  });

  testWidgets('导入编辑器预填新规则并保存到原站点', (tester) async {
    await insert('A', '0.5.0');
    final original = (await db.webDao.getAll()).single;
    await open(tester);
    await tap(tester, 'A · 0.5.0');
    await tap(tester, '导入编辑器');
    final page = tester.widget<RulesEditPage>(find.byType(RulesEditPage));
    expect(page.db, original);
    expect(page.initial, rule);
    expect((await db.webDao.getAll()).single, original);
    await tester.enterText(find.byType(EditableText).first, '修改后的名称');
    await tap(tester, '保存');
    final updated = (await db.webDao.getAll()).single;
    expect(updated.uuid, original.uuid);
    expect(jsonDecode(updated.blueprint)['meta']['name'], '修改后的名称');
  });
}
