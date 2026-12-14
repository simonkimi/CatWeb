import 'dart:async';

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/resource_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/models/subpage_models.dart';
import 'package:catweb/data/site_runtime/request_resolver.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/network/runtime/site_session.dart';
import 'package:catweb/ui/pages/view_page/image/controller/reader_load_notifier.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _fragment = DocumentFragment(
  format: DocumentFormat.json,
  content: '{"part":1,"meta":{"token":"secret"}}',
);

const _endpoint = EndpointRule(
  id: 'reader',
  name: 'Reader',
  source: EndpointSource.fetch(
    parserId: 'parser',
    main: PageRequestRule(
      format: DocumentFormat.json,
      request: RequestRule(
        method: RequestMethod.get,
        url: r'/post${_p?parent:part}',
        headers: {
          'X-Token': r'${?parent:meta.token}',
          'X-IdCode': r'${?idcode}',
        },
      ),
    ),
  ),
  config: EndpointConfig.reader(),
);

const _definition = SiteDefinition(
  schemaVersion: SiteDefinition.currentSchemaVersion,
  meta: SiteMeta(id: 'test', name: 'Test', baseUrl: 'https://example.com/'),
  endpoints: [_endpoint],
  parsers: [
    ParserRule(
      id: 'parser',
      name: 'Parser',
      kind: EndpointKind.reader,
      config: ParserConfig(),
    ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parent snapshots are deeply immutable and survive context patches', () {
    final original = RequestContext({'id': 'source'}, _fragment);
    final patched = original.apply({'id': 'destination'});
    expect(patched.parent, original.parent);
    expect(patched.variables, {'id': 'destination'});
    expect(original.variables, {'id': 'source'});
    expect(patched.parentData, same(_fragment));
    expect(() => patched.parent['part'] = 2, throwsUnsupportedError);
    final nested = patched.parent['meta']! as Map<String, Object?>;
    expect(() => nested['token'] = 'changed', throwsUnsupportedError);
    expect(patched.variables.containsKey('parent'), isFalse);
  });

  test(
    'replacing or clearing parent data never inherits the previous object',
    () {
      final original = RequestContext({}, _fragment);
      final next = original.withParentData(
        const DocumentFragment(
          format: DocumentFormat.json,
          content: '{"part":2}',
        ),
      );
      expect(next.parent, {'part': 2});
      expect(original.parent['part'], 1);
      expect(next.withParentData(null).parent, isEmpty);
      expect(
        const RequestResolver().resolveText(
          r'${parent:meta.token??absent}',
          next.variables,
          parent: next.parent,
        ),
        'absent',
      );
    },
  );

  test(
    'non-JSON fragments and JSON scalars do not expose object properties',
    () {
      for (final fragment in [
        const DocumentFragment(
          format: DocumentFormat.html,
          content: '<p>one</p>',
        ),
        const DocumentFragment(format: DocumentFormat.xml, content: '<Post/>'),
        for (final json in ['[]', 'null', '1', 'false', '"text"'])
          DocumentFragment(format: DocumentFormat.json, content: json),
      ]) {
        expect(RequestContext({}, fragment).parent, isEmpty);
      }
    },
  );

  test('invalid JSON parent reports a runtime error when read', () {
    final context = RequestContext(
      {},
      const DocumentFragment(format: DocumentFormat.json, content: '{invalid'),
    );
    expect(() => context.parent, throwsA(isA<SiteRuntimeException>()));
  });

  test(
    'executor renders parent properties without adding them to the environment',
    () async {
      final transport = _Transport();
      final parser = _Parser();
      final environment = InMemoryEnvironmentStore({'js:global': 'kept'});
      final executor = DefaultSiteExecutor(
        site: const SiteCompiler().compile(_definition),
        transport: transport,
        parser: parser,
        environment: environment,
      );
      final result = await executor.execute<ImageReaderResult>(
        SiteOperation(
          endpointId: 'reader',
          context: RequestContext({'local': 'kept'}, _fragment),
          inputs: {'idCode': null},
        ),
        CancellationScope(),
      );
      expect(transport.requests.single.uri.path, '/post_p1');
      expect(transport.requests.single.headers, {'X-Token': 'secret'});
      expect(parser.runtimes.single!.local, isEmpty);
      expect(parser.runtimes.single!.overrides, {
        'local': 'kept',
        'idcode': null,
      });
      expect(environment.current, {'js:global': 'kept'});
      expect(result.context.parent['part'], 1);
    },
  );

  test(
    'case-insensitive variable merging preserves context and input precedence',
    () async {
      final transport = _Transport();
      final parser = _Parser();
      final executor = DefaultSiteExecutor(
        site: const SiteCompiler().compile(_definition),
        transport: transport,
        parser: parser,
        environment: InMemoryEnvironmentStore({'js:idcode': 'global'}),
      );
      final context = RequestContext({'IDCODE': 'local'});
      for (final inputs in <Map<String, Object?>>[
        {},
        {'idcode': 'input'},
        {'idCode': null},
      ]) {
        await executor.execute<ImageReaderResult>(
          SiteOperation(endpointId: 'reader', context: context, inputs: inputs),
          CancellationScope(),
        );
      }
      expect(transport.requests[0].headers['X-IdCode'], 'local');
      expect(transport.requests[1].headers['X-IdCode'], 'input');
      expect(transport.requests[2].headers.containsKey('X-IdCode'), isFalse);
      expect(parser.runtimes[1]!.local, isEmpty);
      expect(parser.runtimes[1]!.overrides, {'idcode': 'input'});
    },
  );

  test('reader updates parent data, permits missing idCode and resolves lowercase idcode', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingService(await SharedPreferences.getInstance());
    final siteSettings = ValueNotifier(const SiteSettings(preloadCount: 0));
    final requests = <RequestOptions>[];
    final documentDio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            handler.resolve(
              Response<List<int>>(
                requestOptions: options,
                statusCode: 200,
                data: [123, 125],
              ),
            );
          },
        ),
      );
    final session = SiteSession(
      definition: _definition,
      parser: _Parser(),
      environment: InMemoryEnvironmentStore(),
      documentDio: documentDio,
      imageDio: Dio(),
      documentCacheOptions: CacheOptions(store: MemCacheStore()),
      imageCacheOptions: CacheOptions(store: MemCacheStore()),
      imageConcurrency: 1,
    );
    final info = _ReaderInfo(session.images, [
      ListItemModel(const ListParserResultItem(parentData: _fragment)),
      ListItemModel(
        const ListParserResultItem(
          idCode: 'SecondItem',
          parentData: DocumentFragment(
            format: DocumentFormat.json,
            content: '{"part":2}',
          ),
        ),
      ),
    ]);
    final reader = ReaderLoaderNotifier(
      readerInfo: info,
      endpoint: _endpoint,
      requestContext: RequestContext({'inherited': 'kept'}, _fragment),
      session: session,
      settingService: settings,
      siteSettings: siteSettings,
    );
    addTearDown(() async {
      reader.dispose();
      info.dispose();
      siteSettings.dispose();
      settings.dispose();
      await session.dispose();
    });

    for (var index = 0; index < 2; index++) {
      final complete = Completer<void>();
      void onState() {
        if (reader.stateAt(index) case ResourceFailure(:final failure)) {
          if (!complete.isCompleted) complete.completeError(failure.error);
        } else if (reader.imageAt(index) != null && !complete.isCompleted) {
          complete.complete();
        }
      }

      reader.addListener(onState);
      try {
        await reader.onIndexChanged(index, true);
        await complete.future.timeout(const Duration(seconds: 5));
      } finally {
        reader.removeListener(onState);
      }
    }
    expect(requests.map((request) => request.uri.path), [
      '/post_p1',
      '/post_p2',
    ]);
    expect(requests.first.headers['X-Token'], 'secret');
    expect(requests.last.headers.containsKey('X-Token'), isFalse);
    expect(requests.first.headers.containsKey('X-IdCode'), isFalse);
    expect(requests.last.headers['X-IdCode'], 'SecondItem');
  });
}

final class _Transport implements HttpTransport {
  final requests = <ResolvedRequest>[];

  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) async {
    requests.add(request);
    return RawResponse(statusCode: 200, body: Uint8List(0));
  }
}

final class _Parser implements ParserEngine {
  final runtimes = <ParserRuntimeContext?>[];

  @override
  Future<ParsedPayload<T>> parse<T>(
    ParseJob<T> job,
    CancellationScope cancellation,
  ) async {
    runtimes.add(job.runtime);
    return ParsedPayload(
      data: const ImageReaderResult(
        image: ImageResult(url: 'https://example.com/image.jpg'),
        envs: [],
        errors: [],
      ) as T,
      isLast: true,
    );
  }

  @override
  Future<ParsedPayload<T>> runPage<T>(
    PageScriptJob<T> job,
    CancellationScope cancellation,
  ) {
    throw UnimplementedError();
  }
}

final class _ReaderInfo extends ChangeNotifier
    implements ReaderInfo<ListItemModel> {
  _ReaderInfo(this.previewRepository, this.items);

  final List<ListItemModel> items;

  @override
  final ImageRepository previewRepository;
  @override
  ListItemModel? itemAt(int index) => items[index];
  @override
  int get itemCount => items.length;
  @override
  int get loadedCount => items.length;
  @override
  bool get hasNext => false;
  @override
  bool get hasFailure => false;
  @override
  int? get startReadIndex => 0;
  @override
  Future<void> loadIndexModel(int index) async {}
  @override
  Future<int> loadBeforeStart() async => 0;
  @override
  String? chapterTitleAt(int index) => null;
  @override
  List<ReaderChapter> get chapters => const [];
  @override
  Future<int> openChapter(int index) async => 0;
}
