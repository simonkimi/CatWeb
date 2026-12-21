import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/js_runtime/client.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

const dir = String.fromEnvironment('PHASE3_DIR');
const lib = String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY');
String read(String file) =>
    File('rules/phase0/dist/phase1/$file').readAsStringSync();
Future<JsRuntimeClient> create({String? site, String? sdk}) =>
    JsRuntimeClient.create(
      sdk ?? read('catweb.runtime.js'),
      site ?? read('eh.site.js'),
      read('fixtures.json'),
      read('images.json'),
      measure: true,
      performance: true,
    );
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('phase3', skip: dir.isEmpty ? 'use verify:phase3' : false, () {
    setUpAll(() async {
      await RustLib.init(externalLibrary: ExternalLibrary.open(lib));
    });
    tearDownAll(RustLib.dispose);
    test('resource ownership', () async {
      final c = await create();
      addTearDown(c.close);
      final rows = <RecordData>[];
      Future<RecordData> sample(String label, {bool gc = false}) async {
        await c.send('resources', {'gc': gc});
        final row = <String, dynamic>{
          'label': label,
          'rss': ProcessInfo.currentRss,
          for (final e in c.events.where(
            (r) => ['resources', 'hostStats'].contains(r['type']),
          ))
            ...e,
        };
        rows.add(row);
        c.events.clear();
        return row;
      }

      final initial = await sample('initial');
      expect(initial['pages'], 1);
      for (var i = 1; i <= 50; i++) {
        await c.send('repeatParse');
        final row = await sample('repeat.$i');
        expect(row['subscriptions'], initial['subscriptions']);
      }
      expect((await sample('gc', gc: true))['documents'], 0);
      await c.send('tapItem', {'itemKey': c.current!.items[1]['itemKey']});
      final hidden = await sample('gallery');
      expect(hidden['pending'], 1);
      await c.send('dispose');
      expect((await sample('return'))['active'], 0);
      await c.send('dispose');
      final end = await sample('disposed');
      for (final k in [
        'pages',
        'active',
        'pending',
        'subscriptions',
        'documents',
        'nodes',
        'queued',
      ]) {
        expect(end[k], 0, reason: k);
      }
      await File('$dir/resources.jsonl')
          .writeAsString(rows.map(jsonEncode).join('\n'));
    });

    test('invalid payloads and complete paths', () async {
      const expressions = {
        'undefined': 'undefined',
        '1n': 'bigint',
        'NaN': 'NaN',
        'Infinity': 'Infinity',
        '-Infinity': '-Infinity',
        '()=>1': 'function',
        'Symbol()': 'symbol',
        'new Map()': 'Map',
        'new Set()': 'Set',
        'new (class Wrong {})()': 'Wrong',
        'doc.querySelector("a")': 'DOM Element',
        'list': 'PageInstance',
        'list.page': 'PageInstance',
        '[undefined]': '[0]',
        '(()=>{let a={};a.self=a;return a})()':
            'self (cycle → page.items[0].context.node)',
        '({[Symbol()]:1})': 'symbol key',
      };
      final results = <RecordData>[];
      for (final entry in expressions.entries) {
        final c = await create(
          site: probe(
            'return {page:{items:[{id:"1",context:{node:${entry.key}}}]}}',
          ),
        );
        try {
          final d = last(c, 'diagnostic');
          expect(
            d['message'],
            contains('page.items[0].context.node'),
            reason: entry.key,
          );
          expect(d['message'], contains(entry.value));
          expect(d['source'], 'main');
          expect(d['operationId'], isNotNull);
          expect(c.current!.items, isEmpty);
          results.add({'input': entry.key, ...d});
        } finally {
          await c.close();
        }
      }
      await File('$dir/invalid.jsonl')
          .writeAsString(results.map(jsonEncode).join('\n'));
    });

    test('live DOM, shared data, omission and failed navigation', () async {
      final c = await create(
        site: probe(
          r'''
     const link=doc.querySelector('#unext');
     saved=link;
     for(let i=0;i<20;i++)doc.querySelector('#unext');
     const v={n:0,f:false,empty:'',nil:null};
     return {page:{items:[{id:'1',title:link.url('href')??'',value:[v,v],context:{url:link.url('href')}}]}};
   ''',
          extra: r'''
   query:()=>({missing:undefined}),
   actions:[{run(){ list.page.title=saved.textContent+'!';saved=null; }}],
   target:()=>({page:ref,initial:{cover:undefined}}),
   ''',
        ),
      );
      addTearDown(c.close);
      expect(c.current!.items.single['value'][0], {
        'n': 0,
        'f': false,
        'empty': '',
        'nil': null,
      });
      expect(
        c.current!.items.single['value'][1],
        c.current!.items.single['value'][0],
      );
      expect(last(c, 'read')['url'], endsWith('/favorites.php'));
      await c.send('resources', {'gc': true});
      expect(last(c, 'hostStats')['documents'], 1);
      expect(last(c, 'hostStats')['nodes'], 2);
      await c.send('ruleAction');
      expect(c.current!.fields['title'], endsWith('!'));
      await c.send('resources', {'gc': true});
      expect(last(c, 'hostStats')['documents'], 0);
      await c.send('tapItem', {'itemKey': c.current!.items.first['itemKey']});
      expect(
        last(c, 'diagnostic')['message'],
        contains('initial.cover (undefined)'),
      );
      expect(c.stores.length, 1);
      await save(c, 'live');
    });

    test('pagination, binary and independent runtimes', () async {
      // The source SDK exports a real empty page, including its non-contiguous number.
      final source = await create(
        site: probe(
          'return {page:{items:[{id:"1"}]}}',
          extra: 'actions:[{run(){list.main.pages.set(7,[]);}}],',
        ),
      );
      final target = await create(site: probe('return {page:{items:[]}}'));
      addTearDown(source.close);
      addTearDown(target.close);
      await source.send('ruleAction');
      await source.send('exportPages');
      final sparse = last(source, 'handoff')['data'];
      await target.send('importPages', {'data': sparse});
      expect(target.current!.pages.keys, [1, 7]);
      expect(target.current!.pages[7], isEmpty);
      await save(target, 'sparse');
      await source.close();
      await target.close();
      final a = await create(), b = await create();
      addTearDown(a.close);
      addTearDown(b.close);
      expect(a.runtimeId, isNot(b.runtimeId));
      await a.send('loadNextPage');
      await a.send('exportPages');
      final data = last(a, 'handoff')['data'] as RecordData;
      await b.send('importPages', {'data': data});
      expect(b.stores.length, 2);
      expect(b.current!.pages.keys, [1, 2]);
      expect(b.current!.items.length, 5);
      expect(
        b.current!.items.first['itemKey'],
        isNot(a.current!.items.first['itemKey']),
      );
      await b.send('ruleAction');
      expect(b.current!.items.first['favorite'], true);
      expect(a.current!.items.first['favorite'], isNot(true));
      await a.send('binary');
      expect(last(a, 'binaryVerified')['runtimeId'], a.runtimeId);
      await a.close();
      await b.send('tapItem', {'itemKey': b.current!.items[1]['itemKey']});
      expect(b.current!.fields['title'], '星河 · 作品详情');
      await save(b, 'handoff');
      await save(a, 'binary');
    });

    test('stale actions and batches cannot cross generations', () async {
      final c = await create();
      addTearDown(c.close);
      final old = c.runtimeId;
      await c.send('ruleAction', {'holdBatch': true});
      expect(last(c, 'actionDone')['held'], 1);
      await c.send('reset');
      await c.send('openEntry');
      expect(c.runtimeId, isNot(old));
      await c.send('flushHeld');
      expect(last(c, 'discarded')['runtimeId'], old);
      await c.send('ruleAction', {'runtimeId': old});
      expect(last(c, 'discarded')['reason'], 'generation');
      expect(c.current!.items.first['favorite'], isNot(true));
      final first = c.current!;
      await c.send('hide');
      await c.send('loadNextPage');
      expect(last(c, 'discarded')['reason'], 'inactive');
      await c.send('show');
      await c.send('refresh');
      expect(c.stores.containsKey(first.id), false);
      expect(c.current!.items.length, 3);
      await save(c, 'generation');
    });
    test('fatal budget and independent recovery', () async {
      final other = await create();
      final c = await create(
        site: probe(
          'return {page:{items:[{id:"1"}]}}',
          extra: '''
   actions:[{run(){let n=20000;function spin(){if(--n)Promise.resolve().then(spin)} spin();}}],
   ''',
        ),
      );
      addTearDown(other.close);
      addTearDown(c.close);
      final old = c.runtimeId;
      await Future.wait([c.send('ruleAction'), other.send('ruleAction')]);
      expect(last(c, 'diagnostic')['fatal'], true);
      expect(c.failure, contains('microtask budget'));
      expect(c.stores, isEmpty);
      expect(other.current!.items.first['favorite'], true);
      await c.send('reset');
      await c.send('openEntry');
      expect(c.runtimeId, isNot(old));
      expect(c.current!.items.length, 1);
      await c.close();
      await c.close();
      expect((await c.terminal.future)['environments'], 0);
      await expectLater(c.send('openEntry'), throwsStateError);
      await save(c, 'recovery');
    });
  });
}

RecordData last(JsRuntimeClient c, String type) => c.events.lastWhere(
  (e) => e['type'] == type,
  orElse: () => throw StateError('$type ${c.jsonLines}'),
);
Future<void> save(JsRuntimeClient c, String name) =>
    File('$dir/$name.jsonl').writeAsString(c.jsonLines);
String probe(String body, {String extra = ''}) =>
    '''
const {registerPage,defineSite,defineList}=__catweb;
const ref=registerPage('probe.list.ts',()=>{
 let saved;
 const list=defineList({url:'/favorites.php',$extra parse(doc){$body}});
 return list;
});
__catweb.http.configure({baseURL:'https://fixture.invalid/'});defineSite({entries:[{page:ref}]});
''';
