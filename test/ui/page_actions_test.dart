import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:catweb/data/cache/site_cache.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/gallery_models.dart';
import 'package:catweb/data/models/site_render_model.dart';
import 'package:catweb/data/reader/reader_session.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/data/repositories/site_repository.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/network/runtime/site_runtime_factory.dart';
import 'package:catweb/src/rust/models/runtime.dart' as native;
import 'package:catweb/ui/pages/view_page/gallery/gallery_action_bar.dart';
import 'package:catweb/ui/pages/view_page/image/controller/image_read_notifier.dart';
import 'package:catweb/ui/pages/view_page/image/image_reader.dart';
import 'package:catweb/ui/pages/view_page/image/image_viewer.dart';
import 'package:catweb/utils/void_image.dart';
import 'package:dio/dio.dart';
import 'package:catweb/ui/pages/view_page/viewer_subpage_scaffold.dart';
import 'package:catweb/ui/widgets/cupertino_app_bar.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/reader/static_source.dart';

void main() {
  late SiteService sites;
  late AppDataBase db;
  late SiteRenderConfigModel website;
  late List<Map<String, dynamic>> events;
  late Completer<void> gate;
  late SiteCache cache;
  setUp(() {
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    cache = SiteCache(directory: dir.path);
    addTearDown(cache.dispose);
  });
  Future<void> setupSite({bool chooseFolder = false}) async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingService(await SharedPreferences.getInstance());
    addTearDown(settings.dispose);
    db = AppDataBase.forTesting(NativeDatabase.memory());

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

    events = [];
    gate = Completer<void>();
    final parser = RustParserEngine(
      pageScript: ({required source, runtime, dictionary, fetch}) async {
        final vars = runtime!.overrides;
        final data = vars['__catweb_event'];
        JsonMap result;
        if (data is native.ParserScalar_String) {
          final event = jsonDecode(data.field0) as Map<String, dynamic>;
          events.add(event);
          if (event['actionId'] == 'similar') {
            result = {
              'search': {
                'endpointId': 'normal',
                'query': event['page']['title']['rawValue'],
              },
            };
          } else if (chooseFolder && event['choice'] == null) {
            result = {
              'select': {
                'title': '选择收藏夹',
                'items': [
                  {'title': '我的收藏夹', 'value': '2'},
                  {'title': '取消收藏', 'value': 'favdel', 'destructive': true},
                ],
              },
            };
          } else if (event['trigger'] == 'userTap') {
            result = {
              'search': {
                'endpointId': 'normal',
                'query': event['user']['rawValue'],
              },
            };
          } else if (event['trigger'] == 'tagTap') {
            result = {
              'search': {
                'endpointId': 'normal',
                'query': event['tag']['text']['rawValue'],
              },
            };
          } else {
            if (event['trigger'] == 'galleryButton' ||
                event['trigger'] == 'readerToolbar') {
              await gate.future;
            }
            result = {'selected': !(event['selected'] as bool)};
          }
        } else if (source == 'detail') {
          result = {
            'title': '画廊标题',
            'subtitle': {'rawValue': 'user42', 'displayValue': '上传用户'},
            'description': '测试简介',
            'badges': [
              {
                'text': {'rawValue': 'raw', 'displayValue': '译名'},
              },
            ],
          };
        } else {
          final query = (vars['search'] as native.ParserScalar_String).field0;
          result = {
            'items': [
              {'idCode': 'foo', 'title': '结果$query'},
            ],
          };
        }
        return native.PageScriptOutput(
          json: jsonEncode(result),
          environment: const native.ParserEnvironmentPatch(
            global: {},
            scope: {},
            local: {
              'extra:favorite': native.ParserScalar.string('1'),
              'js:folder': native.ParserScalar.string('稍后阅读'),
            },
          ),
        );
      },
    );
    final definition = SiteDefinition(
      schemaVersion: 8,
      meta: const SiteMeta(
        id: 'id',
        name: 'Test',
        baseUrl: 'https://example.org',
      ),
      actions: const [
        ActionRule(
          id: 'similar',
          title: '类似画廊',
          icon: 'search',
          script: 'return {};',
        ),
        ActionRule(
          id: 'fav',
          title: '收藏',
          selectedTitle: r'${js:folder??已收藏}',
          icon: 'heart',
          selectedIcon: 'heart_fill',
          script: 'return {};',
        ),
      ],
      endpoints: [
        const EndpointRule(
          id: 'detail',
          name: '详情',
          source: EndpointSource.script(source: 'detail'),
          config: EndpointConfig.gallery(pagination: PaginationRule.none()),
          actionBindings: [
            ActionBinding(
              actionId: 'similar',
              trigger: ActionTrigger.galleryButton,
            ),
            ActionBinding(
              actionId: 'fav',
              trigger: ActionTrigger.galleryButton,
              selectedVariable: 'extra:favorite',
            ),
            ActionBinding(actionId: 'fav', trigger: ActionTrigger.tagTap),
            ActionBinding(actionId: 'fav', trigger: ActionTrigger.userTap),
          ],
        ),
        for (final style in ListDisplayStyle.values)
          EndpointRule(
            id: style.name,
            name: '列表',
            source: const EndpointSource.script(source: 'list'),
            config: EndpointConfig.list(
              displayStyle: style,
              search: true,
              pagination: const PaginationRule.none(),
            ),
            actionBindings: const [
              ActionBinding(
                actionId: 'fav',
                trigger: ActionTrigger.listToolbar,
              ),
              ActionBinding(actionId: 'fav', trigger: ActionTrigger.listItem),
            ],
          ),
        const EndpointRule(
          id: 'reader',
          name: '阅读器',
          source: EndpointSource.directImage(),
          config: EndpointConfig.reader(),
          actionBindings: [
            ActionBinding(
              actionId: 'fav',
              trigger: ActionTrigger.readerToolbar,
            ),
          ],
        ),
      ],
    );
    website = SiteRenderConfigModel(
      definition: definition,
      dbEntity: WebTableData(
        id: 1,
        uuid: 'demo',
        blueprint: '',
        env: '{}',
        favicon: Uint8List(0),
        lastOpen: 0,
        settings: '{}',
        loginCookies: '',
      ),
      repository: sites.repository,
      runtimeFactory: sites.runtimeFactory,
      parserEngine: parser,
    );
    sites.currentSite = website;
  }

  Widget app(Widget home) => Provider.value(
    value: sites,
    child: CupertinoApp(
      locale: const Locale('zh'),
      supportedLocales: I.supportedLocales,
      localizationsDelegates: I.localizationsDelegates,
      home: home,
    ),
  );
  testWidgets(
    'gallery uses parsed state, blocks duplicates and returns from tag results',
    (tester) async {
      await setupSite();
      await tester.pumpWidget(
        app(
          ViewerPage(
            endpoint: website.endpoint('detail'),
            website: website,
            requestContext: RequestContext({'idCode': 'abc'}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('稍后阅读'), findsOneWidget);
      expect(find.text('类似画廊'), findsOneWidget);
      final bar = find.byType(GalleryActionBar);
      expect(bar, findsOneWidget);
      for (final title in ['类似画廊', '稍后阅读']) {
        expect(
          find.descendant(of: bar, matching: find.text(title)),
          findsOneWidget,
        );
      }
      expect(find.descendant(of: bar, matching: find.text('阅读')), findsNothing);
      final read = tester.getRect(find.text('阅读'));
      final similar = tester.getRect(find.text('类似画廊'));
      expect(read.bottom, lessThan(tester.getTopLeft(bar).dy));
      expect(tester.getSize(bar).height, lessThanOrEqualTo(84));
      expect(
        tester.getCenter(find.byIcon(CupertinoIcons.search)).dy,
        lessThan(similar.top),
      );
      await tester.tap(find.text('类似画廊'));
      await tester.pumpAndSettle();
      expect(events.single['trigger'], 'galleryButton');
      expect(find.text('结果画廊标题'), findsOneWidget);
      await tester.tap(find.byType(CupertinoBackLeading));
      await tester.pumpAndSettle();
      expect(find.text('稍后阅读'), findsOneWidget);
      events.clear();
      await tester.tap(find.text('稍后阅读'));
      await tester.tap(find.text('稍后阅读'));
      await tester.pump();
      expect(events, hasLength(1));
      expect(events.single['idCode'], 'abc');
      expect(events.single['page']['title']['rawValue'], '画廊标题');
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('收藏'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('译名'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('译名'));
      await tester.pumpAndSettle();
      expect(events.last['tag']['source'], 'badges');
      expect(find.text('结果raw'), findsOneWidget);
      await tester.tap(find.byType(CupertinoBackLeading));
      await tester.pumpAndSettle();
      expect(find.text('收藏'), findsOneWidget);
      expect(find.text('上传用户'), findsNWidgets(2));
      for (final user in [find.text('上传用户').first, find.text('上传用户').last]) {
        await Scrollable.ensureVisible(tester.element(user), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(user);
        await tester.pumpAndSettle();
        expect(events.last['trigger'], 'userTap');
        expect(events.last['user']['displayValue'], '上传用户');
        expect(find.text('结果user42'), findsOneWidget);
        await tester.tap(find.byType(CupertinoBackLeading));
        await tester.pumpAndSettle();
      }
      sites.pageReloadNotifier.value++;
      await tester.pumpAndSettle();
      expect(find.text('稍后阅读'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await sites.dispose();
      await db.close();
    },
  );

  testWidgets('gallery without custom actions retains header reading button', (
    tester,
  ) async {
    await setupSite();
    await tester.pumpWidget(
      app(
        ViewerPage(
          endpoint: website.endpoint('detail').copyWith(actionBindings: []),
          website: website,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GalleryActionBar), findsNothing);
    expect(find.byType(GalleryActionButton), findsNothing);
    expect(find.text('阅读'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await sites.dispose();
    await db.close();
  });

  testWidgets(
    'dismiss selection without submitting, resume once after choosing',
    (tester) async {
      await setupSite(chooseFolder: true);
      gate.complete();
      await tester.pumpWidget(
        app(ViewerPage(endpoint: website.endpoint('detail'), website: website)),
      );
      await tester.pumpAndSettle();
      Future<void> open() async {
        await tester.tap(find.text('稍后阅读'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.text('选择收藏夹'), findsOneWidget);
      }

      await open();
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(events, hasLength(1));
      await open();
      await tester.tap(find.text('取消收藏'));
      await tester.pumpAndSettle();
      expect(events.map((event) => event['choice']), [null, null, 'favdel']);
      expect(find.text('收藏'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await sites.dispose();
      await db.close();
    },
  );

  for (final style in ListDisplayStyle.values) {
    testWidgets('toolbar and item menu ${style.name}', (tester) async {
      await setupSite();
      await tester.pumpWidget(
        app(
          ViewerPage(endpoint: website.endpoint(style.name), website: website),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(CupertinoIcons.heart));
      await tester.pumpAndSettle();
      expect(events.single['trigger'], 'listToolbar');
      if (style == ListDisplayStyle.normal) {
        await tester.longPress(find.text('结果'));
      } else {
        await tester.tap(
          find.text('结果'),
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryMouseButton,
        );
      }
      await tester.pumpAndSettle();
      await tester.tap(find.text('收藏'));
      await tester.pumpAndSettle();
      expect(events.last['trigger'], 'listItem');
      expect(events.last['item']['idCode'], 'foo');
      expect(events.last['idCode'], 'foo');
      expect(events.last['index'], 0);
      await tester.pumpWidget(const SizedBox());
      await sites.dispose();
      await db.close();
    });
  }
  testWidgets('changing reader target discards a delayed result', (
    tester,
  ) async {
    await setupSite();
    final pages = PagedLoader(
      source: StaticSource([
        for (final i in [0, 1])
          GalleryItemModel(
            DetailPreviewItem(
              target: 'id$i',
              previewImage: ImageResult(url: 'https://example.org/$i'),
            ),
          ),
      ]),
    );
    await pages.loadInitial();
    final bytes = Uint8List.fromList(voidImageData);
    website.session.imageDio.interceptors.insert(
      0,
      InterceptorsWrapper(
        onRequest: (request, handler) => handler.resolve(
          Response<Uint8List>(
            requestOptions: request,
            statusCode: 200,
            data: bytes,
          ),
        ),
      ),
    );
    sites.setting.readerDirectory.value = ReaderDirection.ltr;
    final session = ReaderSession(
      initialSource: PagedReaderSource(
        pages,
        website.endpoint('reader'),
        RequestContext(),
      ),
      initialIndex: 0,
      executor: website.session.executor,
      repository: website.imageRepository,
    );
    await tester.pumpWidget(
      app(
        Provider.value(
          value: sites.setting,
          child: ImageReader(session: session),
        ),
      ),
    );
    await tester.pump();
    final context = tester.element(find.byType(ImageViewer).first);
    await tester.runAsync(() => precacheImage(MemoryImage(bytes), context));
    await tester.pumpAndSettle();
    final reader = context.read<ReaderNotifier>();
    await tester.tapAt(const Offset(400, 300));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(CupertinoIcons.heart));
    await tester.pump();
    reader.jumpToPage(1);
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();
    expect(events.single['image']['url'], 'https://example.org/0');
    expect(events.single['idCode'], 'id0');
    expect(find.byIcon(CupertinoIcons.heart), findsOneWidget);
    await tester.tap(find.byIcon(CupertinoIcons.heart));
    await tester.pumpAndSettle();
    expect(events.last['index'], 1);
    expect(events.last['idCode'], 'id1');
    expect(find.byIcon(CupertinoIcons.heart_fill), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await sites.dispose();
    await db.close();
  });
}
