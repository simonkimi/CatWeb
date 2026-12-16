import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/cache/site_cache.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/controller/global.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/demo_sites/safebooru_definition.dart';
import 'package:catweb/data/offline/offline_cache_service.dart';
import 'package:catweb/data/repositories/site_repository.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/network/runtime/site_runtime_factory.dart';
import 'package:catweb/ui/pages/offline/offline_library.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_add_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_manager.dart';
import 'package:catweb/ui/pages/setting_page/setting_page.dart';
import 'package:catweb/ui/pages/site_config/site_details_page.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MissingMetadata extends Fake implements File {
  @override
  Future<bool> exists() async => false;
}

void main() {
  late DbService db;
  late GlobalService global;
  late SiteService sites;
  late OfflineCacheService offline;
  final template = buildSafebooruDefinition('site');
  String rule(String name, String version) => jsonEncode(
    template.copyWith(
      meta: template.meta.copyWith(name: name, version: version),
      options: template.options.copyWith(icon: ''),
    ),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingService(await SharedPreferences.getInstance());
    addTearDown(settings.dispose);
    db = DbService(database: AppDataBase.forTesting(NativeDatabase.memory()));
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    global = await GlobalService().init(documentDirectory: dir.path);
    addTearDown(global.dispose);
    final cache = SiteCache(directory: dir.path);
    addTearDown(cache.dispose);
    sites = SiteService(
      setting: settings,
      repository: SiteRepository(
        webDao: db.webDao,
        cookieJarDao: db.cookieJarDao,
      ),
      runtimeFactory: SiteRuntimeFactory(
        cacheForSite: (_) => cache,
        imageConcurrency: () => 1,
        cookieJarDao: db.cookieJarDao,
      ),
    );
    addTearDown(sites.dispose);
    offline = OfflineCacheService(db.offline, sites, dir.path);
  });

  Future<void> mount(WidgetTester tester, {double scale = 1}) async {
    await tester.binding.setSurfaceSize(Size(scale > 1 ? 320 : 390, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider.value(value: db),
          Provider.value(value: global),
          Provider.value(value: sites),
          Provider.value(value: offline),
          Provider.value(value: sites.setting),
        ],
        child: CupertinoApp(
          locale: const Locale('zh'),
          supportedLocales: I.supportedLocales,
          localizationsDelegates: I.localizationsDelegates,
          theme: CupertinoThemeData(
            brightness: scale > 1 ? Brightness.dark : Brightness.light,
          ),
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: child!,
          ),
          home: const SiteManager(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await db.dispose();
  }

  testWidgets('独立打开本地收藏和浏览历史', (tester) async {
    await mount(tester);
    for (final name in ['本地收藏', '浏览历史']) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(find.text('暂无$name'), findsOneWidget);
      Navigator.of(tester.element(find.text('暂无$name'))).pop();
      await tester.pumpAndSettle();
    }
    await unmount(tester);
  });

  testWidgets('空列表可以直接导入、新建，也能打开离线缓存和设置后返回', (tester) async {
    await mount(tester);
    expect(find.text('暂无站点'), findsOneWidget);
    await tester.tap(find.text('导入'));
    await tester.pumpAndSettle();
    expect(find.text('选择文件'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('离线缓存'));
    await tester.pumpAndSettle();
    expect(find.byType(OfflineLibrary), findsOneWidget);
    Navigator.of(tester.element(find.byType(OfflineLibrary))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    Navigator.of(tester.element(find.byType(SettingsPage))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(CupertinoIcons.add));
    await tester.pumpAndSettle();
    expect(find.byType(RulesEditPage), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('站点版本随规则更新，打开详情不改变选中状态', (tester) async {
    await db.webDao.insert(
      WebTableCompanion.insert(blueprint: rule('示例站点', '1.2.3'), env: '{}'),
    );
    final site = (await db.webDao.getAll()).single;
    await mount(tester);
    expect(find.text('v1.2.3'), findsOneWidget);
    await db.webDao.updateBlueprint(site, rule('示例站点', '1.3.0'));
    await tester.pumpAndSettle();
    expect(find.text('v1.3.0'), findsOneWidget);
    expect(find.text('v1.2.3'), findsNothing);
    await tester.tap(find.text('示例站点'));
    await tester.pumpAndSettle();
    expect(sites.id, site.id);
    expect(find.byIcon(CupertinoIcons.check_mark), findsOneWidget);
    await tester.tap(find.byIcon(CupertinoIcons.info));
    // 详情页会检查本地词典文件，使用没有词典的测试站点。
    await IOOverrides.runZoned(
      () => tester.pumpAndSettle(),
      createFile: (path) => _MissingMetadata(),
    );
    expect(find.byType(SiteDetailsPage), findsOneWidget);
    expect(sites.id, site.id);
    Navigator.of(tester.element(find.byType(SiteDetailsPage))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('示例站点'));
    await tester.pumpAndSettle();
    expect(sites.id, isNull);
    expect(find.byIcon(CupertinoIcons.check_mark), findsNothing);
    await unmount(tester);
  });

  testWidgets('深色窄屏大字体下长站名与版本分行，未填写版本也有提示', (tester) async {
    const name = '站点名称很长时版本号仍然可见';
    await db.webDao.insert(
      WebTableCompanion.insert(blueprint: rule(name, '1.4.0'), env: '{}'),
    );
    await db.webDao.insert(
      WebTableCompanion.insert(blueprint: rule('第二站点', ''), env: '{}'),
    );
    await mount(tester, scale: 2);
    expect(tester.takeException(), isNull);
    expect(find.text('未标注'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('v1.4.0')).dy,
      greaterThan(tester.getBottomLeft(find.text(name)).dy),
    );
    await unmount(tester);
  });
}
