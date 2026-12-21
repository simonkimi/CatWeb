import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/js_runtime/client.dart';
import 'package:catweb/data/js_runtime/images.dart';
import 'package:catweb/src/rust/api/dictionary.dart';
import 'package:catweb/src/rust/api/js_runtime.dart';
import 'package:uuid/uuid.dart';

/// Local-only acceptance probes shared by the debug and Profile entry points.
final samplePng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
);
Future<void> networkChecks(String sdk, String parsers, File output) async {
  final dir = await Directory.systemTemp.createTemp('site-checks-');
  final first = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final second = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  String origin(HttpServer s) => 'http://127.0.0.1:${s.port}';
  final base = origin(first);
  final records = <RecordData>[];
  final gates = <String, Completer<void>>{};
  final arrived = <String, Completer<void>>{};
  final clients = <JsRuntimeClient>[];
  final sessions = <InstallationSession>[];
  final counts = <String, int>{};
  final watch = Stopwatch()..start();
  String scenario = '';
  void check(bool ok, String label) {
    if (!ok) throw StateError('$scenario $label');
  }

  Future<void> run(String id, Future<void> Function() fn) async {
    final parent = scenario;
    scenario = id;
    final start = watch.elapsedMicroseconds;
    await fn().timeout(const Duration(seconds: 40));
    records.add({
      'type': 'check',
      'id': id,
      'elapsedUs': watch.elapsedMicroseconds - start,
      'passed': true,
    });
    scenario = parent;
  }

  void serve(HttpServer server) {
    server.listen((req) async {
      final path = req.uri.path;
      final n = counts.update(path, (n) => n + 1, ifAbsent: () => 1);
      final data = await req.fold<List<int>>([], (all, b) => all..addAll(b));
      final res = req.response;
      res.headers.contentType = ContentType.text;
      final log = {
        'type': 'server',
        'id': scenario,
        'server': server == first ? 1 : 2,
        'method': req.method,
        'path': path,
        'n': n,
      };
      records.add(log);
      bool has(String name) =>
          req.cookies.any((c) => c.name == name && c.value == 'fixture');
      void set(String name) =>
          res.headers.add('set-cookie', '$name=fixture; HttpOnly; Path=/');
      final entered = arrived[path];
      if (entered != null && !entered.isCompleted) entered.complete();
      if (gates.containsKey(path) && n == 1) await gates[path]!.future;
      switch (path) {
        case '/seed':
          set('doc');
          res.write('ok');
        case '/failed-image':
          set('failure');
          res.statusCode = 403;
        case '/mirror-image':
          if (server == first) {
            res.statusCode = 502;
          } else {
            res.add(samplePng);
          }
        case '/picture':
          if (!has('doc') ||
              req.headers.value('x-image') != 'one' ||
              req.headers.value('x-api') != null) {
            res.statusCode = 403;
          }
          set('picture');
          res.statusCode = 302;
          res.headers.set('location', '/pixels');
        case '/pixels':
          if (!has('picture')) res.statusCode = 403;
          set('returned');
          res.add(samplePng);
        case '/verify':
          res.write(has('returned') ? 'yes' : 'no');
        case '/external':
          res.statusCode = 302;
          res.headers.set('location', 'http://localhost:${first.port}/never');
        case '/redirect':
          res.statusCode = 307;
          res.headers.set('location', '/folder/doc');
        case '/folder/doc':
          res.headers.contentType = ContentType.html;
          res.write('<a href="child">a</a>');
        case '/post':
        case '/mirror':
          if (server == first) res.statusCode = 503;
          res.write('mirror');
        case '/fixed':
          res.statusCode = 503;
        case '/limit':
          res.statusCode = 429;
          res.headers.set('retry-after', '12');
        case '/page2':
          if (n == 1) res.statusCode = 503;
          res.write('page2');
        case '/echo':
          res.headers.contentType = ContentType.binary;
          res.add(data);
        case '/form':
          res.write(utf8.decode(data));
        case '/gb':
          res.headers.set('content-type', 'text/plain; charset=gbk');
          res.add([0xd6, 0xd0]);
        case '/bom':
          res.add([239, 187, 191, 65]);
        case '/json':
          res.headers.contentType = ContentType.json;
          res.write('{"content":[{"id":7,"name":"sample"}]}');
        case '/xml':
          res.headers.set('content-type', 'application/xml');
          res.write('<posts count="0"><post preview_url="/pic.jpg"/></posts>');
        default:
          res.write('$n');
      }
      log['status'] = res.statusCode;
      try {
        await res.close();
      } on IOException {
        log['cancelled'] = true;
      }
    });
  }

  serve(first);
  serve(second);
  Future<InstallationSession> open(String id, {bool grant = true}) async {
    final session = await openInstallation(
      uuid: id,
      directory: dir.path,
      connect: ['127.0.0.1'],
      cookies: grant,
    );
    sessions.add(session);
    return session;
  }

  final uuid = const Uuid().v4();
  final a = await open(uuid), b = await open(const Uuid().v4(), grant: false);
  Future<JsRuntimeClient> probe(
    String code, {
    InstallationSession? session,
    String url = '/start',
    String options = '',
    String intercept = '',
    bool wait = true,
  }) async {
    final c = await JsRuntimeClient.create(
      sdk,
      '''
 ${scenario == "4.4-A" || scenario == "4.5-B" ? parsers : ""}
 const {registerPage,defineSite,defineList,http,defineMirror,cookies,storage,dict,xml,html,json,Node}=__catweb;
 const root='$base';
 const mirrors=defineMirror([root,'${origin(second)}']);
 function assert(ok,why){if(!ok)throw Error(why)}
 async function rejects(fn,why){try{await fn()}catch(e){if(String(e).includes(why))return;throw e}throw Error("accepted "+why)}
 http.configure({baseURL:root,headers:{'X-API':'test'},$intercept});
 const page=registerPage('check.list.ts',()=>defineList({url:'$url',$options async parse(data,request){
 $code
 return {page:{items:[{id:'ok',title:'passed'}]}};
 }}));
 defineSite({entries:[{page}]});
 ''',
      '{}',
      '{}',
      measure: true,
      installation: session ?? a,
      awaitEntry: wait,
    );
    clients.add(c);
    records.add({'type': 'probe', 'id': scenario, 'runtime': c.runtimeId});
    if (wait) {
      check(
        c.current?.items.firstOrNull?['title'] == 'passed',
        '${c.current?.status} ${c.failure}',
      );
    }
    return c;
  }

  Future<void> gate(String path, int waiters) async {
    await arrived[path]!.future;
    while (true) {
      final stats = jsonDecode(await installationStats(installation: a));
      if (stats['waiters'] == waiters) return;
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
  }

  void hold(String path) {
    arrived[path] = Completer<void>();
    gates[path] = Completer<void>();
  }

  try {
    await run('4.1-A', () async {
      await probe(
        "assert(!('set-cookie' in request.headers),'raw header')",
        url: '/seed',
      );
      final images = InstallationImages(a);
      images.defaults['X-Image'] = 'default';
      final image = {
        'url': '$base/picture',
        'headers': {'x-image': 'one'},
      };
      final bytes = await images.read(image);
      check(base64Encode(bytes) == base64Encode(samplePng), 'image bytes');
      await probe("assert(data==='yes','image to document')", url: '/verify');
      check(
        await installationLogin(
          installation: a,
          url: base,
          names: ['doc', 'returned'],
        ),
        'login',
      );
      await run('4.3-E', () async {
        await images.read(image);
        check(counts['/pixels'] == 1, 'disk cache');
        await images.read(image, refresh: true);
        check(counts['/pixels'] == 2 && counts['/seed'] == 1, 'refresh');
      });
      final mirrored = await images.read({
        'url': {
          'mirrors': ['$base/', '${origin(second)}/'],
          'path': '/mirror-image',
        },
      });
      check(
        base64Encode(mirrored) == base64Encode(samplePng) &&
            counts['/mirror-image'] == 2,
        'reqwest mirror',
      );
      for (final target in ['$base/failed-image', '$base/external']) {
        var failed = false;
        try {
          await images.read({'url': target});
        } catch (_) {
          failed = true;
        }
        check(failed, 'image must fail');
      }
      check(
        await installationLogin(installation: a, url: base, names: ['failure']),
        'failed image cookie',
      );
      records.addAll(images.records);
      await images.close();
    });
    await run('4.1-B', () async {
      await probe("await storage.set('shared',123)");
      await probe(
        "assert(await storage.get('shared')===123&&data==='yes','shared')",
        url: '/verify',
      );
      await probe(
        "assert(await storage.get('shared')===undefined&&data==='no','isolation')",
        url: '/verify',
        session: b,
      );
    });
    await run('4.1-C', () async {
      hold('/slow');
      final c = await probe(
        "await http.get('/slow');await storage.set('nested',true);",
        wait: false,
      );
      await gate('/slow', 1);
      await c.send('hide');
      check(!c.current!.visible, 'worker blocked');
      await probe("assert(data==='1','fast')", url: '/fast');
      gates['/slow']!.complete();
      await c.idle;
      check(
        c.current!.items.length == 1 &&
            c.events
                    .where((e) => e['type'] == 'asyncStart')
                    .map((e) => e['operationId'])
                    .toSet()
                    .length ==
                1,
        'async scope',
      );
    });
    await run('4.2-A', () async {
      await probe("""
  await rejects(()=>http.get('http://localhost:${first.port}/never'),'connect denied');
  await rejects(()=>http.get('/never',{headers:{Host:'other'}}),'forbidden header');
  await rejects(()=>http.get('ftp://127.0.0.1/never'),'HTTP(S)');
  """);
    });
    await run('4.2-B', () async {
      await probe(
        """
  await rejects(()=>http.get('/change'),'connect denied');
  await rejects(()=>http.get('/external'),'connect denied');
  await rejects(()=>http.get(defineMirror(['http://localhost:${first.port}']).url('/never')),'connect denied');
  """,
        intercept:
            "async beforeRequest(q){await Promise.resolve();return q.url==='/change'?{...q,url:'http://localhost:${first.port}/never'}:q}",
      );
      check(counts['/never'] == null, 'unauthorized send');
    });
    await run('4.2-C', () async {
      await probe("""
  assert(await cookies.get('doc',root)===null,'HttpOnly visibility');
  await rejects(()=>cookies.remove('doc',root),'protected');
  await rejects(()=>cookies.set('doc','bad',root),'protected');
  await rejects(()=>http.get('/never',{headers:{Cookie:'bad'}}),'forbidden');
  await cookies.set('ordinary','fixture',root);
  assert(await cookies.has(['ordinary'],root),'ordinary');
  await cookies.remove('ordinary',root);
  assert(!(await cookies.has(['ordinary'],root)),'remove');
  """);
      await probe(
        "await rejects(()=>cookies.get('ordinary',root),'grant required')",
        session: b,
      );
    });
    await run('4.3-A', () async {
      await probe("""
  for(let i=0;i<2;i++){
   await http.get('/off',{cacheKey:'only'});
   await http.post('/uncached',{cache:30});
   await http.post('/cached',{cache:30,cacheKey:'post'});
   await http.get('/get',{cache:30});
  }
  await http.get('/get',{cache:30,refresh:true});
  assert(await http.get('/get',{cache:30})==='2','refresh');
  """);
      await probe(
        "assert(await http.get('/get',{cache:30})==='3','separate cache')",
        session: b,
      );
      check(
        counts['/off'] == 2 &&
            counts['/uncached'] == 2 &&
            counts['/cached'] == 1 &&
            counts['/get'] == 3,
        'cache counts',
      );
      hold('/refresh');
      final old = await probe(
        '',
        url: '/refresh',
        options: 'cache:60,',
        wait: false,
      );
      await gate('/refresh', 1);
      await probe(
        "assert(await http.get('/refresh',{cache:60,refresh:true})==='2','newer')",
      );
      gates['/refresh']!.complete();
      await old.idle;
      await probe(
        "assert(await http.get('/refresh',{cache:60})==='2','old replaced new')",
      );
    });
    await run('4.3-B', () async {
      hold('/same');
      final shared = await probe(
        """
  const pair=await Promise.all(['a','b'].map(tag=>http.get('/same',{cache:60,context:{tag}})));
  assert(pair.join('')==='ab','interceptor contexts');
  """,
        intercept: 'async afterResponse(data,r){await Promise.resolve();return r.context.tag??data}',
        wait: false,
      );
      await gate('/same', 2);
      final other = await probe(
        '',
        url: '/same',
        options: 'cache:60,',
        wait: false,
      );
      await gate('/same', 3);
      await other.send('dispose');
      await gate('/same', 2);
      gates['/same']!.complete();
      await shared.idle;
      check(shared.current!.items.length == 1 && counts['/same'] == 1, 'merge');
      hold('/cancel');
      final orphan = await probe(
        '',
        url: '/cancel',
        options: 'cache:60,',
        wait: false,
      );
      await gate('/cancel', 1);
      await orphan.close();
      await gate('/cancel', 0);
      gates['/cancel']!.complete();
      await probe(
        "assert(data==='2','cancel cached')",
        url: '/cancel',
        options: 'cache:60,',
      );
    });
    await run('4.3-C', () async {
      await probe("""
  await http.get(mirrors.url('/mirror'));await http.get(mirrors.url('/mirror'));
  try{await http.get(mirrors.url('/limit'));throw Error('missing limit')}catch(e){assert(e.response.status===429&&e.response.headers['retry-after']==='12','limit')}
  """);
      check(counts['/mirror'] == 3 && counts['/limit'] == 1, 'rotation');
    });
    await run('4.3-D', () async {
      await probe("""
  await rejects(()=>http.post('/fixed',{body:'body'}),'503');
  await http.post(mirrors.url('/post'),{body:{one:1}});
  """, session: b);
      check(counts['/fixed'] == 1 && counts['/post'] == 2, 'POST');
    });
    await run('4.4-A', () async {
      await probe("""
  assert(request.url.endsWith('/folder/doc')&&data.querySelector('a').url('href')===root+'/folder/child','final URL');
  assert(await http.get('/gb')==='中'&&await http.get('/bom')==='A','encoding');
  for(const bytes of [[],[0,255,128,0]]){
   const copy=await http.post('/echo',{body:new Uint8Array(bytes),format:'bytes'});
   assert(copy instanceof Uint8Array&&copy.join()===bytes.join(),'binary');
  }
  assert(await http.post('/form',{headers:{'Content-Type':'application/x-www-form-urlencoded'},body:{p:0,q:false}})==='p=0&q=false','form');
  const listing=samples.parseListing(await http.get('/json'));
  assert(listing.items[0].title==='sample'&&listing.items[0].cover.url.path==='/media/albums/7_3x4.jpg','JM listing');
  const doc=await http.get('/xml');
  const result=samples.parsePosts(doc);
  assert(result.pagination.totalCount===0&&result.items[0].cover.url===root+'/pic.jpg','XML');
  assert(!('totalCount' in samples.parsePosts(xml.parse('<posts count="unknown"/>')).pagination),'unknown');
  await rejects(()=>http.get('/gb',{format:'json'}),'decode request');
  """, url: '/redirect');
    });
    await run('4.4-B', () async {
      await probe(r"""
  const doc=html.parse('<base href="/assets/"><p id="42">前<b>中</b>后</p><a href="pic">a</a>',{baseURL:root});
  const p=doc.querySelector('p');
  assert(p.xpathAll('text()').map(n=>n.textContent).join('')==='前后'&&p.xpathAll('.//text()').map(n=>n.textContent).join('')==='前中后','text order');
  assert(p.xpath('@id').nodeType===Node.ATTRIBUTE_NODE&&p.xpath('@id').textContent==='42'&&p.xpath('text()').getAttribute===undefined,'nodes');
  assert(p.xpathNumber('count(text())')===2&&p.xpathString('.')==='前中后'&&p.xpathBoolean('false()')===false,'scalars');
  assert(doc.querySelector('a').url('href')===root+'/assets/pic','base');
  assert(p.xpath('@missing')===null&&p.xpathAll('@missing').length===0,'missing');
  for(const call of [()=>p.xpath('count(text())'),()=>p.xpathAll('string(.)'),()=>p.xpath('false()'),()=>p.xpath('//*['),()=>p.querySelector('['),()=>json.query({},'$[')]){
    let failed=false;try{call()}catch(e){failed=e instanceof TypeError}assert(failed,'invalid query '+call)
  }
  for(const doc of [xml.parse('<posts count="unknown"/>'),xml.parse('<posts/>')])assert(doc.xpathNumber('/posts/@count')===undefined,'unknown');
  assert(json.query({a:[1,2]},'$.a[*]').join()==='1,2'&&json.query({},'$.a').length===0&&json.query({a:1},'$.a')[0]===1,'jsonpath');
  """);
    });
    await run('4.4-C', () async {
      final c = await probe(
        "if(request.page===1)return {page:{items:[{id:'ok',title:'passed'}],pagination:{nextUrl:'page2'}}};",
        options: "pagination:{type:'nextUrl'},",
      );
      await c.send('loadNextPage');
      await c.idle;
      check(
        c.current!.items.length == 1 &&
            c.current!.status['main'].toString().contains('503'),
        'retry state',
      );
      await c.send('retry');
      await c.idle;
      check(
        c.current!.items.length == 2 && counts['/page2'] == 2,
        'retry duplicate',
      );
    });
    await run('4.5-A', () async {
      await probe("""
  await storage.set('null',null);
  assert(await storage.has('null')&&await storage.get('null',5)===null&&await storage.get('none',5)===5,'null');
  await storage.set('obj',[1]);const copy=await storage.get('obj');copy.push(2);
  assert((await storage.get('obj')).length===1,'copy');
  await rejects(()=>storage.set('bad',{fn:()=>1}),'storage.bad.fn');
  await Promise.all([storage.set('both',[1,1]),storage.set('both',[2,2])]);
  const pair=await storage.get('both');assert(pair[0]===pair[1],'atomic');
  """);
      final reopened = await open(uuid);
      await probe(
        "assert(await storage.has('null')&&data==='yes','persistence')",
        session: reopened,
        url: '/verify',
      );
      await probe(
        "await storage.clear();assert((await storage.keys()).length===0,'clear')",
        session: b,
      );
      await probe("assert(await storage.has('shared'),'isolated clear')");
    });
    await run('4.5-B', () async {
      Future<void> bind(String value) async {
        final file = File('${dir.path}/dictionary.json');
        await file.writeAsString(
          jsonEncode({
            'version': 1,
            'tags': {'language:chinese': value},
          }),
        );
        final path = '${file.path}.db';
        await importDictionary(jsonPath: file.path, sqlitePath: path);
        await bindDictionary(
          installation: a,
          name: 'translate',
          path: path,
          table: 'tags',
        );
      }

      await bind('中文');
      final old = await probe("""
  const keys=['language:chinese','missing','language:chinese'];
  assert((await dict.getMany('translate',keys)).join('|')==='中文||中文','many');
  assert((await dict.search('translate','中',{field:'display',mode:'prefix'})).length===1,'search');
  assert((await dict.search('translate','chinese',{field:'raw',mode:'contains'})).length===1,'raw');
  assert(await dict.get('translate','Language:chinese')===null,'case');
  const list=await samples.parseItems(html.parse('<div class="gl1t"><div class="gl3t"><a href="/g/1/t/"><span class="glink">passed</span></a></div><span class="gt" title="language:chinese">chinese</span></div>'));
  assert(list.items[0].badges[0].display==='中文','EH tags');
  return {page:list};
  """);
      await bind('简体');
      await probe(
        "assert(await dict.get('translate','language:chinese')==='简体','replacement')",
      );
      check(
        old.current!.items.single['badges'][0]['display'] == '中文',
        'old display',
      );
      await bindDictionary(installation: a, name: 'translate', table: 'tags');
      final disabled = await probe(
        "assert(await dict.get('translate','language:chinese')===null,'disabled')",
      );
      check(
        disabled.events.any((e) => e['type'] == 'dictionaryUnavailable'),
        'dictionary diagnostic',
      );
    });
  } finally {
    for (final gate in gates.values) {
      if (!gate.isCompleted) gate.complete();
    }
    for (final c in clients) {
      records.addAll(
        c.events
            .where(
              (e) => const [
                'asyncStart',
                'asyncDone',
                'asyncDiscarded',
                'read',
                'requestTrace',
                'parse',
                'parseTime',
                'dictionaryUnavailable',
              ].contains(e['type']),
            )
            .map((e) => {...e, 'runtimeId': c.runtimeId}),
      );
      await c.close();
    }
    for (final s in sessions) {
      final stats = jsonDecode(await installationStats(installation: s));
      records.add({'type': 'resources', ...stats as RecordData});
      await releaseInstallation(installation: s);
      s.dispose();
    }
    await first.close(force: true);
    await second.close(force: true);
    await output.writeAsString(records.map(jsonEncode).join('\n'));
    await dir.delete(recursive: true);
  }
}
