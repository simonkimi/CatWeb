import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/js_runtime/client.dart';

import 'demo.dart';

/// All assertions read the real FRB stream or the loopback listener.
Future<void> frontChecks(
  String sdk,
  String site,
  String fixtures,
  String images,
  File output, {
  HttpClient Function()? httpClient,
}) async {
  final watch = Stopwatch()..start();
  final evidence = <RecordData>[];
  void check(String name, bool pass, [Object? details]) {
    if (!pass) throw StateError('$name $details');
    evidence.add({
      'type': 'check',
      'id': name,
      'atUs': watch.elapsedMicroseconds,
    });
  }

  final demo = await DemoSession.open(
    sdk,
    site,
    fixtures,
    images,
    httpClient: httpClient,
  );
  try {
    var c = await demo.reload();
    JsPageStore getPage() => c.current!;
    Future<void> send(String type, [RecordData data = const {}]) async {
      await c.send(type, data);
      await c.idle;
    }

    Future<void> gallery() =>
        send('tapItem', {'itemKey': getPage().items[1]['itemKey']});
    Future<void> favorite() => send('ruleAction');
    Future<void> choose(dynamic value) async {
      final dialog = c.dialogs.removeAt(0);
      await send('dialogResult', {
        'dialogId': dialog['dialogId'],
        'value': value,
      });
    }

    int posts() => demo.records
        .where(
          (r) => r['path'] == '/gallerypopups.php' && r['method'] == 'POST',
        )
        .length;
    void save() {
      evidence.addAll(
        c.events.where(
          (e) => [
            'wire',
            'dialog',
            'actionState',
            'navigation',
            'dismiss',
            'diagnostic',
            'asyncDone',
          ].contains(e['type']),
        ),
      );
    }

    check(
      'entries',
      c.siteInfo['entries'].length == 4 && getPage().items.length == 3,
      [
        getPage().status,
        c.events.where((e) => e['type'] == 'diagnostic'),
        demo.records,
      ],
    );
    for (final i in [1, 2, 3, 0]) {
      await send('openEntry', {'index': i});
      check('entry-$i', getPage().items.isNotEmpty, getPage().status);
    }
    await gallery();
    await favorite();
    await favorite();
    check(
      'lock',
      c.dialogs.length == 1 && getPage().busy.length == 1,
      c.events.reversed.take(12),
    );
    await choose(null);
    check('cancel', posts() == 0);
    await favorite();
    await choose('0');
    check(
      'zero',
      posts() == 1 && getPage().fields['favoriteIndex'] == 0,
      c.events.reversed.take(12),
    );
    await favorite();
    await choose('0');
    check('same', posts() == 1);
    await favorite();
    await choose('2');
    check(
      'move',
      posts() == 2 &&
          demo.records.last['preserved'] == true &&
          getPage().fields['favoriteIndex'] == 2,
    );
    demo.missingNote = true;
    await favorite();
    await choose('3');
    check('missing-note', posts() == 2 && getPage().busy.isEmpty);
    demo.missingNote = false;
    await favorite();
    await choose('favdel');
    check('remove', posts() == 3 && getPage().fields['favorite'] == false);
    demo.failWrite = true;
    await favorite();
    await choose('3');
    check(
      'write-failure',
      posts() == 4 &&
          getPage().fields['favorite'] == false &&
          getPage().busy.isEmpty,
    );
    await favorite();
    await send('hide');
    await send('show');
    check('hide', posts() == 4 && c.dialogs.isEmpty && getPage().busy.isEmpty);
    final translated = getPage().fields['badges'].first;
    check(
      'translated',
      translated['text'] == 'chinese' && translated['display'] == '中文',
      translated,
    );
    await send('badge', {'index': 0});
    check(
      'badge',
      demo.records.last['keyword'] == 'language:"chinese\$"',
      demo.records.last,
    );
    await send('suggest', {'keyword': 'ch'});
    check(
      'suggest',
      getPage().suggestions.single['title'] == 'language:chinese',
      getPage().suggestions,
    );
    await send('dispose');
    await send('user');
    check(
      'uploader',
      demo.records.last['keyword'] == 'uploader:"画室 102"',
      demo.records.last,
    );
    await send('dispose');
    await send('ruleAction', {'index': 1});
    check(
      'similar',
      demo.records.last['keyword'] == 'title:"星河 · 作品详情"',
      demo.records.last,
    );
    final id = c.runtimeId;
    save();
    demo.failHome = true;
    c = await demo.reload({...c.preferences, 'translateTags': false});
    check(
      'settings',
      c.runtimeId != id &&
          c.stores.length == 1 &&
          c.preferences['translateTags'] == false &&
          getPage().status['main'].contains('503'),
      getPage().status,
    );
    demo.failHome = false;
    await send('retry', {'kind': 'main'});
    check('home-retry', getPage().items.length == 3);
    await gallery();
    check('untranslated', getPage().fields['badges'].first['display'] == null);
    await demo.login(false);
    await favorite();
    check(
      'logged-out',
      posts() == 4 && c.dialogs.isEmpty && c.siteInfo['entries'].length == 4,
    );
    save();
    c = await demo.reload();
    check(
      'login-reload',
      c.siteInfo['entries'].length == 2 && getPage().items.isNotEmpty,
    );
    save();
    evidence.addAll(demo.records);
  } finally {
    await demo.close();
  }

  Future<JsRuntimeClient> probe(String code) => JsRuntimeClient.create(
    sdk,
    '''
 const {defineSite,registerPage,defineList,defineGallery,defineReader,http,ui,self,ref,watch}=__catweb;
 const root='https://fixture.invalid';
 http.configure({baseURL:root});
 const url='/favorites.php';
 $code
 defineSite({entries:[{page:entry,params:{id:'A'}}]});
 ''',
    fixtures,
    images,
    measure: true,
  );
  final p = await probe(r'''
 const reader=registerPage('copy.reader.ts',()=>defineReader({list:{url,parse:()=>{throw Error('refetch')}}}));
 const entry=registerPage('front.list.ts',()=>{
 let calls=0;const list=defineList({url,pagination:{type:'fixed',start:0,step:42},target:{page:reader,passPages:true},
 parse(_,r){return {page:{items:r.page===2?[]:[{id:'1',title:String(r.cursor)},{id:'1',title:'other'}],pagination:{totalPages:4}},context:{id:'first'}}},
 actions:[{run(){list.main.pages.get(1).reverse()}},{run(){list.main.pages.get(1).splice(0,1)}},{run(){return extra.load()}},{run(){list.main.pages.delete(3)}}]});
 const extra=list.source({name:'extra',immediate:false,url,parse:()=>({page:{extra:true}})});
 list.source.after(list.main,({context})=>({url,parse:()=>({page:{calls:++calls,origin:context.id}})}));
 return list;
 });
 ''');
  try {
    final list = p.current!;
    check(
      'after',
      list.fields['calls'] == 1 &&
          list.fields['origin'] == 'first' &&
          !list.fields.containsKey('extra'),
      list.fields,
    );
    await p.send('ruleAction', {'index': 2});
    check('delayed', list.fields['extra'] == true);
    await p.send('loadNextPage');
    check(
      'empty',
      list.pages[2]!.isEmpty &&
          list.pages[3]!.first['title'] == '84' &&
          list.fields['calls'] == 1,
      list.status,
    );
    final old = list.items.first['itemKey'], removed = list.items[1]['itemKey'];
    await p.send('ruleAction');
    check('order', list.items[1]['itemKey'] == old);
    await p.send('ruleAction', {'index': 1});
    await p.send('tapItem', {'itemKey': removed});
    check(
      'splice',
      p.stores.length == 1 &&
          list.items.length == 3 &&
          list.items.first['itemKey'] == old,
    );
    await p.send('tapItem', {'itemKey': old});
    check(
      'copy',
      p.current!.kind == 'reader' &&
          p.current!.pages[2]!.isEmpty &&
          p.current!.items.length == 3 &&
          p.current!.items.first['itemKey'] != old,
    );
    await p.send('dispose');
    await p.send('ruleAction', {'index': 3});
    check('delete', list.items.length == 1);
    evidence.addAll(p.events.where((e) => e['type'] == 'wire'));
  } finally {
    await p.close();
  }
  final fixed = await probe(r'''
 const entry=registerPage('jump.list.ts',()=>{
 let attempts=0;
 const list=defineList({url,pagination:{type:'fixed'},parse(_,r){
 if(r.page===3&&++attempts===1)throw Error('retry third');
 return {page:{items:[{id:String(r.page)}],pagination:{totalPages:4}}};
 }});
 list.source.after(list.main,()=>null);
 return list;
 });
 ''');
  try {
    final list = fixed.current!;
    final first = list.items.first['itemKey'];
    await fixed.send('jump', {'page': 4});
    check(
      'jump',
      list.jumpPage == 4 &&
          list.config['hasPrev'] == true &&
          list.config['hasNext'] == false,
    );
    await fixed.send('loadPrevPage');
    check(
      'prev-failed',
      list.status['main'].contains('retry third') && list.items.length == 2,
    );
    await fixed.send('retry');
    await fixed.send('loadPrevPage');
    check(
      'previous',
      list.items.map((e) => e['id']).join() == '1234' &&
          list.config['hasPrev'] == false,
    );
    final third = list.pages[3]!.single['itemKey'];
    await fixed.send('jump', {'page': 3});
    check(
      'replace',
      list.items.length == 4 &&
          list.pages[3]!.single['itemKey'] != third &&
          list.items.first['itemKey'] == first,
    );
    evidence.addAll(fixed.events.where((e) => e['type'] == 'wire'));
  } finally {
    await fixed.close();
  }
  final none = await JsRuntimeClient.create(
    sdk,
    '''
    __catweb.defineSite({entries:[{title:'hidden',visible:false}]});
  ''',
    fixtures,
    images,
    measure: true,
  );
  try {
    check(
      'no-entry',
      none.current == null &&
          none.siteInfo['entries'].isEmpty &&
          none.siteInfo['loggedIn'] == false,
    );
  } finally {
    await none.close();
  }
  final v = await probe(r'''
 const entry=registerPage('test.gallery.ts',()=>{
 const g=defineGallery({url,target:{recommendation:self},parse:()=>({page:{title:g.params.id,recommendations:[{id:({A:'B',B:'C',C:'A'})[g.params.id]}]}}),
 actions:[{async run(){await Promise.resolve();g.page.ok=await ui.confirm('ok')}},{run(){ui.alert('one');ui.alert('two')}}]});
 g.on('load',async()=>{await Promise.resolve();ui.select({title:'no',options:[]})});
 return g;
 });
 ''');
  try {
    check(
      'forbidden',
      v.dialogs.isEmpty &&
          v.events.any(
            (e) =>
                e['type'] == 'diagnostic' &&
                e['message'].contains('cannot be called'),
          ),
    );
    for (int i = 0; i < 3; i++) {
      await v.send('recommendation', {'index': 0});
    }
    check(
      'stack',
      v.stores.values.map((s) => s.fields['title']).join() == 'ABCA',
    );
    for (int i = 0; i < 3; i++) {
      await v.send('dispose');
    }
    await v.send('ruleAction');
    await v.send('dialogResult', {
      'dialogId': v.dialogs.removeAt(0)['dialogId'],
      'value': false,
    });
    check('confirm', v.current!.fields['ok'] == false);
    await v.send('ruleAction', {'index': 1});
    check('fifo', v.dialogs.map((e) => e['data']['title']).join() == 'onetwo');
    await v.send('hide');
    check('dismiss', v.dialogs.isEmpty);
    evidence.addAll(v.events.where((e) => e['type'] == 'wire'));
  } finally {
    await v.close();
  }
  final cursor = await probe(r'''
 const entry=registerPage('cursor.list.ts',()=>defineList({
 url,pagination:{type:'cursor',start:'a'},
 parse(_,r){return {page:{items:[{id:r.cursor}],pagination:{nextCursor:'b'}}}}
 }));
 ''');
  try {
    await cursor.send('loadNextPage');
    await cursor.send('loadNextPage');
    check(
      'cursor',
      cursor.current!.items.map((v) => v['id']).join() == 'ab' &&
          cursor.current!.config['hasNext'] == false,
    );
  } finally {
    await cursor.close();
  }
  final chapters = await probe(r'''
 const reader=registerPage('chapter.reader.ts',()=>defineReader({list:{url,parse(_,r){return {page:{items:[{id:r.params.id,image:{url:'a'},largerImage:{url:'b'},rawImage:{url:'c'}}]}}}}}));
 const entry=registerPage('book.gallery.ts',()=>defineGallery({url,target:{chapter:reader},parse:()=>({page:{chapters:[{id:'one',title:'One'},{id:'two',title:'Two'}]}})}));
 ''');
  try {
    await chapters.send('chapter', {'index': 0});
    final first = chapters.current!;
    check(
      'quality',
      first.items.single['largerImage']['url'] == 'b' &&
          first.items.single['rawImage']['url'] == 'c',
    );
    await chapters.send('switchChapter', {'index': 1});
    check(
      'chapter',
      chapters.stores.length == 2 &&
          chapters.current != first &&
          chapters.current!.items.single['id'] == 'two',
    );
  } finally {
    await chapters.close();
  }
  final gates = await probe(r'''
 const entry=registerPage('interaction.list.ts',()=>{
 const guarded=async(name)=>{await Promise.resolve();try{await ui.alert('bad')}catch(e){if(!String(e).includes(name))throw e;return true}throw Error('missing gate')};
 let n=0;
 const list=defineList({url,parse:async()=>{
 if(++n===1)throw Error('first');
 return {page:{items:[{id:'1'}],guard:await guarded('parse')}}},
 actions:[{run(){return list.main.load()}},{async run(){await Promise.resolve();await http.get(url);list.page.answer=await ui.prompt({title:'hello'})}}]});
 list.source.after(list.main,()=>({url,parse:()=>({page:{success:n}})}));
 http.configure({baseURL:root,beforeRequest:async r=>{await guarded('beforeRequest');return r},afterResponse:async d=>{await guarded('afterResponse');return d}});
 return list;
 });
 ''');
  try {
    check(
      'failure',
      gates.current!.items.isEmpty &&
          gates.dialogs.isEmpty &&
          gates.current!.status['main'].contains('first'),
    );
    await gates.send('retry', {'kind': 'main'});
    await gates.send('ruleAction');
    check(
      'first-success',
      gates.current!.fields['success'] == 2 &&
          gates.current!.fields['guard'] == true,
    );
    await gates.send('ruleAction', {'index': 1});
    check('permission', gates.dialogs.single['kind'] == 'prompt');
    await gates.send('dialogResult', {
      'dialogId': gates.dialogs.removeAt(0)['dialogId'],
      'value': '',
    });
    check('prompt-empty', gates.current!.fields['answer'] == '');
  } finally {
    await gates.close();
  }
  await output.writeAsString(evidence.map(jsonEncode).join('\n'));
}
