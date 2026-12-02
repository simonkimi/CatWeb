import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/controller/global.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/models/ffi/result/result.dart' as model;
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/data/translation/site_translation_parser.dart';
import 'package:catweb/data/translation/site_translation_service.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/network/runtime/site_runtime_factory.dart';
import 'package:catweb/src/rust/api/translation.dart';
import 'package:catweb/ui/pages/rules_add_guide/site_translation_section.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../support/native_library.dart';

void main() {
  setUpAll(initializeNativeLibrary);

  late Directory directory;
  late SiteTranslationService translations;
  late List<String> errors;

  Stream<List<int>> fixture([String name = 'one']) =>
      File('test/fixtures/translation/$name.json').openRead();

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('catweb_translation_');
    errors = [];
    translations = SiteTranslationService(
      directory: p.join(directory.path, 'site_translations'),
      onError: errors.add,
    );
  });

  tearDown(() async {
    await translations.dispose();
    await directory.delete(recursive: true);
  });

  test(
    'copies, counts, isolates, restores and removes site dictionaries',
    () async {
      expect(await translations.info('site-a'), isNull);
      await translations.importDictionary('site-a', fixture());
      await translations.importDictionary('site-b', fixture('two'));
      expect((await translations.info('site-a'))!.entryCount, 5);
      expect((await translations.info('site-b'))!.entryCount, 2);
      await expectLater(
        translations.importDictionary('site-a', fixture('two')),
        throwsStateError,
      );
      await translations.dispose();
      translations = SiteTranslationService(directory: translations.directory);
      expect((await translations.info('site-a'))!.entryCount, 5);
      expect((await translations.info('site-b'))!.entryCount, 2);
      await translations.remove('site-a');
      expect(await translations.info('site-a'), isNull);
      expect(
        Directory(p.join(translations.directory, 'site-a')).existsSync(),
        isFalse,
      );
      expect((await translations.info('site-b'))!.entryCount, 2);
      await translations.importDictionary('site-a', fixture('two'));
      expect((await translations.info('site-a'))!.entryCount, 2);
    },
  );

  test('rejects corrupt imports and cleans up partial streams', () async {
    await expectLater(
      translations.importDictionary(
        'site-a',
        Stream.value(utf8.encode('not JSON')),
      ),
      throwsA(anything),
    );
    expect(await translations.info('site-a'), isNull);
    await expectLater(
      translations.importDictionary(
        'site-a',
        Stream.error(const FileSystemException('read failed')),
      ),
      throwsA(isA<FileSystemException>()),
    );
    expect(await translations.info('site-a'), isNull);
    expect(
      File(p.join(translations.directory, 'site-a', 'import.json')).existsSync(),
      isFalse,
    );
    await translations.importDictionary('site-a', fixture());
    expect((await translations.info('site-a'))!.entryCount, 5);
  });

  test(
    'keeps a removed dictionary alive until pending native users finish',
    () async {
      await translations.importDictionary('site-a', fixture());
      final acquired = Completer<void>();
      final finish = Completer<void>();
      final parsing = translations.withDictionary('site-a', (dictionary) async {
        acquired.complete();
        await finish.future;
        expect(dictionary!.isDisposed, isFalse);
        expect(
          await translationDictionaryEntryCount(dictionary: dictionary),
          5,
        );
      });
      await acquired.future;
      var removed = false;
      final removing = translations
          .remove('site-a')
          .then((_) => removed = true);
      await Future<void>.delayed(Duration.zero);
      expect(removed, isFalse);
      finish.complete();
      await parsing;
      await removing;
      expect(await translations.info('site-a'), isNull);
      await translations.withDictionary('site-a', (dictionary) async {
        expect(dictionary, isNull);
      });
    },
  );

  test(
    'releases failed parses and falls back for damaged saved bindings',
    () async {
      await translations.importDictionary('site-a', fixture());
      await expectLater(
        translations.withDictionary<void>(
          'site-a',
          (_) async => throw StateError('parse failed'),
        ),
        throwsStateError,
      );
      await translations.dispose();
      final path = translations.directory;
      await File(p.join(path, 'site-a', 'dictionary.json'))
          .writeAsString('corrupt');
      translations = SiteTranslationService(
        directory: path,
        onError: errors.add,
      );
      expect((await translations.info('site-a'))!.error, contains('无法读取词典'));
      for (var i = 0; i < 2; i++) {
        await translations.withDictionary('site-a', (dictionary) async {
          expect(dictionary, isNull);
        });
      }
      expect(errors, hasLength(1));
      await translations.remove('site-a');
      await translations.importDictionary('site-a', fixture());
      await translations.dispose();
      await File(p.join(path, 'site-a', 'dictionary.json')).delete();
      translations = SiteTranslationService(directory: path);
      expect((await translations.info('site-a'))!.error, isNotNull);
      await translations.remove('site-a');
      expect(await translations.info('site-a'), isNull);
    },
  );

  test(
    'all parser kinds use current binding without changing raw values',
    () async {
      for (final kind in [
        EndpointKind.list,
        EndpointKind.gallery,
        EndpointKind.reader,
      ]) {
        final parser = SiteTranslationParser(
          uuid: kind.name,
          translations: translations,
          parser: const RustParserEngine(),
        );
        Future<model.StringResult> parse() async {
          final result = await parser.parse<Object>(
            ParseJob(
              endpoint: EndpointRule(
                id: 'page',
                kind: kind,
                name: 'Page',
                parserId: 'html',
                request: const RequestRule(method: RequestMethod.get, url: '/'),
                pagination: const PaginationRule.none(),
              ),
              parser: ParserRule(id: 'html', kind: kind, config: _config),
              response: RawResponse(statusCode: 200, body: utf8.encode(_html)),
            ),
            CancellationScope(),
          );
          return switch (result.data) {
            model.ListParserResult(:final items) =>
              items!.single.tags!.single.text!,
            model.DetailParserResult(:final tags) => tags!.single.text!,
            model.ImageReaderResult(:final tags) => tags!.single.text!,
            _ => throw StateError('Unexpected parser result'),
          };
        }

        expect((await parse()).display(), 'group');
        await translations.importDictionary(kind.name, fixture());
        final translated = await parse();
        expect(translated.rawValue, 'group');
        expect(translated.display(), '社团');
        await translations.remove(kind.name);
        expect((await parse()).display(), 'group');
      }
    },
  );

  test(
    'runtime factory injects the UUID binding and cache clearing preserves it',
    () async {
      final priorOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = priorOverrides);
      final global = await GlobalService().init(
        documentDirectory: directory.path,
      );
      final database = AppDataBase.forTesting(NativeDatabase.memory());
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        request.response.write(_html);
        await request.response.close();
      });
      final definition = SiteDefinition(
        schemaVersion: 2,
        id: 'same-rule-id',
        name: 'Test',
        baseUrl: 'http://127.0.0.1:${server.port}',
        parsers: const [
          ParserRule(id: 'html', kind: EndpointKind.list, config: _config),
        ],
        endpoints: const [
          EndpointRule(
            id: 'page',
            kind: EndpointKind.list,
            name: 'Page',
            parserId: 'html',
            request: RequestRule(method: RequestMethod.get, url: '/'),
            pagination: PaginationRule.none(),
          ),
        ],
      );
      final factory = SiteRuntimeFactory(
        cacheForSite: global.cacheForSite,
        imageConcurrency: () => 1,
        cookieJarDao: database.cookieJarDao,
        translations: global.translations,
      );
      final sessions = [
        for (var i = 0; i < 2; i++)
          factory.create(
            definition: definition,
            entity: WebTableData(
              id: i + 1,
              uuid: 'site-$i',
              blueprint: jsonEncode(definition.toJson()),
              env: '{}',
              favicon: Uint8List(0),
              lastOpen: 0,
              settings: '{}',
              loginCookies: '',
            ),
            parser: const RustParserEngine(),
            environment: InMemoryEnvironmentStore(),
          ),
      ];
      try {
        await global.translations.importDictionary('site-0', fixture());
        await global.translations.importDictionary('site-1', fixture('two'));
        await global.clearCache('site-0');
        final results = [
          for (final session in sessions)
            await session.execute<model.ListParserResult>(
              SiteOperation(endpointId: 'page'),
              CancellationScope(),
            ),
        ];
        expect(
          results[0].data.items!.single.tags!.single.text!.display(),
          '社团',
        );
        expect(
          results[1].data.items!.single.tags!.single.text!.display(),
          '另一个社团',
        );
        await global.translations.remove('site-0');
        final raw = await sessions.first.execute<model.ListParserResult>(
          SiteOperation(endpointId: 'page'),
          CancellationScope(),
        );
        expect(raw.data.items!.single.tags!.single.text!.display(), 'group');
      } finally {
        for (final session in sessions) {
          await session.dispose();
        }
        await global.dispose();
        await database.close();
        await server.close(force: true);
      }
    },
  );

  testWidgets(
    'shows import or count and remove, supports cancellation and errors',
    (tester) async {
      final priorPicker = FilePickerPlatform.instance;
      final picker = _JsonPicker();
      FilePickerPlatform.instance = picker;
      addTearDown(() => FilePickerPlatform.instance = priorPicker);
      var changes = 0;
      var busy = false;
      await tester.pumpWidget(
        CupertinoApp(
          locale: const Locale('zh'),
          localizationsDelegates: I.localizationsDelegates,
          supportedLocales: I.supportedLocales,
          builder: BotToastInit(),
          navigatorObservers: [BotToastNavigatorObserver()],
          home: CupertinoPageScaffold(
            child: ListView(
              children: [
                SiteTranslationSection(
                  uuid: 'site-a',
                  translations: translations,
                  onChanged: () => changes++,
                  onBusyChanged: (value) => busy = value,
                ),
              ],
            ),
          ),
        ),
      );

      Future<void> settleStorage() async {
        // The import holds its lock across real file and native calls. Pump
        // between those turns so the test zone can resume them.
        for (var i = 0; i < 30; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 5)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      Future<void> tap(String text) async {
        await tester.tap(find.text(text).last);
        await settleStorage();
      }

      await settleStorage();
      expect(find.text('导入 JSON'), findsOneWidget);
      await tap('导入 JSON'); // Cancelled picker.
      expect(changes, 0);
      expect(busy, isFalse);
      picker.file = _JsonFile(Uint8List.fromList(utf8.encode('bad')));
      await tap('导入 JSON');
      expect(changes, 0);
      expect(find.text('导入 JSON'), findsOneWidget);
      picker.file = _JsonFile(
        await tester.runAsync(
              () => File('test/fixtures/translation/one.json').readAsBytes(),
            ) ??
            Uint8List(0),
      );
      await tap('导入 JSON');
      await settleStorage();
      expect(picker.extensions, ['json']);
      expect(find.text('词典条目：5'), findsOneWidget);
      expect(find.text('导入 JSON'), findsNothing);
      expect(changes, 1);
      await tap('移除');
      await tap('取消');
      expect(find.text('词典条目：5'), findsOneWidget);
      expect(changes, 1);
      await tap('移除');
      await tap('移除');
      await settleStorage();
      expect(find.text('导入 JSON'), findsOneWidget);
      expect(find.text('词典条目：5'), findsNothing);
      expect(changes, 2);
      expect(busy, isFalse);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

const _html =
    '<article><span class="lang">english</span><b>group</b><img src="https://example.test/image.jpg"></article>';
const _config = ParserConfig(
  selectors: {
    'item': SelectorRule(selector: 'article'),
    'language': SelectorRule(selector: '.lang', enableTranslate: true),
    'tag': SelectorRule(selector: 'b'),
    'tag.text': SelectorRule(
      queryType: SelectorQueryType.self,
      enableTranslate: true,
      translateKey: r'group:${0}',
    ),
    'image.url': SelectorRule(
      selector: 'img',
      function: SelectorFunctionType.attribute,
      parameter: 'src',
    ),
  },
);

class _JsonPicker extends FilePickerPlatform {
  PlatformFile? file;
  List<String>? extensions;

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
  }) async {
    extensions = allowedExtensions;
    return file;
  }
}

final class _JsonFile extends PlatformFile {
  _JsonFile(this.bytes);
  final Uint8List bytes;

  @override
  String get name => 'test.json';
  @override
  Future<Uint8List> readAsBytes() async => bytes;
  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(bytes);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
