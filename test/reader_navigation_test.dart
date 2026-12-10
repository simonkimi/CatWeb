import 'dart:convert';
import 'dart:typed_data';

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/resource_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/image_with_preview.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/safebooru_definition.dart';
import 'package:catweb/network/runtime/site_session.dart';
import 'package:catweb/ui/pages/view_page/image/controller/image_read_notifier.dart';
import 'package:catweb/ui/pages/view_page/image/controller/reader_load_notifier.dart';
import 'package:catweb/ui/pages/view_page/image/image_viewer.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Item implements ImageWithPreviewModel {
  Item(this.idCode);
  @override
  final String idCode;
  @override
  DocumentFragment get parentData => DocumentFragment(
    format: DocumentFormat.json,
    content: jsonEncode({'id': idCode}),
  );
  @override
  ImageResult? get previewImage => null;
}

class Items extends ChangeNotifier implements ReaderInfo<Item> {
  Items({required this.previewRepository, this.startReadIndex = 7});
  @override
  final ImageRepository previewRepository;
  @override
  final int startReadIndex;
  int count = 10;
  final ensured = <int>[];
  @override
  Item? itemAt(int index) =>
      index >= 0 && index < count ? Item('$index') : null;
  @override
  int get itemCount => count;
  @override
  int get loadedCount => count;
  @override
  bool hasNext = false;
  @override
  bool get hasFailure => false;
  @override
  Future<void> loadIndexModel(int index) async {
    ensured.add(index);
    count += 5;
    hasNext = false;
    notifyListeners();
  }
}

class EmptyReaderParser implements ParserEngine {
  final ids = <String>[];
  @override
  Future<ParsedPayload<T>> parse<T>(
    ParseJob<T> job,
    CancellationScope cancellation,
  ) async {
    ids.add(job.runtime!.overrides['idCode'].toString());
    return ParsedPayload<T>(
      data: const ImageReaderResult(envs: [], errors: []) as T,
      isLast: true,
    );
  }

  @override
  Future<ParsedPayload<T>> runPage<T>(
    PageScriptJob<T> job,
    CancellationScope cancellation,
  ) => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SettingService settings;
  late SiteSession session;
  late EmptyReaderParser parser;
  late ValueNotifier<SiteSettings> overrides;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingService(await SharedPreferences.getInstance());
    parser = EmptyReaderParser();
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: Uint8List.fromList(utf8.encode('[]')),
            ),
          );
        },
      ),
    );
    session = SiteSession(
      definition: buildSafebooruDefinition('safe'),
      parser: parser,
      environment: InMemoryEnvironmentStore(),
      documentDio: dio,
      imageDio: Dio(),
      documentCacheOptions: CacheOptions(store: MemCacheStore()),
      imageCacheOptions: CacheOptions(store: MemCacheStore()),
      imageConcurrency: 1,
    );
    overrides = ValueNotifier(const SiteSettings(preloadCount: 0));
  });

  tearDown(() async {
    await session.dispose();
    overrides.dispose();
    settings.dispose();
  });

  ReaderLoaderNotifier loader(Items info) => ReaderLoaderNotifier(
    readerInfo: info,
    endpoint: session.site.endpoint('safebooru-reader'),
    requestContext: RequestContext(),
    session: session,
    settingService: settings,
    siteSettings: overrides,
  );

  testWidgets(
    'clicked item initializes page controller, counter and preload in all display modes',
    (tester) async {
      for (final direction in ReaderDirection.values) {
        for (final display in ReaderDisplayType.values) {
          settings.readerDirectory.value = direction;
          settings.displayType.value = display;
          final info = Items(previewRepository: session.images);
          final images = loader(info);
          final reader = ReaderNotifier(
            imageLoadNotifier: images,
            settingService: settings,
            siteSettings: overrides,
          );
          final vertical = direction == ReaderDirection.ttb;
          final expectedImage = vertical || display != ReaderDisplayType.double
              ? 7
              : 6;
          final expectedDisplay =
              vertical || display == ReaderDisplayType.single
              ? 7
              : display == ReaderDisplayType.double
              ? 3
              : 4;
          expect(reader.currentPage, expectedImage);
          expect(reader.pageController.initialPage, expectedDisplay);
          await tester.pumpAndSettle();
          expect(images.currentIndex, expectedImage);
          await tester.pumpWidget(const SizedBox());
          reader.dispose();
          images.dispose();
          info.dispose();
          await tester.pumpAndSettle();
        }
      }
    },
  );

  testWidgets(
    'double page next and previous buttons advance one displayed spread',
    (tester) async {
      settings.readerDirectory.value = ReaderDirection.ltr;
      settings.displayType.value = ReaderDisplayType.double;
      final info = Items(previewRepository: session.images);
      final images = loader(info);
      final reader = ReaderNotifier(
        imageLoadNotifier: images,
        settingService: settings,
        siteSettings: overrides,
      );
      await tester.pumpWidget(
        CupertinoApp(
          home: SizedBox(
            height: 100,
            child: PageView.builder(
              controller: reader.pageController,
              onPageChanged: reader.onPageIndexChanged,
              itemCount: reader.displayPageCount,
              itemBuilder: (_, index) => Text('$index'),
            ),
          ),
        ),
      );
      reader.toNextPage();
      await tester.pumpAndSettle();
      expect(reader.currentPage, 8);
      reader.toPreviousPage();
      await tester.pumpAndSettle();
      expect(reader.currentPage, 6);
      await tester.pumpWidget(const SizedBox());
      reader.dispose();
      images.dispose();
      info.dispose();
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'near the end the reader appends to the same source and renders empty images without fetching a URL',
    (tester) async {
      final info = Items(previewRepository: session.images)..hasNext = true;
      final images = loader(info);
      await images.onIndexChanged(9, true);
      await tester.pumpAndSettle();
      expect(info.ensured, [10]);
      expect(info.itemCount, 15);
      expect(images.stateAt(9), isA<ResourceSuccess<ImageResult>>());
      expect(images.imageAt(9)!.url, isNull);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: images,
          child: const CupertinoApp(home: ImageViewer(index: 9)),
        ),
      );
      expect(find.text('暂无图片'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      images.dispose();
      info.dispose();
      await tester.pumpAndSettle();
    },
  );
}
