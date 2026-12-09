import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/repositories/site_repository.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/network/runtime/site_runtime_factory.dart';
import 'package:catweb/ui/pages/site_config/site_settings_section.dart';
import 'package:catweb/ui/widgets/dark_image.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('parses overrides and omits fields that follow global', () {
    const encoded =
        '{"imageMaskInDarkMode":false,"concurrencyCount":-1,'
        '"preloadCount":0,"readerDirection":"ttb","protectCookie":true}';
    final settings = SiteSettings.parse(encoded);

    expect(settings.imageMaskInDarkMode, isFalse);
    expect(settings.concurrencyCount, -1);
    expect(settings.preloadCount, 0);
    expect(settings.readerDirection, ReaderDirection.ttb);
    expect(settings.protectCookie, isTrue);
    expect(settings.encode(), encoded);
    expect(SiteSettings.parse('{}'), SiteSettings.empty);
    expect(SiteSettings.parse('not json'), SiteSettings.empty);
    expect(
      SiteSettings.parse(
        '{"imageMaskInDarkMode":null,"readerDirection":"sideways","preloadCount":"3"}',
      ),
      SiteSettings.empty,
    );
  });

  test('cookie protection uses the site value or follows global', () async {
    SharedPreferences.setMockInitialValues({'protectCookie': true});
    final settings = SettingService(await SharedPreferences.getInstance());
    addTearDown(settings.dispose);

    expect(SiteSettings.empty.cookieProtection(settings), isTrue);
    settings.protectCookie.value = false;
    expect(SiteSettings.empty.cookieProtection(settings), isFalse);
    expect(
      const SiteSettings(protectCookie: true).cookieProtection(settings),
      isTrue,
    );
    expect(
      const SiteSettings(protectCookie: false).cookieProtection(settings),
      isFalse,
    );
    expect(SiteSettings.forImportedRule(disableSafeMode: false), '{}');
    settings.protectCookie.value = true;
    expect(
      SiteSettings.forImportedRule(disableSafeMode: true),
      '{"protectCookie":false}',
    );
    expect(
      SiteSettings.parse(SiteSettings.forImportedRule(disableSafeMode: true))
          .cookieProtection(settings),
      isFalse,
    );
  });

  testWidgets('DarkWidget masks only when the resolved setting is on', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'imageMaskInDarkMode': true});
    final settings = SettingService(await SharedPreferences.getInstance());
    final db = DbService(
      database: AppDataBase.forTesting(NativeDatabase.memory()),
    );
    final sites = SiteService(
      setting: settings,
      repository: SiteRepository(
        webDao: db.webDao,
        cookieJarDao: db.cookieJarDao,
      ),
      runtimeFactory: SiteRuntimeFactory(
        cacheForSite: (_) => throw StateError('unused'),
        imageConcurrency: () => 1,
        cookieJarDao: db.cookieJarDao,
      ),
    );
    addTearDown(settings.dispose);
    addTearDown(sites.dispose);
    addTearDown(db.dispose);

    Future<void> pump() {
      return tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider.value(value: settings),
            Provider.value(value: sites),
          ],
          child: const CupertinoApp(
            theme: CupertinoThemeData(brightness: Brightness.dark),
            home: DarkWidget(child: SizedBox.shrink()),
          ),
        ),
      );
    }

    await pump();
    expect(find.byType(ColorFiltered), findsOneWidget);

    sites.siteSettings.value = const SiteSettings(imageMaskInDarkMode: false);
    await pump();
    expect(find.byType(ColorFiltered), findsNothing);

    sites.siteSettings.value = const SiteSettings(imageMaskInDarkMode: true);
    settings.imageMaskInDarkMode.value = false;
    await pump();
    expect(find.byType(ColorFiltered), findsOneWidget);
  });

  testWidgets('site settings page writes an override and can follow global', (
    tester,
  ) async {
    final db = DbService(
      database: AppDataBase.forTesting(NativeDatabase.memory()),
    );
    addTearDown(db.dispose);
    await db.webDao.insert(
      WebTableCompanion.insert(blueprint: '{}', env: '{}'),
    );
    var site = (await db.webDao.getAll()).single;

    Future<void> pump() {
      return tester.pumpWidget(
        Provider.value(
          value: db,
          child: CupertinoApp(
            locale: const Locale('zh'),
            localizationsDelegates: I.localizationsDelegates,
            supportedLocales: I.supportedLocales,
            home: SiteSettingsSection(site: site),
          ),
        ),
      );
    }

    await pump();
    expect(find.text('跟随全局'), findsWidgets);
    await tester.tap(find.text('深色模式下预览图片变暗'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('关闭'));
    await tester.pumpAndSettle();
    site = (await tester.runAsync(() => db.webDao.getAll()))!.single;
    expect(SiteSettings.parse(site.settings).imageMaskInDarkMode, isFalse);

    await pump();
    await tester.tap(find.text('深色模式下预览图片变暗'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.widgetWithText(CupertinoNavigationBar, '深色模式下预览图片变暗'),
          matching: find.byType(CupertinoPageScaffold),
        ),
        matching: find.text('跟随全局'),
      ),
    );
    await tester.pumpAndSettle();
    site = (await tester.runAsync(() => db.webDao.getAll()))!.single;
    expect(SiteSettings.parse(site.settings).imageMaskInDarkMode, isNull);
    expect(site.settings, '{}');
  });
}
