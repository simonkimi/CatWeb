import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/js_runtime/images.dart';
import 'package:catweb/src/rust/api/js_runtime.dart' as native;

/// The first process exits with one completed image and two interrupted tasks.
/// The second process has no Reader code and must use the committed manifest.
Future<Map<String, dynamic>> restartCheck(
  String sdk,
  String jm,
  String images,
  Directory root,
  bool recover,
) async {
  final info = File('${root.path}/restart.json');
  final prior = recover ? jsonDecode(await info.readAsString()) : null;
  final server = await HttpServer.bind(
    InternetAddress.loopbackIPv4,
    prior?['port'] ?? 0,
    shared: true,
  );
  final origin = 'http://127.0.0.1:${server.port}';
  final mirror = await HttpServer.bind(
    InternetAddress.loopbackIPv4,
    prior?['mirror'] ?? 0,
    shared: true,
  );
  final first = 'http://127.0.0.1:${mirror.port}';
  const id = '00000000-0000-4000-8000-000000000006';
  final session = await native.openInstallation(
    uuid: id,
    directory: root.path,
    connect: ['127.0.0.1'],
    cookies: true,
  );
  final service = InstallationImages(session);
  final reads = <String>[];
  final png = base64Decode((jsonDecode(images) as Map).values.first);
  mirror.listen((req) async {
    reads.add('mirror${req.uri.path}');
    if (!recover) return;
    req.response.statusCode = 503;
    await req.response.close();
  });
  server.listen((req) async {
    final path = req.uri.path;
    reads.add(path);
    if (path == '/cookie') {
      req.response.cookies.add(Cookie('sample', 'fresh')..path = '/');
    } else if (!recover && path != '/one') {
      return;
    } else if (recover &&
        (path != '/two' ||
            !req.cookies.any(
              (e) => e.name == 'sample' && e.value == 'fresh',
            ))) {
      req.response.statusCode = 403;
    }
    req.response.add(png);
    await req.response.close();
  });
  final registration = jm
      .split('\n')
      .singleWhere((line) => line.startsWith('// transforms '));
  final code =
      '''
    const {registerPage,defineReader,defineSite,http}=__catweb;
    http.configure({baseURL:'$origin/'});
    registerPage('probe.reader.ts',async()=>{
      await Promise.resolve();
      const reader=defineReader({list:{url:'/',load:async()=>({page:{items:['one','two'].map(filename=>({image:{url:filename==='one'?'$origin/one':{mirrors:['$first','$origin'],path:'/two'}},context:{filename,chapterId:230003,scrambleId:220980}}))}})},transform:{id:'jm.restore'}});
      reader.on('show',()=>{throw Error('unexpected show')});
      reader.on('hide',()=>{throw Error('unexpected hide')});
      return reader;
    });
    registerPage('blocked.reader.ts',async()=>{
      await http.get('/blocked');
    });
    defineSite({entries:[]});
  ''';
  await service.command({
    'op': 'bind',
    'site':
        '$registration\n${recover ? "throw Error('Reader must not execute')" : code}',
    'sdk': sdk,
  });
  Future<String> submit(String reader) async => await service.command({
    'op': 'submit',
    'source': {
      'readerId': '$reader.reader.ts',
      'params': {},
      'query': {},
      'quality': 'image',
    },
  });
  Future<Map<String, dynamic>> wait(
    String task,
    bool Function(dynamic v) done,
  ) async {
    var s = await service.command({'op': 'status', 'id': task});
    while (!done(s)) {
      if (['failed', 'complete'].contains(s['status'])) {
        throw StateError(s.toString());
      }
      s = await service.command({
        'op': 'watch',
        'id': task,
        'revision': s['revision'],
      });
    }
    return s;
  }

  if (!recover) {
    final task = await submit('probe');
    await wait(task, (v) => v['completed'] == 1);
    final blocked = await submit('blocked');
    await wait(blocked, (v) => v['status'] == 'collecting');
    var denied = false;
    try {
      await service.command({'op': 'bind', 'site': '', 'sdk': ''});
    } catch (_) {
      denied = true;
    }
    if (!denied) throw StateError('updated while collecting');
    await info.writeAsString(
      jsonEncode({
        'port': server.port,
        'mirror': mirror.port,
        'task': task,
        'blocked': blocked,
      }),
      flush: true,
    );
    return {'pid': pid, 'completed': 1, 'blocked': denied, 'requests': reads};
  }
  final task = prior['task'];
  final paused = await service.command({'op': 'status', 'id': task});
  final failed = await service.command({
    'op': 'status',
    'id': prior['blocked'],
  });
  if (paused['status'] != 'paused' ||
      paused['completed'] != 1 ||
      failed['status'] != 'failed') {
    throw StateError('$paused $failed');
  }
  await service.read({'url': '$origin/cookie'});
  await service.command({'op': 'resume', 'id': task});
  final done = await wait(task, (v) => v['status'] == 'complete');
  if (done['completed'] != 2 || reads.join(',') != '/cookie,mirror/two,/two') {
    throw StateError('$done $reads');
  }
  await mirror.close(force: true);
  await server.close(force: true);
  await service.close();
  await native.releaseInstallation(installation: session);
  session.dispose();
  return {
    'pid': pid,
    'completed': 2,
    'requests': reads,
    'interrupted': failed['status'],
  };
}
