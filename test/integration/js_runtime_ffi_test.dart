import 'dart:io';

import 'package:catweb/data/js_runtime/client.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:catweb/ui/js_prototype/app.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

const library = String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY');
String artifact(String file) =>
    File('rules/phase0/dist/phase1/$file').readAsStringSync();
Future<JsRuntimeClient> create([String? site]) => JsRuntimeClient.create(
  artifact('catweb.runtime.js'),
  site ?? artifact('eh.site.js'),
  artifact('fixtures.json'),
  artifact('images.json'),
);
Future<void> until(JsRuntimeClient c, bool Function() condition) async {
  final w = Stopwatch()..start();
  while (!condition()) {
    if (c.failure != null || w.elapsed.inSeconds >= 6) {
      fail('${c.failure}\n${c.jsonLines}');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group(
    'EH Boa + FRB',
    skip: library.isEmpty ? '需要 CATWEB_TEST_RUST_LIBRARY' : false,
    () {
      setUpAll(() async {
        await RustLib.init(externalLibrary: ExternalLibrary.open(library));
      });
      tearDownAll(RustLib.dispose);
      testWidgets('Flutter 点击收藏、展示先到的评论、进入阅读', (tester) async {
        final c = (await tester.runAsync(create))!;
        Future<void> wait(bool Function() check) async {
          await tester.runAsync(() => until(c, check));
          await tester.pump();
        }

        await tester.pumpWidget(PrototypeApp(c));
        await wait(() => c.current?.items.length == 3);
        expect(find.text('风景'), findsOneWidget);
        await tester.runAsync(() => c.control('hold', kind: 'gallery'));
        await tester.tap(find.text('星河'));
        await wait(
          () => c.pending.length == 2 && c.current?.fields['title'] == '星河',
        );
        final ids = {
          for (final r in c.pending.values) r['kind']: r['requestId'] as int,
        };
        await tester.runAsync(
          () => c.control('release', requestId: ids['comments']),
        );
        await wait(() => c.current?.fields['comments'] != null);
        expect(find.text('星河的独立评论'), findsOneWidget);
        expect(find.text('阅读'), findsNothing);
        await tester.runAsync(
          () => c.control('release', requestId: ids['gallery']),
        );
        await wait(() => c.current?.status['main'] == 'ready');
        expect(find.text('星河 · 作品详情'), findsOneWidget);
        expect(find.text('星河的独立评论'), findsOneWidget);
        await tester.tap(find.text('阅读'));
        await wait(
          () =>
              c.current?.kind == 'reader' &&
              c.current!.items.isNotEmpty &&
              c.current!.items.first['image'] != null,
        );
        expect(find.text('1 / 3'), findsOneWidget);
        expect(find.byType(Image), findsWidgets);
        expect(c.events.any((e) => e['type'] == 'frame'), isTrue);
        await tester.runAsync(c.close);
      });
      test('收藏夹 0、销毁后迟到响应和独立评论失败', () async {
        final c = await create();
        addTearDown(c.close);
        await until(c, () => c.current?.items.length == 3);
        await c.send('selectCategory', {'value': 0});
        await until(c, () => c.current?.items.length == 2);
        final list = c.current!;
        expect(list.config['tabs'][1]['title'], '风景精选');
        await c.send('tapItem', {'itemKey': list.items.first['itemKey']});
        await until(
          c,
          () =>
              c.current?.kind == 'gallery' &&
              c.pending.length == 1 &&
              c.current?.status['main'] == 'ready',
        );
        final old = c.pending.keys.single;
        final first = c.current!;
        await c.send('dispose');
        await until(c, () => c.current == list);
        await c.send('tapItem', {'itemKey': list.items.last['itemKey']});
        await until(c, () => c.current?.fields['title'] == '晨光 · 作品详情');
        final second = c.current!;
        expect(second.id, isNot(first.id));
        await c.control('release', requestId: old);
        await until(
          c,
          () => c.events.any(
            (e) => e['type'] == 'discarded' && e['requestId'] == old,
          ),
        );
        await c.control('fail', requestId: c.pending.keys.single);
        await until(
          c,
          () => second.status['comments'].toString().contains('模拟请求失败'),
        );
        expect(second.fields['comments'], isNull);
        expect(second.status['main'], 'ready');
        await c.send('openReader', {'index': 0});
        await until(
          c,
          () => c.current?.kind == 'reader' && c.current!.items.isNotEmpty,
        );
      });
      test('纯 JS 引用隔离、重复 setup、模块共享、同步合批及非法值路径', () async {
        final c = await create(r"""
          if(typeof CatRuntime!=='undefined'||typeof __native!=='undefined')throw Error('exposed host');
          const {registerPage,defineSite,defineList}=__catweb;
          let count=0;
          const ref=registerPage('probe.list.ts',()=>{
            const n=++count;
            const list=defineList({url:'/favorites.php',parse:()=>({page:{items:[{id:'1'}]}}),
              target:()=>({page:ref})});
            list.on('load',()=>{list.page.title='instance '+n;list.page.cover={url:'probe'};});
            list.on('show',()=>{if(n===2)list.page.bad={value:undefined};});
            return list;
          });
          if(count||!Object.isFrozen(ref)||Reflect.ownKeys(ref).join()!=='kind')throw Error('exposed');
          __catweb.http.configure({baseURL:'https://fixture.invalid/'});defineSite({entries:[{page:ref}]});
        """);
        addTearDown(c.close);
        await until(c, () => c.current?.items.length == 1);
        final first = c.current!;
        expect(first.fields['title'], 'instance 1');
        final changes =
            c.events.firstWhere((e) => e['type'] == 'updateBatch')['changes']
                as List;
        expect(changes.where((e) => e['type'] == 'pageFields'), hasLength(2));
        await c.send('tapItem', {'itemKey': first.items.first['itemKey']});
        await until(
          c,
          () => c.events.any(
            (e) =>
                e['type'] == 'diagnostic' &&
                e['message'].toString().contains('bad.value'),
          ),
        );
        expect(first.fields['title'], 'instance 1');
        expect(c.stores.length, 2);
      });
      test('真实收藏分页、画廊和 Reader 共用响应，隐藏画廊继续接收评论', () async {
        final c = await create();
        addTearDown(c.close);
        JsPageStore getPage() => c.current!;
        await until(c, () => c.current?.items.length == 3);
        final list = getPage();
        expect(list.items[1]['title'], '星河');
        expect(list.items[1].containsKey('context'), false);
        expect(list.config['tabs'][1]['title'], '风景');
        await c.send('loadNextPage');
        await until(c, () => list.items.length == 5);
        expect(list.config['tabs'][1]['title'], '风景');
        await c.control('hold', kind: 'gallery');
        await c.send('tapItem', {'itemKey': list.items[1]['itemKey']});
        await until(
          c,
          () => c.pending.length == 2 && c.current?.fields['title'] == '星河',
        );
        final gallery = getPage();
        final comment =
            c.pending.values.firstWhere(
                  (r) => r['kind'] == 'comments',
                )['requestId']
                as int;
        await c.control(
          'release',
          requestId: c.pending.keys.firstWhere((id) => id != comment),
        );
        await until(c, () => gallery.fields['title'] == '星河 · 作品详情');
        expect(gallery.fields['previews'], hasLength(3));
        await c.send('openReader');
        await until(
          c,
          () => c.current?.kind == 'reader' && getPage().items.length == 3,
        );
        expect(c.events.where((e) => e['state'] == 'hit'), hasLength(1));
        expect(
          c.events.where(
            (e) => e['type'] == 'read' && e['url'].toString().endsWith('p=0'),
          ),
          hasLength(1),
        );
        await c.send('loadNextPage');
        await until(c, () => getPage().items.length == 5);
        expect(c.events.where((e) => e['kind'] == 'image'), isEmpty);
        await c.send('selectImage', {'index': 3});
        await until(c, () => getPage().items[3]['image'] != null);
        expect(getPage().items[3]['image']['url'], endsWith('102-4.png'));
        expect(gallery.visible, isFalse);
        await c.control('release', requestId: comment);
        await until(c, () => gallery.fields['comments'] != null);
        await c.send('dispose');
        await until(c, () => gallery.visible);
        expect(gallery.fields['comments'][0]['content'], '星河的独立评论');
        expect(c.events.where((e) => e['type'] == 'diagnostic'), isEmpty);
        for (final sent in c.events.where((e) => e['type'] == 'sent')) {
          final batch = c.events.where((e) => e['batchId'] == sent['batchId']);
          expect(
            batch.map((e) => e['type']),
            containsAll(['generated', 'received', 'applied']),
          );
          expect(
            batch.firstWhere((e) => e['type'] == 'received')['bytes'],
            sent['bytes'],
          );
        }
      });
    },
  );
}
