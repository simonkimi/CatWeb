import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/demo_sites/ehentai_debug_definition.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/network/runtime/site_session.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const library = String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY');
  group('site actions', skip: library.isEmpty ? 'Set CATWEB_TEST_RUST_LIBRARY' : false, () {
    setUpAll(
      () => RustLib.init(externalLibrary: ExternalLibrary.open(library)),
    );
    tearDownAll(RustLib.dispose);
    late HttpServer server;
    late List<JsonMap> calls;
    late int status;
    late String popup;
    late String reply;
    late Map<String, String> login;
    late bool expired;
    late int galleryReads;
    String Function(String?)? gallery;
    setUp(() async {
      gallery = null;
      galleryReads = 0;
      login = {};
      expired = false;
      status = 200;
      final rows = [
        for (var i = 0; i < 10; i++)
          '<div><input name="favcat" value="$i"><div></div><div></div><div></div><div>分组$i</div></div>',
      ].join();
      popup =
          '<div id="galpop"><div class="nosel">$rows'
          '</div><textarea name="favnote">笔记 &amp; +#</textarea></div>';
      reply = '<script>window.close();</script>';
      calls = [];
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) async {
        if (req.uri.path == '/gallerypopups.php') {
          final body = await utf8.decoder.bind(req).join();
          calls.add({
            'method': req.method,
            'params': req.uri.queryParameters,
            'form': Uri.splitQueryString(body),
            'type': req.headers.contentType?.mimeType,
            'cookie': req.headers.value('cookie'),
          });
          req.response.statusCode = status;
          req.response.headers.contentType = ContentType.html;
          req.response.write(req.method == 'GET' ? popup : reply);
          await req.response.close();
          return;
        }
        if (req.uri.path.startsWith('/g/')) {
          galleryReads++;
          req.response.headers.contentType = ContentType.html;
          req.response.write(
            gallery?.call(req.uri.queryParameters['p']) ??
                '<div id="fav"><a id="favoritelink">Add to Favorites</a></div>',
          );
          await req.response.close();
          return;
        }
        calls.add({
          'method': req.method,
          'cookie': req.headers.value('cookie'),
          'marker': req.headers.value('x-marker'),
          'path': req.uri.path,
          'data': jsonDecode(await utf8.decoder.bind(req).join()),
        });
        req.response.statusCode = status;
        req.response.headers.contentType = ContentType.json;
        req.response.write(jsonEncode({'success': status == 200}));
        await req.response.close();
      });
    });
    tearDown(() => server.close(force: true));
    const binding = ActionBinding(
      actionId: 'favorite',
      trigger: ActionTrigger.galleryButton,
    );
    SiteSession session(String source, {bool processors = false}) {
      final site = buildEhentaiDebugDefinition('actions');
      final options = CacheOptions(store: MemCacheStore());
      final s = SiteSession(
        siteId: site.meta.id,
        definition: site.copyWith(
          meta: site.meta.copyWith(baseUrl: 'http://127.0.0.1:${server.port}/'),
          options: processors
              ? const SiteOptions(
                  requestProcessor: NetworkProcessorOptions(
                    enabled: true,
                    script: r'''$var.set("processor", true, "scope"); return {headers: {"x-marker":"set"}};''',
                  ),
                  responseProcessor: NetworkProcessorOptions(
                    enabled: true,
                    script: r'''return {kind:'json',value:{...$response.json(),processed:true}};''',
                  ),
                )
              : const SiteOptions(),
          actions: [
            ...site.actions,
            ActionRule(id: 'favorite', title: '收藏', script: source),
          ],
          endpoints: [
            for (final rule in site.endpoints)
              if (rule.id == 'eh-gallery')
                rule.copyWith(actionBindings: [...rule.actionBindings, binding])
              else
                rule,
          ],
        ),
        documentDio: Dio(),
        imageDio: Dio(),
        documentCacheOptions: options,
        imageCacheOptions: options,
        parser: const RustParserEngine(),
        environment: InMemoryEnvironmentStore(),
        imageConcurrency: 1,
        safeMode: true,
        readCookies: () async => [
          for (final entry in login.entries)
            (
              domain: '.e-hentai.org',
              path: '/',
              name: entry.key,
              value: entry.value,
              hostOnly: false,
              secure: true,
              expired: expired,
            ),
          (
            domain: '127.0.0.1',
            path: '/',
            name: 'mock',
            value: 'ok',
            hostOnly: true,
            secure: false,
            expired: false,
          ),
        ],
      );
      addTearDown(s.dispose);
      return s;
    }

    Future<ActionResult> run(SiteSession site, {bool selected = false}) =>
        site.actions.runAction(
          ActionRequest(
            endpointId: 'eh-gallery',
            binding: binding,
            selected: selected,
            context: RequestContext(
              {'idCode': '42'},
              null,
              {'extra:favorite': 'token'},
            ),
          ),
          CancellationScope(),
        );

    const favorite = r'''
const selected = !$event.selected;
const r = $fetch('/favorite', {method:'POST',responseType:'json',
  data:{id:$event.idCode, selected, field:$var.get('favorite','extra')}});
$var.set('saved',selected,'global');
$var.set('localValue',42);
if (!r || r.status !== 200 || !r.data.success || !r.data.processed) return {error:'登录失效'};
return {selected,toast:'ok'};''';

    test(
      'toggle with cookie and both processors, never retry failed write',
      () async {
        final site = session(favorite, processors: true);
        final result = await run(site);
        expect(result.selected, true);
        expect(result.toast, 'ok');
        expect(result.context.environment['js:localvalue'], 42);
        expect(site.variables.current['js:saved'], true);
        expect(calls.single, {
          'path': '/favorite',
          'method': 'POST',
          'cookie': 'mock=ok',
          'marker': 'set',
          'data': {'id': '42', 'selected': true, 'field': 'token'},
        });
        expect((await run(site, selected: true)).selected, false);
        expect(site.variables.current['js:saved'], false);
        status = 401;
        await expectLater(
          run(site),
          throwsA(
            isA<SiteRuntimeException>().having(
              (e) => e.message,
              'error',
              '登录失效',
            ),
          ),
        );
        expect(site.variables.current['js:saved'], false);
        expect(site.variables.current['js:processor'], true);
        expect(calls, hasLength(3));
      },
    );

    test(
      'translated tag uses original input and opens a fresh search',
      () async {
        final s = session('return {};');
        const raw = "cat'); throw Error('unexpected";
        final result = await s.actions.runAction(
          ActionRequest(
            endpointId: 'eh-gallery',
            binding: s.site.endpoint('eh-gallery').actionBindings.first,
            context: RequestContext({'idCode': 'old', 'page': 3}),
            selected: false,
            tag: const {
              'source': 'badges',
              'text': {'rawValue': raw, 'displayValue': '猫'},
              'category': {'rawValue': 'artist'},
            },
          ),
          CancellationScope(),
        );
        expect(result.destination!.endpoint.id, 'eh-home');
        expect(result.destination!.context.variables, {
          'search': 'artist:"$raw\$"',
        });
        expect(calls, isEmpty);
      },
    );

    test(
      'gallery similar button searches the original cleaned title',
      () async {
        final s = session('return {};');
        final similar = s.site
            .endpoint('eh-gallery')
            .actionBindings
            .singleWhere((binding) => binding.actionId == 'eh-similar-search');
        expect(similar.trigger, ActionTrigger.galleryButton);
        expect(s.site.actions[similar.actionId]!.title, '类似画廊');
        for (final raw in [
          '[Group] Original Title (Series) {Translated}',
          '  Original   Title  ',
          'Original "Title"',
        ]) {
          final result = await s.actions.runAction(
            ActionRequest(
              endpointId: 'eh-gallery',
              binding: similar,
              context: RequestContext({
                'idCode': 'old',
                'page': 4,
                'search': 'old',
              }),
              selected: false,
              page: {
                'title': {'rawValue': raw, 'displayValue': '译名'},
              },
            ),
            CancellationScope(),
          );
          expect(result.destination!.endpoint.id, 'eh-home');
          expect(result.destination!.context.variables, {
            'search': 'title:"Original Title"',
          });
        }
        for (final raw in ['', '[Group] (Series) {Translated}']) {
          await expectLater(
            s.actions.runAction(
              ActionRequest(
                endpointId: 'eh-gallery',
                binding: similar,
                context: RequestContext({}),
                selected: false,
                page: {
                  'title': {'rawValue': raw},
                },
              ),
              CancellationScope(),
            ),
            throwsA(isA<SiteRuntimeException>()),
          );
        }
        expect(calls, isEmpty);
      },
    );

    test(
      'uploader searches use the raw name, independent of the current gallery',
      () async {
        final site = session('return {};');
        final user = site.site
            .endpoint('eh-gallery')
            .actionBindings
            .singleWhere((binding) => binding.trigger == ActionTrigger.userTap);
        final result = await site.actions.runAction(
          ActionRequest(
            endpointId: 'eh-gallery',
            binding: user,
            context: RequestContext({'idCode': 'old', 'search': 'old'}),
            selected: false,
            page: const {
              'subtitle': {'rawValue': 'Alice Smith', 'displayValue': '用户'},
            },
          ),
          CancellationScope(),
        );
        expect(result.destination!.endpoint.id, 'eh-home');
        expect(result.destination!.context.variables, {
          'search': 'uploader:"Alice Smith"',
        });
        expect(calls, isEmpty);
      },
    );

    test('EH gallery uses actual previews without layout controls', () async {
      final s = session('return {};');
      gallery = (page) {
        final rows = '<tr><td></td></tr>' * 5;
        final previews = page == '0'
            ? '<a href="/s/a/42-1"><img src="1.jpg"></a><a href="/s/b/42-2"><img src="2.jpg"></a>'
            : '<a href="/s/c/42-3"><img src="3.jpg"></a>';
        return '''
<h1 id="gn">Test</h1>
<div id="gdd"><table>$rows<tr><td class="gdt2">3 pages</td></tr></table></div>
<table class="ptt"><tr><td><a>1</a></td><td><a>2</a></td></tr></table>
<div id="gdt">$previews</div>''';
      };
      final first = await s.executor.execute<DetailParserResult>(
        SiteOperation(
          endpointId: 'eh-gallery',
          context: RequestContext({'idCode': '42/abc123'}),
        ),
        CancellationScope(),
      );
      expect(first.countPerPage, 2);
      expect(first.totalCount, 3);
      expect(first.pageCount, 2);
      expect(first.itemCount, 2);
      final last = await s.executor.execute<DetailParserResult>(
        SiteOperation(
          endpointId: 'eh-gallery',
          context: first.context,
          pageRequest: NextPageRequest(first.nextCursor!),
          knownCountPerPage: first.countPerPage,
          knownTotalCount: first.totalCount,
          knownPageCount: first.pageCount,
        ),
        CancellationScope(),
      );
      expect(last.itemCount, 1);
      expect(last.countPerPage, 2);
      expect(last.isLast, true);
    });

    test('EH single page counts legacy thumbnails without a pager', () async {
      final s = session('return {};');
      final rows = '<tr><td></td></tr>' * 5;
      gallery = (_) =>
          '''
<h1 id="gn">Test</h1>
<div id="gdd"><table>$rows
<tr><td class="gdt2">2 pages</td></tr></table></div>
<div id="gdt">
  <div class="gdtm other"><a href="/s/a/42-1"><img src="1.jpg"></a></div>
  <div class="gdtl"><a href="/s/b/42-2"><img src="2.jpg"></a></div>
  <div style="clear:both"></div>
</div>''';
      final page = await s.executor.execute<DetailParserResult>(
        SiteOperation(
          endpointId: 'eh-gallery',
          context: RequestContext({'idCode': '42/abc123'}),
        ),
        CancellationScope(),
      );
      expect(page.itemCount, 2);
      expect(page.countPerPage, 2);
      expect(page.pageCount, 1);
      expect(page.isLast, true);
    });

    test('EH favorite state, add, move preserving notes and remove', () async {
      final s = session('return {};');
      final endpoint = s.site.endpoint('eh-gallery');
      final b = endpoint.actionBindings.singleWhere(
        (b) => b.actionId == 'eh-favorite',
      );
      Future<RequestContext> parsed(String style) async {
        final html =
            '<html><body><h1 id="gn">Test</h1><div id="fav"><div class="i" $style></div><a id="favoritelink">Fav</a></div></body></html>';
        final page = await const RustParserEngine().parse<DetailParserResult>(
          ParseJob(
            endpoint: endpoint,
            parser: s.site.parser('eh-gallery-parser'),
            runtime: ParserRuntimeContext(global: s.variables.current),
            response: RawResponse(statusCode: 200, body: utf8.encode(html)),
            mainFormat: DocumentFormat.html,
          ),
          CancellationScope(),
        );
        return RequestContext({'idCode': '42/abc123'})
            .applyEnvironment(page.environment);
      }

      final empty = await parsed('');
      final saved = await parsed('style="background-position:0px -40px"');
      expect(actionSelected(b, empty, {}), false);
      expect(actionSelected(b, saved, {}), true);
      expect(saved.environment['js:ehfavoriteindex'], 2);
      Future<ActionResult> choose(
        RequestContext context,
        bool selected,
        String value,
      ) async {
        final request = ActionRequest(
          endpointId: endpoint.id,
          binding: b,
          context: context,
          selected: selected,
        );
        final menu = await s.actions.runAction(request, CancellationScope());
        final items = menu.select!.items;
        expect(items, hasLength(selected ? 11 : 10));
        final first =
            s.variables.current['extra:favourite0-name'] ?? 'Favourite 0';
        final inFirst =
            selected && context.environment['js:ehfavoriteindex'] == 0;
        expect(items.first.title, inFirst ? '✓ $first' : first);
        if (selected) {
          expect(items.last.destructive, true);
          expect(
            items.where((item) => item.title.startsWith('✓ ')).single.value,
            context.environment['js:ehfavoriteindex'].toString(),
          );
        }
        return s.actions.runAction(
          request.resume(
            items.singleWhere((item) => item.value == value),
            menu.context,
          ),
          CancellationScope(),
        );
      }

      expect(saved.environment['js:ehfavoritename'], 'Fav');
      for (final invalid in [
        <String, String>{},
        {'ipb_member_id': '1'},
        {'ipb_pass_hash': 'test'},
        {'ipb_pass_hash': ' ', 'ipb_member_id': '1'},
      ]) {
        login = invalid;
        await expectLater(
          choose(empty, false, '1'),
          throwsA(
            isA<SiteRuntimeException>().having(
              (e) => e.toString(),
              'message',
              contains('请先登录'),
            ),
          ),
        );
      }
      login = {'ipb_member_id': '1', 'ipb_pass_hash': 'test'};
      expired = true;
      await expectLater(
        choose(empty, false, '1'),
        throwsA(isA<SiteRuntimeException>()),
      );
      expired = false;
      await choose(saved, true, '2');
      expect(calls, isEmpty);
      reply = '''<script>window.opener.document.getElementById('fav').innerHTML = '<div>Favourite 1</div>';
        window.close();</script>''';
      final fallback = await choose(saved, true, '1');
      expect(galleryReads, 0);
      expect(fallback.context.environment['js:ehfavoritename'], 'Favourite 1');
      expect(calls.map((c) => c['method']), ['GET', 'POST']);
      expect(calls.last['form'], containsPair('favnote', '笔记 & +#'));
      calls.clear();
      await s.variables.commit(
        EnvironmentPatch(
          global: {
            for (var i = 0; i < 10; i++) 'extra:favourite$i-name': '缓存$i',
          },
        ),
        CancellationScope(),
      );
      final zero = await parsed('style="background-position:0px -2px"');
      expect(zero.environment['js:ehfavoritename'], '缓存0');
      await choose(zero, true, '0');
      expect(calls, isEmpty);
      final added = await choose(empty, false, '2');
      expect(added.context.environment['js:ehfavoritename'], '缓存2');
      expect(calls.map((c) => c['method']), ['POST']);
      expect(added.selected, true);
      expect(calls.last['params'], {
        'gid': '42',
        't': 'abc123',
        'act': 'addfav',
      });
      expect(calls.last['cookie'], 'mock=ok');
      expect(calls.last['type'], 'application/x-www-form-urlencoded');
      expect(calls.last['form'], {
        'favcat': '2',
        'favnote': '',
        'apply': 'Add to Favorites',
        'update': '1',
      });
      final moved = await choose(added.context, true, '5');
      expect(moved.context.environment['js:ehfavoritename'], '缓存5');
      expect(moved.selected, true);
      expect(calls.last['form'], containsPair('favnote', '笔记 & +#'));
      expect(calls.last['form'], containsPair('favcat', '5'));
      final removed = await choose(moved.context, true, 'favdel');
      expect(removed.selected, false);
      expect(removed.context.environment['js:ehfavoritename'], isNull);
      expect(calls.map((c) => c['method']), ['POST', 'GET', 'POST', 'POST']);
      expect(calls.last['form'], {
        'favcat': 'favdel',
        'favnote': '',
        'apply': 'Apply Changes',
        'update': '1',
      });
      expect(calls.where((call) => call['method'] == 'POST'), hasLength(3));
      reply = '<html>updated</html>';
      gallery = (_) => '<div id="fav"><div class="i" style="background-position:0px -21px"></div></div>';
      expect((await choose(empty, false, '1')).selected, true);
      expect(galleryReads, 1);
      gallery = null;
      reply = '<html>login</html>';
      await expectLater(
        choose(empty, false, '1'),
        throwsA(isA<SiteRuntimeException>()),
      );
      popup = '<html>login</html>';
      await expectLater(
        choose(zero, true, '1'),
        throwsA(isA<SiteRuntimeException>()),
      );
      expect(calls.last['method'], 'GET');
    });

    test('open carries explicit data and local changes only', () async {
      final s = session(
        r'''$var.set('x', 'ok'); return {refresh:true, open:{endpointId:'eh-gallery',
        variables:{idCode:'new'},parentData:{format:'json',content:'{"a":42}'}}};''',
      );
      final result = await run(s);
      expect(result.refresh, true);
      expect(result.destination!.context.variables['idcode'], 'new');
      expect(result.destination!.context.parent['a'], 42);
      expect(result.destination!.context.environment['js:x'], 'ok');
    });

    test('safe mode and errors prevent variable commits', () async {
      for (final code in [
        r'''if ($fetch('https://example.invalid/') === null) return {error:'blocked'}; return {};''',
        "return {open:{endpointId:'eh-reader'}};",
        "return {search:{endpointId:'eh-popular',query:'abc'}};",
        'return {search:{},open:{}};',
        'return {selected:1};',
        "throw Error('bad');",
      ]) {
        final site = session(r"$var.set('bad',1,'scope');" + code);
        await expectLater(
          run(site),
          throwsA(anyOf(isA<SiteRuntimeException>(), isA<ParserException>())),
        );
        expect(site.variables.current, isEmpty);
      }
      expect(calls, isEmpty);
    });

    test('transport failure is reported', () async {
      final site = session(favorite);
      await server.close(force: true);
      await expectLater(run(site), throwsA(isA<ParserException>()));
    });
  });
}
