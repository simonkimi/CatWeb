import 'dart:async';
import 'dart:typed_data';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/subpage_models.dart';
import 'package:catweb/data/site_runtime/persistent_environment_store.dart';
import 'package:catweb/data/site_runtime/request_resolver.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/data/site_runtime/site_page_source.dart';
import 'package:catweb/data/site_runtime/site_variable_store.dart';
import 'package:flutter_test/flutter_test.dart';

const _endpoint = EndpointRule(
  id: 'list',
  name: 'List',
  source: EndpointSource.fetch(
    parserId: 'parser',
    main: PageRequestRule(
      format: DocumentFormat.json,
      request: RequestRule(
        method: RequestMethod.get,
        url: r'/${idCode!}',
        query: {'q': r'${?search}'},
      ),
    ),
  ),
  config: EndpointConfig.list(
    pagination: PaginationRule.continuation(
      target: ContinuationTarget.variable,
      variable: 'cursor',
    ),
  ),
);

SiteDefinition _definition([EndpointRule endpoint = _endpoint]) =>
    SiteDefinition(
      schemaVersion: SiteDefinition.currentSchemaVersion,
      meta: const SiteMeta(
        id: 'test',
        name: 'Test',
        baseUrl: 'https://example.com/',
      ),
      endpoints: [endpoint],
      parsers: const [
        ParserRule(
          id: 'parser',
          name: 'Parser',
          kind: EndpointKind.list,
          config: ParserConfig(),
        ),
      ],
    );

void main() {
  test('refresh, zero index, jumps and numeric cursors select the appropriate sources', () async {
    const shared = AdditionalRequestRule(
      format: DocumentFormat.json,
      request: RequestRule(method: RequestMethod.get, url: r'/extra/${page!}'),
    );
    final endpoint = _endpoint.copyWith(
      config: const EndpointConfig.list(
        pagination: PaginationRule.fixed(variable: 'page', initial: 1, step: 1),
      ),
      source: (_endpoint.source as FetchEndpointSource).copyWith(
        additional: {
          'always': shared,
          'first': shared.copyWith(
            isRequired: true,
            timing: RequestTiming.firstPageOnly,
          ),
        },
      ),
    );
    for (final (page, number) in <(PageRequest?, int)>[
      (null, 1),
      (const PageRequest.initial(), 1),
      (PageRequest.index(0), 1),
      (PageRequest.index(3), 4),
      (const NextPageRequest(NumberPageCursor(6)), 6),
    ]) {
      final transport = _Transport();
      final parser = _PageParser();
      final executor = DefaultSiteExecutor(
        site: const SiteCompiler().compile(_definition(endpoint)),
        transport: transport,
        parser: parser,
        environment: InMemoryEnvironmentStore(),
      );
      await executor.execute(
        SiteOperation<ListParserResult>(
          endpointId: 'list',
          inputs: {'idCode': '42'},
          cacheDirective: CacheDirective.refresh,
          pageRequest: page,
          knownPageCount: 10,
          knownTotalCount: 10,
          knownCountPerPage: 1,
        ),
        CancellationScope(),
      );
      expect(transport.requests.map((r) => r.source), [
        'main',
        'always',
        if (number == 1) 'first',
      ]);
      expect(transport.requests.last.uri.path, '/extra/$number');
      expect(
        transport.requests.every(
          (r) => r.cacheDirective == CacheDirective.refresh,
        ),
        isTrue,
      );
      expect(parser.documents['first']!.response != null, number == 1);
      expect(parser.documents['first']!.error, isNull);
    }
  });
  for (final mode in ['reverse', 'cancel', 'required', 'optional']) {
    test('concurrent requests $mode', () async {
      final transport = _BlockedTransport();
      final parser = _PageParser();
      const extra = AdditionalRequestRule(
        request: RequestRule(method: RequestMethod.get, url: '/extra'),
        format: DocumentFormat.html,
      );
      final endpoint = _endpoint.copyWith(
        source: (_endpoint.source as FetchEndpointSource).copyWith(
          additional: {
            'One': extra,
            'two': extra.copyWith(isRequired: mode == 'required'),
          },
        ),
      );
      final executor = DefaultSiteExecutor(
        site: const SiteCompiler().compile(_definition(endpoint)),
        transport: transport,
        parser: parser,
        environment: InMemoryEnvironmentStore(),
      );
      final cancellation = CancellationScope();
      final result = executor.execute(
        SiteOperation<ListParserResult>(
          endpointId: 'list',
          inputs: {'idCode': '42'},
        ),
        cancellation,
      );
      await transport.started.future;
      expect(transport.contexts.length, 3);
      if (mode == 'cancel') {
        cancellation.cancel();
        await expectLater(result, throwsA(isA<CancellationException>()));
      } else {
        if (mode == 'reverse') {
          transport.finish('two', 2);
        } else {
          transport.gates['two']!.completeError(
            const SiteRuntimeException('offline'),
          );
        }
        if (mode == 'required') {
          await expectLater(
            result,
            throwsA(predicate((e) => e.toString().contains('source[two]'))),
          );
        } else {
          transport.finish('one', 1);
          await Future<void>.delayed(Duration.zero);
          expect(parser.page, 0);
          transport.finish('main', 0);
          expect((await result).response.body.single, 0);
          expect(parser.page, 1);
          expect(parser.documents['one']!.response!.body.single, 1);
          expect(
            parser.documents['two']!.response?.body.single,
            mode == 'reverse' ? 2 : null,
          );
          return;
        }
      }
      expect(parser.page, 0);
    });
  }
  test(
    'namespaces and all template modes share the same case insensitive lookup',
    () {
      const resolver = RequestResolver();
      final defaults = {
        'title': 'page',
        'search': 'cat',
        'zero': 0,
        'flag': false,
      };
      const parent = {
        'title': 'parent',
        'meta': {'Token': 'secret'},
      };
      expect(
        resolver.resolveText(
          r'${title}|${search}|${EXTRA:title}|${parent:meta.TOKEN!}|${auto:title}',
          defaults,
          parent: parent,
          environment: {'extra:title': 'extra', 'js:title': 'script'},
        ),
        'page|cat|extra|secret|script',
      );
      for (final empty in [null, '']) {
        expect(
          resolver.resolveText(
            r'${auto:title}',
            defaults,
            parent: parent,
            environment: {'js:title': empty, 'extra:title': ''},
          ),
          'page',
        );
      }
      expect(
        resolver.resolveText(
          r'${auto:zero}|${auto:flag}|${js:absent??fallback}',
          defaults,
        ),
        '0|false|fallback',
      );
      expect(
        resolver.resolveText(
          r'${_p?parent:meta.token}',
          defaults,
          parent: parent,
        ),
        '_psecret',
      );
    },
  );

  test('global updates persist, explicit migration clears the old record, sessions are isolated', () async {
    Map<String, Object?> saved = {'js:token': 'old'};
    final persistent = PersistentEnvironmentStore(
      initial: saved,
      persist: (next) async => saved = next,
    );
    final first = SiteVariableStore(persistent);
    await first.commit(
      EnvironmentPatch(global: {'js:token': 'new'}),
      CancellationScope(),
    );
    expect(saved, {'js:token': 'new'});
    await first.commit(
      EnvironmentPatch(scope: {'js:token': 'session'}),
      CancellationScope(),
    );
    expect(saved, isEmpty);
    expect((await first.snapshot()).scope, {'js:token': 'session'});
    final second = SiteVariableStore(persistent);
    expect((await second.snapshot()).scope, isEmpty);
    expect(second.current, isEmpty);
    await first.commit(
      EnvironmentPatch(local: {'js:token': null}),
      CancellationScope(),
    );
    expect(first.current, isEmpty);
    expect(saved, isEmpty);
    final context = RequestContext({}, null, {
      'js:token': 'old',
    }).applyEnvironment(EnvironmentPatch(local: {'js:token': null}));
    expect(context.environment.containsKey('js:token'), isTrue);
    expect(context.environment['js:token'], isNull);
    await first.dispose();
    expect((await first.snapshot()).scope, isEmpty);
  });

  test('failed persistence and cancelled operations publish no partial shared migration', () async {
    final environment = PersistentEnvironmentStore(
      initial: {'js:token': 'persisted'},
      persist: (_) async => throw StateError('disk'),
    );
    final store = SiteVariableStore(environment);
    await expectLater(
      store.commit(
        EnvironmentPatch(scope: {'js:token': 'session', 'js:other': true}),
        CancellationScope(),
      ),
      throwsA(isA<PersistenceException>()),
    );
    expect(environment.current, {'js:token': 'persisted'});
    expect((await store.snapshot()).scope, isEmpty);
    final cancelled = CancellationScope()..cancel('test');
    await expectLater(
      store.commit(EnvironmentPatch(scope: {'js:new': 1}), cancelled),
      throwsA(isA<CancellationException>()),
    );
    expect(store.current, {'js:token': 'persisted'});
  });

  test(
    'cancellation after persistence starts completes the entire commit',
    () async {
      final cancellation = CancellationScope();
      final environment = PersistentEnvironmentStore(
        initial: {'js:token': 'global'},
        persist: (_) async {
          cancellation.cancel('during persistence');
        },
      );
      final store = SiteVariableStore(environment);
      await store.commit(
        EnvironmentPatch(scope: {'js:token': 'scope'}),
        cancellation,
      );
      expect(environment.current, isEmpty);
      expect(store.current, {'js:token': 'scope'});
    },
  );

  test(
    'concurrent commits retain unrelated keys and commit same keys in order',
    () async {
      final store = SiteVariableStore(InMemoryEnvironmentStore());
      await Future.wait([
        store.commit(
          EnvironmentPatch(global: {'js:a': 1, 'extra:token': 'first'}),
          CancellationScope(),
        ),
        store.commit(
          EnvironmentPatch(scope: {'js:b': 2, 'extra:token': 'second'}),
          CancellationScope(),
        ),
      ]);
      final snapshot = await store.snapshot();
      expect(snapshot.global, {'js:a': 1});
      expect(snapshot.scope, {'js:b': 2, 'extra:token': 'second'});
      final otherSite = SiteVariableStore(InMemoryEnvironmentStore());
      expect(otherSite.current, isEmpty);
    },
  );

  test(
    'page and terminal-page items retain their own contexts and page identity',
    () async {
      final parser = _PageParser();
      final transport = _Transport();
      final executor = DefaultSiteExecutor(
        site: const SiteCompiler().compile(_definition()),
        transport: transport,
        parser: parser,
        environment: InMemoryEnvironmentStore(),
      );
      final gallery = RequestContext({'idCode': 'G'});
      final source = MappedSitePageSource<ListParserResult, ListItemModel>(
        executor: executor,
        endpointId: 'list',
        context: gallery,
        inputs: {'search': 'cat'},
        itemsOf: (payload, context) =>
            payload.items!.map((item) => ListItemModel(item, context)).toList(),
      );
      final first = await source.load(
        const PageRequest.initial(),
        CancellationScope(),
      );
      final second = await source.load(
        PageRequest.next(first.nextCursor!),
        CancellationScope(),
      );
      final a = first.items.single;
      final b = second.items.single;
      expect(a.requestContext!.variables['idcode'], 'G');
      expect(b.requestContext!.variables['idcode'], 'G');
      expect(a.requestContext!.environment, {'extra:token': 'page1'});
      expect(b.requestContext!.environment, {'extra:token': 'page2'});
      expect(second.nextCursor, isNull);
      final reader = b.requestContext!.forItem(b.idCode, b.parentData);
      expect(reader.variables['idcode'], 'B');
      final selectedA = a.requestContext!.forItem(a.idCode, a.parentData);
      expect(selectedA.variables['idcode'], 'A');
      expect(selectedA.environment['extra:token'], 'page1');
      expect(gallery.variables['idcode'], 'G');
      expect(selectedA.forItem(null, null).variables['idcode'], isNull);
      expect(transport.requests.map((request) => request.uri.path), [
        '/G',
        '/G',
      ]);
      expect(
        transport.requests.map((request) => request.uri.queryParameters['q']),
        ['cat', 'cat'],
      );
    },
  );

  test('pagination validation failure discards all proposed namespaces and lifetimes', () async {
    final endpoint = _endpoint.copyWith(
      config: const EndpointConfig.list(
        pagination: PaginationRule.variable(
          variable: 'page',
          initial: 0,
          step: 1,
        ),
      ),
    );
    final environment = InMemoryEnvironmentStore({'js:kept': 'before'});
    final store = SiteVariableStore(environment);
    final executor = DefaultSiteExecutor(
      site: const SiteCompiler().compile(_definition(endpoint)),
      transport: _Transport(),
      parser: _InvalidPageParser(),
      environment: environment,
      variables: store,
    );
    await expectLater(
      executor.execute<ListParserResult>(
        SiteOperation(
          endpointId: 'list',
          context: RequestContext({'idCode': 'G'}),
        ),
        CancellationScope(),
      ),
      throwsA(isA<SiteRuntimeException>()),
    );
    expect(store.current, {'js:kept': 'before'});
  });

  test('search is enabled only by the list flag', () {
    final body = _endpoint.copyWith(
      source: const EndpointSource.fetch(
        parserId: 'parser',
        main: PageRequestRule(
          format: DocumentFormat.json,
          request: RequestRule(
            method: RequestMethod.post,
            url: '/',
            body: RequestBodyRule.json({'query': r'${?search}'}),
          ),
        ),
      ),
    );
    expect(RequestResolver.supportsSearch(body), isFalse);
    final script = _endpoint.copyWith(
      source: const EndpointSource.script(
        source: "return { q: \$var.get('search', 'default') };",
      ),
    );
    expect(RequestResolver.supportsSearch(script), isFalse);
    expect(
      RequestResolver.supportsSearch(
        _endpoint.copyWith(
          config: const EndpointConfig.list(
            pagination: PaginationRule.continuation(
              target: ContinuationTarget.variable,
              variable: 'cursor',
            ),
            search: true,
          ),
        ),
      ),
      isTrue,
    );
  });

  test(
    'compiler accepts v7 and rejects old version and ambiguous extra IDs',
    () {
      const compiler = SiteCompiler();
      expect(
        () => compiler.compile(_definition().copyWith(schemaVersion: 5)),
        throwsA(anything),
      );
      final parser = _definition().parsers.single.copyWith(
        config: const ParserConfig(
          extras: [
            ExtraSelectorRule(id: 'Token'),
            ExtraSelectorRule(id: 'token'),
          ],
        ),
      );
      expect(
        () => compiler.compile(_definition().copyWith(parsers: [parser])),
        throwsA(anything),
      );
      expect(compiler.compile(_definition()).endpoint('list').id, 'list');
    },
  );
}

final class _PageParser implements ParserEngine {
  var page = 0;
  Map<String, NamedResponse> documents = {};
  @override
  Future<ParsedPayload<T>> parse<T>(
    ParseJob<T> job,
    CancellationScope cancellation,
  ) async {
    page++;
    documents = job.additional;
    return ParsedPayload(
      data: ListParserResult(
        items: [ListParserResultItem(idCode: page == 1 ? 'A' : 'B')],
        envs: [],
        errors: [],
      ) as T,
      itemCount: 1,
      continuation: page == 1 ? 'next' : null,
      isLast: page == 2,
      environment: EnvironmentPatch(local: {'extra:token': 'page$page'}),
    );
  }

  @override
  Future<ParsedPayload<T>> runPage<T>(
    PageScriptJob<T> job,
    CancellationScope cancellation,
  ) => throw UnimplementedError();
}

final class _InvalidPageParser extends _PageParser {
  @override
  Future<ParsedPayload<T>> parse<T>(
    ParseJob<T> job,
    CancellationScope cancellation,
  ) async => ParsedPayload(
    data: const ListParserResult(items: [], envs: [], errors: []) as T,
    itemCount: 1,
    environment: EnvironmentPatch(
      global: {'js:kept': 'after'},
      scope: {'extra:new': true},
    ),
  );
}

final class _Transport implements HttpTransport {
  final requests = <ResolvedRequest>[];
  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) async {
    requests.add(request);
    return RawResponse(statusCode: 200, body: Uint8List.fromList([123, 125]));
  }
}

final class _BlockedTransport implements HttpTransport {
  final started = Completer<void>();
  final gates = <String, Completer<RawResponse>>{};
  final contexts = <ProcessorRequestContext>{};
  void finish(String name, int value) => gates[name]!.complete(
    RawResponse(statusCode: 200, body: Uint8List.fromList([value])),
  );
  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) {
    final gate = gates[request.source!] = Completer<RawResponse>();
    contexts.add(request.processorContext!);
    cancellation.onCancel((_) {
      if (!gate.isCompleted) gate.completeError(const CancellationException());
    });
    if (gates.length == 3) started.complete();
    return gate.future;
  }
}
