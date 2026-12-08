import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:catweb/data/cache/site_cache.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/site_render_model.dart';
import 'package:catweb/data/repositories/site_repository.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/network/runtime/site_runtime_factory.dart';
import 'package:catweb/ui/pages/view_page/list/search_list.dart';
import 'package:catweb/ui/pages/view_page/list/search_list_notifier.dart';
import 'package:catweb/ui/pages/view_page/viewer_provider.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late AppDataBase database;
  late SiteCache cache;
  late _ControlledParser parser;
  late SiteRenderConfigModel website;
  const list = EndpointRule(
    id: 'list',
    name: 'List',
    source: EndpointSource.fetch(
      parserId: 'list-parser',
      request: RequestRule(method: RequestMethod.get, url: '/'),
    ),
    config: EndpointConfig.list(
      pagination: PaginationRule.none(),
      autocomplete: 'suggest',
    ),
  );
  const definition = SiteDefinition(
    schemaVersion: SiteDefinition.currentSchemaVersion,
    meta: SiteMeta(id: 'site', name: 'Site', baseUrl: 'https://example.com'),
    parsers: [
      ParserRule(id: 'list-parser', kind: EndpointKind.list),
      ParserRule(id: 'suggest-parser', kind: EndpointKind.autocomplete),
    ],
    endpoints: [
      list,
      EndpointRule(
        id: 'suggest',
        name: 'Suggest',
        source: EndpointSource.fetch(
          parserId: 'suggest-parser',
          request: RequestRule(method: RequestMethod.get, url: '/suggest'),
        ),
        config: EndpointConfig.autocomplete(),
      ),
    ],
  );

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('catweb_search_');
    database = AppDataBase.forTesting(NativeDatabase.memory());
    cache = SiteCache(directory: directory.path);
    await cache.getSize();
    parser = _ControlledParser();
  });
  tearDown(() async {
    for (final call in parser.calls) {
      if (!call.result.isCompleted) call.complete('cleanup');
    }
    await website.dispose();
    await cache.dispose();
    await database.close();
    await directory.delete(recursive: true);
  });

  testWidgets(
    'search focus triggers suggestions, cancels stale input and fills completion',
    (tester) async {
      Future<void> flush() async {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump();
      }

      website = SiteRenderConfigModel(
        definition: definition,
        dbEntity: WebTableData(
          id: 1,
          uuid: 'site',
          blueprint: jsonEncode(definition.toJson()),
          env: '{}',
          favicon: Uint8List(0),
          lastOpen: 0,
          settings: '{}',
          loginCookies: '',
        ),
        repository: SiteRepository(
          webDao: database.webDao,
          cookieJarDao: database.cookieJarDao,
        ),
        runtimeFactory: SiteRuntimeFactory(
          cacheForSite: (_) => cache,
          imageConcurrency: () => 1,
          cookieJarDao: database.cookieJarDao,
        ),
        parserEngine: parser,
      );
      website.session.documentDio.interceptors.insert(
        0,
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: utf8.encode('<li>cat</li>'),
              ),
            );
          },
        ),
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider.value(value: PageConfigProvider(endpoint: list)),
            Provider.value(value: ViewerConfigProvider(website: website)),
          ],
          child: CupertinoApp(
            locale: const Locale('zh'),
            localizationsDelegates: I.localizationsDelegates,
            supportedLocales: I.supportedLocales,
            home: const SearchPage(),
          ),
        ),
      );
      final input = find.byType(CupertinoTextField);
      final notifier = tester.element(input).read<SearchNotifier>();
      expect(
        tester.widget<CupertinoTextField>(input).focusNode,
        same(notifier.focusNode),
      );
      await tester.tap(input);
      await tester.enterText(input, 'cat');
      await tester.pump(const Duration(milliseconds: 301));
      await flush();
      expect(parser.calls, hasLength(1));
      expect(parser.calls[0].keyword, 'cat');

      await tester.enterText(input, 'dog');
      expect(parser.calls[0].cancellation.isCancelled, isTrue);
      parser.calls[0].complete('stale');
      await flush();
      expect(notifier.suggestions, isEmpty);
      await tester.pump(const Duration(milliseconds: 301));
      await flush();
      expect(parser.calls, hasLength(2));
      parser.calls[1].complete('dog');
      await flush();
      expect(find.text('dog suggestion'), findsOneWidget);
      await tester.tap(find.text('dog suggestion'));
      await flush();
      expect(notifier.textController.text, 'dog:');
      expect(notifier.textController.selection.baseOffset, 4);

      await tester.enterText(input, 'next');
      await tester.pump(const Duration(milliseconds: 301));
      await flush();
      expect(parser.calls, hasLength(3));
      await tester.enterText(input, '');
      expect(parser.calls[2].cancellation.isCancelled, isTrue);
      parser.calls[2].complete('ignored');
      await flush();
      expect(notifier.suggestions, isEmpty);
      expect(notifier.isLoading, isFalse);
      await tester.pumpWidget(const SizedBox());
    },
  );
}

class _Call {
  _Call(this.keyword, this.cancellation);
  final String keyword;
  final CancellationScope cancellation;
  final result = Completer<ParsedPayload<AutoCompleteResult>>();

  void complete(String title) => result.complete(
    ParsedPayload(
      data: AutoCompleteResult(
        items: [
          AutoCompleteResultItem(
            title: '$title suggestion',
            complete: '$title:',
          ),
        ],
        envs: [],
        errors: [],
      ),
      itemCount: 1,
      isLast: true,
    ),
  );
}

class _ControlledParser implements ParserEngine {
  final calls = <_Call>[];

  @override
  Future<ParsedPayload<T>> parse<T>(
    ParseJob<T> job,
    CancellationScope cancellation,
  ) async {
    final call = _Call(
      job.runtime!.overrides['search'] as String,
      cancellation,
    );
    calls.add(call);
    return await call.result.future as ParsedPayload<T>;
  }

  @override
  Future<ParsedPayload<T>> runPage<T>(
    PageScriptJob<T> job,
    CancellationScope cancellation,
  ) => throw UnimplementedError();
}
