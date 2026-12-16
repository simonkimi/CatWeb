import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/demo_sites/jmcomic_definition.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/gallery_models.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/reader/image_resolver.dart';
import 'package:catweb/data/reader/reader_layout.dart';
import 'package:catweb/data/reader/reader_quality_selector.dart';
import 'package:catweb/data/reader/reader_session.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/data/site_runtime/site_page_source.dart';
import 'package:catweb/network/runtime/processor_request_metadata.dart';
import 'package:catweb/ui/pages/view_page/image/controller/image_read_notifier.dart';
import 'package:catweb/ui/pages/view_page/image/controller/reader_load_notifier.dart';
import 'package:catweb/ui/pages/view_page/image/image_reader.dart';
import 'package:catweb/ui/pages/view_page/image/toolbar/image_slider.dart';
import 'package:catweb/ui/pages/view_page/image/preview/scrub_preview.dart';
import 'package:catweb/ui/pages/view_page/image/image_viewer.dart';
import 'package:catweb/ui/widgets/image_loader.dart';
import 'package:catweb/ui/widgets/list_extended_card.dart';
import 'package:catweb/utils/void_image.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'static_source.dart';

class _Site extends Fake implements SiteService {
  @override
  final siteSettings = ValueNotifier(const SiteSettings(preloadCount: 0));
}

class _Executor implements SiteExecutor {
  @override
  final site = const SiteCompiler().compile(buildJmcomicDefinition('test'));
  final calls = <String>[];
  final results = <String, ImageReaderResult>{};
  Completer<void>? block;
  @override
  Future<ExecutionResult<T>> execute<T>(
    SiteOperation<T> operation,
    CancellationScope cancellation,
  ) async {
    final id = operation.context.variables['idcode'].toString();
    calls.add(id);
    if (block case final gate?) {
      block = null;
      await gate.future;
    }
    final data = switch (operation.endpointId) {
      'jm-album' => const DetailParserResult(
        groups: [
          DetailGroupItem(target: 'a'),
          DetailGroupItem(target: 'b'),
          DetailGroupItem(target: 'c'),
        ],
        envs: [],
        errors: [],
      ),
      'jm-chapter' => DetailParserResult(
        previews: [
          for (var i = 0; i < (id == 'b' ? 1 : 2); i++)
            DetailPreviewItem(
              previewImage: ImageResult(url: 'https://test/$id$i'),
            ),
        ],
        envs: [],
        errors: [],
      ),
      _ =>
        results[id] ??
            ImageReaderResult(
              image: ImageResult(url: 'https://test/$id'),
              envs: [],
              errors: [],
            ),
    };
    return ExecutionResult(
      data: data as T,
      context: operation.context,
      response: RawResponse(statusCode: 200, body: Uint8List(0)),
      isLast: true,
    );
  }
}

void main() {
  test('所有布局都能往返映射，封面、单数尾页及空集合不越界', () {
    for (final direction in ReaderDirection.values) {
      for (final type in ReaderDisplayType.values) {
        final layout = ReaderLayout(direction, type);
        for (var n = 0; n < 11; n++) {
          final images = <int>[];
          for (var p = 0; p < layout.displayPageCount(n); p++) {
            final pair = layout.imageIndicesOf(p, n);
            if (layout.vertical ||
                type == ReaderDisplayType.single ||
                (type == ReaderDisplayType.doubleCover && p == 0)) {
              expect(pair, hasLength(1));
            }
            for (final i in pair) {
              expect(layout.displayIndexOf(i), p);
            }
            images.addAll(pair);
          }
          expect(images, List.generate(n, (i) => i));
          expect(layout.imageIndicesOf(layout.displayPageCount(n), n), isEmpty);
        }
      }
    }
  });

  test('画质回退和同地址去重', () {
    const a = ImageResult(url: 'a');
    const b = ImageResult(url: 'b');
    final choice = ReaderQualitySelector(
      const ImageReaderResult(
        image: a,
        largerImage: b,
        rawImage: b,
        envs: [],
        errors: [],
      ),
      ImageQuality.defaultQ,
    );
    expect(choice.canLoad(ImageQuality.original), isTrue);
    choice.selected = ImageQuality.larger;
    expect(choice.canLoad(ImageQuality.original), isFalse);
    expect(
      ReaderQualitySelector(
        const ImageReaderResult(image: a, envs: [], errors: []),
        ImageQuality.original,
      ).image,
      a,
    );
  });

  late SettingService settings;
  late _Executor executor;
  late ImageRepository repository;
  late _Site site;
  late Dio dio;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingService(await SharedPreferences.getInstance());
    site = _Site();
    executor = _Executor();
    dio = Dio();
    repository = ImageRepository(
      siteId: 'test',
      dio: dio,
      cacheOptions: CacheOptions(store: MemCacheStore()),
      maxConcurrency: 1,
    );
  });
  tearDown(() async {
    await repository.dispose();
    settings.dispose();
    site.siteSettings.dispose();
    dio.close(force: true);
  });

  testWidgets('雪碧图缩略图按裁剪区域填满高度，首张和后续图片均不压扁', (tester) async {
    final bytes = (await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawColor(const Color(0xFF0000FF), BlendMode.src);
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 200, 278),
        Paint()..color = const Color(0xFFFF0000),
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(4000, 282);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      picture.dispose();
      return data!.buffer.asUint8List();
    }))!;
    final boundaryKey = GlobalKey();
    for (final x in [0.0, 200.0]) {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<SettingService>.value(value: settings),
            Provider<SiteService>.value(value: site),
          ],
          child: CupertinoApp(
            home: Center(
              child: RepaintBoundary(
                key: boundaryKey,
                child: SizedBox(
                  width: 200,
                  height: 278,
                  child: FittedImage(
                    repository: repository,
                    model: ImageResult(width: 200, height: 278, x: x, y: 0),
                    bytes: bytes,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => precacheImage(
          MemoryImage(bytes),
          tester.element(find.byType(FittedImage)),
        ),
      );
      await tester.pumpAndSettle();
      final pixels = (await tester.runAsync(() async {
        final boundary =
            boundaryKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1);
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        image.dispose();
        return data!.buffer.asUint8List();
      }))!;
      // 检查顶部、中部和底部的实际像素，避免只验证组件占位尺寸。
      for (final y in [10, 139, 267]) {
        final offset = (y * 200 + 100) * 4;
        expect(
          pixels.sublist(offset, offset + 4),
          x == 0 ? [255, 0, 0, 255] : [0, 0, 255, 255],
          reason: 'x=$x, y=$y 应显示裁剪区域的颜色',
        );
      }
    }
  });

  testWidgets('横版列表封面加载后保持高度，新数据使用已解码比例，真实尺寸优先', (tester) async {
    final bytes = Uint8List.fromList(voidImageData);
    final gate = Completer<void>();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          await gate.future;
          handler.resolve(
            Response<Uint8List>(
              requestOptions: options,
              statusCode: 200,
              data: bytes,
            ),
          );
        },
      ),
    );
    const url = 'https://test/preview';
    const image = ImageResult(url: url);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<SettingService>.value(value: settings),
          Provider<SiteService>.value(value: site),
        ],
        child: CupertinoApp(
          home: Center(
            child: ListExtendedCard(
              model: const ListParserResultItem(previewImage: image),
              onTap: () {},
              defaultAspectRatio: 16 / 9,
              repository: repository,
            ),
          ),
        ),
      ),
    );
    final cover = find.byType(ImageCover);
    expect(tester.getSize(cover), const Size(110, 110 * 9 / 16));
    await tester.runAsync(
      () => precacheImage(MemoryImage(bytes), tester.element(cover)),
    );
    gate.complete();
    await tester.pumpAndSettle();
    expect(tester.getSize(cover), const Size(110, 110 * 9 / 16));
    expect(repository.aspectRatioFor(image, 16 / 9), 16 / 9);
    expect(repository.aspectRatioFor(image.copyWith(), 16 / 9), 1);
    expect(
      repository.aspectRatioFor(
        image.copyWith(width: 500, height: 200),
        16 / 9,
      ),
      2.5,
    );
    expect(
      repository.aspectRatioFor(
        image,
        null,
        variant: ImageResourceVariant.reader,
      ),
      3 / 4,
    );
  });

  for (final direction in ReaderDirection.values) {
    testWidgets('网格预览保留第 50 张，选择第 100 张后恢复 $direction', (tester) async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(
            Response<Uint8List>(
              requestOptions: options,
              statusCode: 200,
              data: Uint8List.fromList(voidImageData),
            ),
          ),
        ),
      );
      settings.readerDirectory.value = direction;
      final pages = PagedLoader(
        source: StaticSource([
          for (var i = 0; i < 100; i++)
            GalleryItemModel(
              DetailPreviewItem(
                previewImage: ImageResult(url: 'https://test/$i'),
              ),
            ),
        ]),
      );
      await pages.loadInitial();
      final session = ReaderSession(
        initialSource: PagedReaderSource(
          pages,
          executor.site.endpoint('jm-reader'),
          RequestContext(),
        ),
        initialIndex: 49,
        executor: executor,
        repository: repository,
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<SettingService>.value(value: settings),
            Provider<SiteService>.value(value: site),
          ],
          child: CupertinoApp(
            home: ImageReader(
              session: session,
              initialMode: ReaderMode.preview,
            ),
          ),
        ),
      );
      await tester.pump();
      final grid = find.byType(GridView);
      final reader = tester.element(grid).read<ReaderNotifier>();
      expect(find.text('50').hitTestable(), findsOneWidget);
      expect(find.byType(ImageViewer), findsNothing);
      await tester.scrollUntilVisible(
        find.text('100'),
        400,
        scrollable: find.descendant(
          of: grid,
          matching: find.byType(Scrollable),
        ),
      );
      expect(reader.currentPage, 49);
      expect(reader.imageLoadNotifier.imageAt(49), isNull);
      await tester.tap(find.text('100'));
      await tester.pump();
      await tester.pump();
      expect(grid, findsNothing);
      expect(reader.currentPage, 99);
      expect(reader.readerDirectory, direction);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byIcon(CupertinoIcons.square_grid_2x2));
      await tester.pump();
      expect(tester.element(grid).read<ReaderNotifier>(), same(reader));
      expect(find.text('100').hitTestable(), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.bySemanticsLabel('查看图片'));
      await tester.pump();
      expect(grid, findsNothing);
      expect(reader.currentPage, 99);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
    });
  }

  testWidgets('纵向阅读器按页面比例占位，解码后完整显示，并在重建时沿用真实比例', (tester) async {
    final bytes = Uint8List.fromList(voidImageData);
    final gate = Completer<void>();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          await gate.future;
          handler.resolve(
            Response<Uint8List>(
              requestOptions: options,
              statusCode: 200,
              data: bytes,
            ),
          );
        },
      ),
    );
    settings.readerDirectory.value = ReaderDirection.ttb;
    const image = ImageResult(url: 'https://test/reader');
    final pages = PagedLoader(
      source: StaticSource([
        GalleryItemModel(const DetailPreviewItem(previewImage: image)),
      ]),
    );
    await pages.loadInitial();
    final session = ReaderSession(
      initialSource: PagedReaderSource(
        pages,
        executor.site.endpoint('jm-reader'),
        RequestContext(),
      ),
      initialIndex: 0,
      executor: executor,
      repository: repository,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<SettingService>.value(value: settings),
          Provider<SiteService>.value(value: site),
        ],
        child: CupertinoApp(home: ImageReader(session: session)),
      ),
    );
    final viewer = find.byType(ImageViewer);
    await tester.pump();
    expect(tester.getSize(viewer).aspectRatio, closeTo(2 / 3, 0.001));
    await tester.runAsync(
      () => precacheImage(MemoryImage(bytes), tester.element(viewer)),
    );
    gate.complete();
    await tester.pumpAndSettle();
    expect(tester.getSize(viewer).aspectRatio, 1);
    expect(
      repository.aspectRatioFor(
        image,
        2 / 3,
        variant: ImageResourceVariant.reader,
      ),
      1,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 50));
  });

  Future<ReaderNotifier> openReader(
    WidgetTester tester,
    ReaderDirection direction,
    List<int> requests, {
    bool parsed = false,
    List<int>? readerRequests,
  }) async {
    settings.readerDirectory.value = direction;
    final bytes = Uint8List.fromList(voidImageData);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final index = int.parse(options.uri.pathSegments.last);
          requests.add(index);
          if (options.extra[processorVariantKey] == 'reader') {
            readerRequests?.add(index);
          }
          handler.resolve(
            Response<Uint8List>(
              requestOptions: options,
              statusCode: 200,
              data: bytes,
            ),
          );
        },
      ),
    );
    final pages = PagedLoader(
      source: StaticSource([
        for (int i = 0; i < 120; i++)
          GalleryItemModel(
            DetailPreviewItem(
              target: parsed ? '$i' : null,
              previewImage: ImageResult(url: 'https://test/$i'),
            ),
          ),
      ]),
    );
    await pages.loadInitial();
    final session = ReaderSession(
      initialSource: PagedReaderSource(
        pages,
        parsed
            ? const EndpointRule(
                id: 'reader',
                name: 'reader',
                source: EndpointSource.script(source: 'return {};'),
                config: EndpointConfig.reader(),
              )
            : executor.site.endpoint('jm-reader'),
        RequestContext(),
      ),
      initialIndex: 4,
      executor: executor,
      repository: repository,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<SettingService>.value(value: settings),
          Provider<SiteService>.value(value: site),
        ],
        child: CupertinoApp(home: ImageReader(session: session)),
      ),
    );
    final context = tester.element(find.byType(ImageViewer).first);
    await tester.runAsync(() => precacheImage(MemoryImage(bytes), context));
    await tester.pumpAndSettle();
    return context.read<ReaderNotifier>();
  }

  Finder picture(int index) =>
      find.byWidgetPredicate((w) => w is ImageViewer && w.index == index);

  Future<void> tapAt(WidgetTester tester, Offset point) async {
    await tester.tapAt(point);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
  }

  testWidgets('图片信息使用当前页的解析结果，空页隐藏入口', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    executor.results['4'] = const ImageReaderResult(
      image: ImageResult(url: 'https://test/4'),
      rating: StringResult(rawValue: 'safe', displayValue: '普通'),
      score: 0,
      source: StringResult(rawValue: '画廊'),
      uploadTime: StringResult(rawValue: '昨天'),
      badges: [
        TagResult(
          text: StringResult(rawValue: '精选'),
          color: '#123abc',
        ),
      ],
      tags: [
        TagResult(
          text: StringResult(rawValue: '猫'),
          category: StringResult(rawValue: 'animal', displayValue: '动物'),
        ),
      ],
      comments: [
        CommentResult(),
        CommentResult(
          username: StringResult(rawValue: '小明'),
          time: StringResult(rawValue: '今天'),
          score: StringResult(rawValue: '+2'),
          content: StringResult(rawValue: '好看'),
        ),
      ],
      envs: [],
      errors: [],
    );
    executor.results['5'] = const ImageReaderResult(
      image: ImageResult(url: 'https://test/5'),
      score: 4.5,
      envs: [],
      errors: [],
    );
    final reader = await openReader(
      tester,
      ReaderDirection.ltr,
      [],
      parsed: true,
    );
    await tapAt(tester, const Offset(180, 370));
    final button = find.byIcon(CupertinoIcons.info_circle);
    final calls = executor.calls.length;
    await tester.tap(button);
    await tester.pumpAndSettle();
    for (final label in [
      '图片信息',
      '普通',
      '0',
      '画廊',
      '昨天',
      '精选',
      '动物',
      '猫',
      '评论（1）',
      '小明',
      '今天',
      '+2',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(executor.calls, hasLength(calls));
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    reader.jumpToPage(5);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('标签'), findsNothing);
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    reader.jumpToPage(6);
    await tester.pumpAndSettle();
    expect(button, findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  for (final direction in [ReaderDirection.ltr, ReaderDirection.rtl]) {
    testWidgets('拖动预览只读直连图，取消保留正文，松手按方向跳页 $direction', (tester) async {
      final rtl = direction == ReaderDirection.rtl;
      final size = rtl ? const Size(780, 390) : const Size(390, 780);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final requests = <int>[];
      final reader = await openReader(tester, direction, requests);
      await tapAt(tester, size.center(Offset.zero));
      final slider = find.byType(CupertinoImageSlider);
      final rect = tester.getRect(slider);
      expect(rect.bottom, lessThanOrEqualTo(size.height));
      final point = Offset(rect.center.dx, rect.bottom - 15);
      final end = Offset(rect.right - 2, point.dy);
      final start = reader.currentPage;
      final before = requests.length;
      final drag = await tester.startGesture(point);
      await drag.moveBy(const Offset(50, 0));
      await tester.pump();
      await drag.moveTo(end);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final card = find.byType(ScrubPreview);
      expect(tester.widget<ScrubPreview>(card).index, rtl ? 0 : 119);
      expect(tester.getRect(card).right, lessThanOrEqualTo(size.width));
      expect(tester.getRect(card).top, greaterThanOrEqualTo(0));
      expect(reader.currentPage, start);
      expect(requests.length, before);
      await drag.cancel();
      await tester.pump();
      expect(card, findsNothing);
      expect(reader.currentPage, start);
      final next = await tester.startGesture(point);
      await next.moveBy(const Offset(-40, 0));
      await next.moveTo(Offset(rect.left + 2, point.dy));
      await tester.pump();
      expect(tester.widget<ScrubPreview>(card).index, rtl ? 119 : 0);
      await next.up();
      await tester.pumpAndSettle();
      expect(reader.currentPage, rtl ? 119 : 0);
      expect(card, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  }
  for (final direction in [
    ReaderDirection.ltr,
    ReaderDirection.rtl,
    ReaderDirection.ttbPaged,
  ]) {
    testWidgets('分页提前下载正文图，翻页复用，关闭预加载释放窗口 $direction', (tester) async {
      site.siteSettings.value = const SiteSettings(preloadCount: 3);
      final requests = <int>[];
      final reader = await openReader(
        tester,
        direction,
        [],
        parsed: true,
        readerRequests: requests,
      );
      bool loaded(int index) => repository.isLoaded(
        ImageResourceDescriptor.fromImage(
          reader.imageLoadNotifier.imageAt(index)!,
          ImageResourceVariant.reader,
        ),
        ImageResourceVariant.reader,
      );

      expect(reader.currentPage, 4);
      expect(requests, [4, 5, 6, 7]);
      for (var i = 4; i <= 7; i++) {
        expect(loaded(i), isTrue, reason: '第 ${i + 1} 张正文图应在翻页前下载完成');
      }

      reader.jumpToPage(5);
      await tester.pumpAndSettle();
      expect(reader.currentPage, 5);
      expect(requests, [4, 5, 6, 7, 8]);

      site.siteSettings.value = const SiteSettings(preloadCount: 0);
      await tester.pumpAndSettle();
      expect(loaded(5), isTrue);
      for (var i = 6; i <= 8; i++) {
        expect(loaded(i), isFalse, reason: '关闭预加载后应释放窗口外的正文图');
      }
      expect(requests, [4, 5, 6, 7, 8]);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
    });
  }

  testWidgets('条漫远跳仅预取上一张和下方窗口，点按保留倍率，拖动跨图', (tester) async {
    site.siteSettings.value = const SiteSettings(preloadCount: 3);
    final requests = <int>[];
    final reader = await openReader(tester, ReaderDirection.ttb, requests);
    requests.clear();
    reader.jumpToPage(99);
    await tester.pumpAndSettle();
    expect(requests.first, 99);
    expect(requests, unorderedEquals([98, 99, 100, 101, 102]));
    expect(tester.getTopLeft(picture(99)).dy, closeTo(0, 1));
    const focus = Offset(400, 250);
    await tester.tapAt(focus);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tapAt(focus);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(picture(99)).dy, closeTo(-250, 1));
    await tapAt(tester, const Offset(100, 440));
    expect(reader.currentPage, 100);
    expect(tester.getTopLeft(picture(100)).dx, closeTo(-400, 1));
    expect(tester.getTopLeft(picture(100)).dy, closeTo(0, 1));
    await tapAt(tester, const Offset(100, 120));
    expect(reader.currentPage, 99);
    await tester.dragFrom(const Offset(350, 420), const Offset(100, -260));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(picture(99)).dx, greaterThan(-400));
    expect(tester.getTopLeft(picture(99)).dy, lessThan(-100));
    for (var i = 0; i < 5; i++) {
      await tester.dragFrom(const Offset(350, 450), const Offset(0, -380));
      await tester.pumpAndSettle();
    }
    expect(reader.currentPage, 100);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 50));
  });

  testWidgets('条漫关闭预加载、连续远跳、双指缩放后单指继续拖动', (tester) async {
    final requests = <int>[];
    final reader = await openReader(tester, ReaderDirection.ttb, requests);
    expect(requests, [4]);
    reader.jumpToPage(100);
    reader.jumpToPage(20);
    reader.jumpToPage(78);
    await tester.pumpAndSettle();
    expect(reader.currentPage, 78);
    expect(requests.last, 78);
    expect(tester.getTopLeft(picture(78)).dy, closeTo(0, 1));
    final left = await tester.startGesture(const Offset(300, 300), pointer: 1);
    final right = await tester.startGesture(const Offset(500, 300), pointer: 2);
    for (var i = 0; i < 5; i++) {
      await left.moveBy(const Offset(-20, 0));
      await right.moveBy(const Offset(20, 0));
      await tester.pump();
    }
    final after = tester.getTopLeft(picture(78));
    expect(after.dx, lessThan(-200));
    expect(after.dy, lessThan(-150));
    await left.up();
    await right.moveBy(const Offset(0, -10));
    await tester.pump();
    expect(tester.getTopLeft(picture(78)).dy, closeTo(after.dy, 12));
    await right.moveBy(const Offset(0, -100));
    await right.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(picture(78)).dy, closeTo(after.dy - 100, 12));
    expect(reader.currentPage, 78);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 50));
  });

  testWidgets('竖向分页长图先滚动到底，再上划翻页，点按可直接翻页', (tester) async {
    final reader = await openReader(tester, ReaderDirection.ttbPaged, []);
    await tester.dragFrom(const Offset(400, 440), const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(reader.currentPage, 4);
    await tester.dragFrom(const Offset(400, 460), const Offset(0, -410));
    await tester.pumpAndSettle();
    expect(reader.currentPage, 5);
    await tapAt(tester, const Offset(400, 440));
    expect(reader.currentPage, 6);
    await tapAt(tester, const Offset(400, 130));
    expect(reader.currentPage, 5);
    await tapAt(tester, const Offset(400, 300));
    expect(reader.currentPage, 5);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 50));
  });

  Future<ReaderLoaderNotifier> loader() async {
    final pages = PagedLoader(
      source: StaticSource([
        for (var i = 0; i < 105; i++)
          GalleryItemModel(DetailPreviewItem(target: '$i')),
      ]),
    );
    await pages.loadInitial();
    final reader = ReaderLoaderNotifier(
      session: ReaderSession(
        initialSource: PagedReaderSource(
          pages,
          const EndpointRule(
            id: 'reader',
            name: 'reader',
            source: EndpointSource.script(source: 'return {};'),
            config: EndpointConfig.reader(),
          ),
          RequestContext(),
        ),
        initialIndex: 0,
        executor: executor,
        repository: repository,
      ),
      settingService: settings,
      siteSettings: site.siteSettings,
    );
    addTearDown(() async {
      reader.dispose();
      await reader.session.dispose();
    });
    return reader;
  }

  test('直连条目保留处理上下文和缓存键，缺图时不回退到请求', () async {
    const image = ImageResult(
      url: 'https://test/a.jpg',
      width: 300,
      height: 240,
      cacheKey: 'page',
      processingContext: {'id': 32},
    );
    final endpoint = executor.site.endpoint('jm-reader');
    ReaderTarget target(ImageResult? value) => ReaderTarget.fromItem(
      GalleryItemModel(DetailPreviewItem(previewImage: value)),
      endpoint,
      RequestContext(),
    );
    final resolver = ImageResolver(executor);
    final resolved = await resolver.resolve(
      target(image),
      CancellationScope(),
      refresh: true,
    );
    expect(resolved.image, same(image));
    final desc = ImageResourceDescriptor.fromImage(
      resolved.image!,
      ImageResourceVariant.reader,
    );
    expect(desc.processingContext, {'id': 32});
    expect(desc.cacheIdentity, 'page:https://test/a.jpg');
    await expectLater(
      resolver.resolve(target(null), CancellationScope()),
      throwsA(isA<SiteRuntimeException>()),
    );
    expect(executor.calls, isEmpty);
  });

  test('快速返回已取消的同一下标仍能完成，新请求不受旧结果影响', () async {
    final reader = await loader();
    final gate = executor.block = Completer<void>();
    await reader.onIndexChanged(0, true);
    await reader.onIndexChanged(2, true);
    await reader.onIndexChanged(0, false);
    gate.complete();
    await Future<void>.delayed(Duration.zero);
    expect(reader.imageAt(0)?.url, 'https://test/0');
    expect(reader.imageAt(2), isNull);
    expect(executor.calls, ['0', '0']);
  });

  test('阅读器只保留 100 个非活动解析结果，双页同时加载可见图', () async {
    final reader = await loader();
    for (var i = 0; i < 105; i++) {
      await reader.onIndexChanged(i, true);
      await Future<void>.delayed(Duration.zero);
    }
    expect(reader.inactiveCount, 100);
    expect(reader.imageAt(0), isNull);
    expect(reader.imageAt(104), isNotNull);
    settings.displayType.value = ReaderDisplayType.double;
    await reader.onIndexChanged(1, false);
    await Future<void>.delayed(Duration.zero);
    expect(reader.imageAt(0), isNotNull);
    expect(reader.imageAt(1), isNotNull);
  });

  test('保存独立持有下载任务，翻页不会取消', () async {
    final reader = await loader();
    final gate = Completer<void>();
    final started = Completer<void>();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          started.complete();
          await gate.future;
          handler.resolve(
            Response<Uint8List>(
              requestOptions: options,
              statusCode: 200,
              data: Uint8List.fromList([1, 2]),
            ),
          );
        },
      ),
    );
    await reader.onIndexChanged(0, true);
    final saving = reader.loadImage(0);
    await started.future;
    await reader.onIndexChanged(2, true);
    gate.complete();
    final saved = await saving;
    expect(saved.url, 'https://test/0');
    expect(saved.bytes, [1, 2]);
  });

  testWidgets('单页章提供两侧按钮，切章后重置进度，切换布局保留当前图片', (tester) async {
    final outline = PagedLoader<GalleryEntry>(
      source: MappedSitePageSource<DetailParserResult, GalleryEntry>(
        executor: executor,
        endpointId: 'jm-album',
        itemsOf: (data, ctx) => GalleryPageModel(data, ctx).groups,
      ),
    );
    await outline.loadInitial();
    addTearDown(outline.dispose);
    final session = await ReaderSessionFactory(executor, repository)
        .openChapter(
          parent: outline,
          chapter: executor.site.endpoint('jm-chapter'),
          context: RequestContext(),
          index: 1,
        );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(DioException(requestOptions: options));
        },
      ),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<SettingService>.value(value: settings),
          Provider<SiteService>.value(value: site),
        ],
        child: CupertinoApp(home: ImageReader(session: session)),
      ),
    );
    await tester.pump();
    expect(find.text('上一章'), findsOneWidget);
    expect(find.text('下一章'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('重试'), findsWidgets);
    await tester.tapAt(const Offset(400, 140));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('下一章'));
    await tester.pump();
    await tester.pump();
    expect(find.text('1 / 2'), findsOneWidget);
    expect(executor.calls, ['null', 'b', 'c']);
    expect(find.text('下一章'), findsNothing);
    await tester.tapAt(const Offset(80, 260));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    await tester.pump();
    expect(find.text('2 / 2'), findsOneWidget);
    settings.displayType.value = ReaderDisplayType.double;
    await tester.pump();
    await tester.pump();
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('上一章'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 50));
    settings.readerDirectory.value = ReaderDirection.ttb;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('下一章'), findsNothing);
    expect(find.text('2 / 2'), findsOneWidget);
    settings.readerDirectory.value = ReaderDirection.ltr;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('2 / 2'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 50));
  });
}
