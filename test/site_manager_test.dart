import 'dart:convert';
import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/cache/site_cache.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/controller/global.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/repositories/site_repository.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/network/runtime/site_runtime_factory.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_manager.dart';
import 'package:catweb/ui/widgets/modal_sheet.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('manages site details inside the same site manager sheet', (
    tester,
  ) async {
    final priorPicker = FilePickerPlatform.instance;
    FilePickerPlatform.instance = _CookieFilePicker();
    addTearDown(() => FilePickerPlatform.instance = priorPicker);
    String? clipboard;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    final db = DbService(
      database: AppDataBase.forTesting(NativeDatabase.memory()),
    );
    final global = _TestGlobalService();
    final directory = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('catweb_site_manager_'),
    ))!;
    await tester.runAsync(() => global.init(documentDirectory: directory.path));
    addTearDown(() => directory.delete(recursive: true));
    addTearDown(global.dispose);
    final rootRoutes = _RootRoutes();
    SharedPreferences.setMockInitialValues({});
    final settings = SettingService(await SharedPreferences.getInstance());
    addTearDown(settings.dispose);
    final sites = SiteService(
      setting: settings,
      repository: SiteRepository(
        webDao: db.webDao,
        cookieJarDao: db.cookieJarDao,
      ),
      runtimeFactory: SiteRuntimeFactory(
        cacheForSite: global.cacheForSite,
        imageConcurrency: () => 1,
        cookieJarDao: db.cookieJarDao,
        dictionaries: global.dictionaries,
      ),
    );
    addTearDown(db.dispose);
    addTearDown(sites.dispose);

    const blueprint = SiteDefinition(
      schemaVersion: SiteDefinition.currentSchemaVersion,
      meta: SiteMeta(
        id: 'example',
        name: 'Example Site',
        baseUrl: 'https://example.test',
      ),
    );
    await tester.runAsync(
      () => db.webDao.insert(
        WebTableCompanion.insert(
          blueprint: jsonEncode(blueprint.toJson()),
          env: '{}',
        ),
      ),
    );
    final site = (await tester.runAsync(db.webDao.getAll))!.single;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider.value(value: db),
          Provider.value(value: settings),
          Provider<GlobalService>.value(value: global),
          Provider.value(value: sites),
        ],
        child: CupertinoApp(
          locale: const Locale('zh'),
          localizationsDelegates: I.localizationsDelegates,
          supportedLocales: I.supportedLocales,
          builder: BotToastInit(),
          navigatorObservers: [BotToastNavigatorObserver(), rootRoutes],
          home: Builder(
            builder: (context) => CupertinoButton(
              onPressed: () => showCupertinoModalSheet<void>(
                context: context,
                builder: (_) => const SiteManager(),
              ),
              child: const Text('打开站点管理'),
            ),
          ),
        ),
      ),
    );
    Future<void> settle() async {
      await tester.pump();
      await tester.runAsync(() => global.dictionaries.info(site.uuid));
      await tester.pumpAndSettle();
    }

    Future<void> tap(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await settle();
    }

    Future<void> back() async {
      await tester.binding.handlePopRoute();
      await settle();
    }

    await tap('打开站点管理');
    var sheetRoute = rootRoutes.routes.last;
    expect(sheetRoute, isA<CupertinoModalSheetRoute<void>>());

    await tester.tap(find.byIcon(CupertinoIcons.settings));
    await settle();
    expect(rootRoutes.routes.last, same(sheetRoute));
    await tap('显示');
    await tap('同时加载图片数量');
    expect(rootRoutes.routes.last, same(sheetRoute));
    await tap('不限制');
    expect(settings.concurrencyCount.value, -1);
    expect(find.text('同时加载图片数量'), findsOneWidget);
    await back();
    await tap('安全');
    await tester.tap(find.byType(CupertinoSwitch).last);
    await settle();
    expect(find.byType(CupertinoAlertDialog), findsOneWidget);
    expect(rootRoutes.routes.last, same(sheetRoute));
    await tap('取消');
    expect(settings.protectCookie.value, isTrue);
    await back();
    await back();
    expect(find.text('站点管理'), findsOneWidget);
    expect(rootRoutes.routes.last, same(sheetRoute));

    final more = find.byWidgetPredicate(
      (widget) => widget is Icon && widget.semanticLabel == '站点详情',
    );
    await tester.tap(more);
    await settle();
    expect(find.text('站点详情'), findsOneWidget);
    expect(find.text('https://example.test'), findsOneWidget);
    expect(sites.id, isNull);
    expect(rootRoutes.routes.last, same(sheetRoute));

    await back();
    expect(find.text('站点管理'), findsOneWidget);
    expect(rootRoutes.routes.last, same(sheetRoute));
    await tester.tap(more);
    await settle();

    await tap('编辑规则');
    expect(find.text('规则编辑'), findsOneWidget);
    expect(find.text('站点管理'), findsNothing);
    expect(rootRoutes.routes.last, isNot(same(sheetRoute)));
    expect(rootRoutes.routes.last, isA<CupertinoPageRoute<void>>());
    final name = find.byWidgetPredicate(
      (widget) =>
          widget is CupertinoTextField &&
          widget.controller?.text == blueprint.meta.name,
    );
    await tester.enterText(name, 'Edited Site');
    await tap('保存');
    expect(find.text('打开站点管理'), findsOneWidget);
    expect(rootRoutes.routes, hasLength(1));

    await tap('打开站点管理');
    sheetRoute = rootRoutes.routes.last;
    expect(sheetRoute, isA<CupertinoModalSheetRoute<void>>());
    await tester.tap(more);
    await settle();
    expect(find.text('Edited Site'), findsOneWidget);
    await tap('分享规则');
    expect(jsonDecode(clipboard!)['meta']['name'], 'Edited Site');
    await tester.pump(const Duration(seconds: 4));

    await tap('查看 Cookies');
    expect(find.text('没有已保存的 Cookie'), findsOneWidget);
    expect(rootRoutes.routes.last, same(sheetRoute));
    await back();
    await tap('导入 Cookies.txt');
    await tap('查看 Cookies');
    expect(find.text('session'), findsOneWidget);
    expect(find.text('example.test/account'), findsOneWidget);
    expect(find.text('cookie-value'), findsNothing);
    await tap('session');
    expect(find.text('cookie-value'), findsOneWidget);
    await tap('确认');
    await tester.pump(const Duration(seconds: 4));
    await back();

    await tap('缓存');
    expect(find.text('无法读取缓存大小'), findsOneWidget);
    await tap('重试');
    expect(find.text('2.0 KB'), findsOneWidget);
    expect(find.text('512 B'), findsOneWidget);
    await tap('清除所有缓存');
    await tap('清除');
    expect(find.text('0 B'), findsNWidgets(2));
    expect(global.clearedSites, [site.uuid]);
    await tap('基础');
    await tap('缓存');
    expect(global.sizeReads, 4);

    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await settle();
    expect(find.byType(CupertinoSlidingSegmentedControl<int>), findsOneWidget);
    expect(rootRoutes.routes.last, same(sheetRoute));
    await tap('基础');
    await tap('设置');
    expect(find.text('编辑规则').hitTestable(), findsNothing);
    expect(find.text('图片缓存').hitTestable(), findsNothing);
    await tap('基础');
    await tap('删除站点');
    await tap('删除');
    expect(find.text('站点管理'), findsOneWidget);
    expect(find.text('没有找到站点'), findsOneWidget);
    expect(rootRoutes.routes.last, same(sheetRoute));
    await tester.tap(find.byIcon(CupertinoIcons.back));
    await settle();
    expect(find.text('站点管理'), findsNothing);
    expect(rootRoutes.routes, hasLength(1));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}

class _RootRoutes extends NavigatorObserver {
  final routes = <Route<dynamic>>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    routes.add(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    routes.remove(route);
  }
}

class _TestGlobalService extends GlobalService {
  var sizeReads = 0;
  final clearedSites = <String>[];

  @override
  Future<SiteCacheSize> getCacheSize(String uuid) async {
    sizeReads++;
    if (sizeReads == 1) throw StateError('Test cache unavailable');
    return clearedSites.contains(uuid)
        ? const SiteCacheSize(imageBytes: 0, documentBytes: 0)
        : const SiteCacheSize(imageBytes: 2048, documentBytes: 512);
  }

  @override
  Future<void> clearCache(String uuid) async {
    clearedSites.add(uuid);
  }
}

class _CookieFilePicker extends FilePickerPlatform {
  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => _CookieFile();
}

final class _CookieFile extends PlatformFile {
  @override
  Future<Uint8List> readAsBytes() async => utf8.encode(
    'example.test\tFALSE\t/account\tTRUE\t0\tsession\tcookie-value',
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
