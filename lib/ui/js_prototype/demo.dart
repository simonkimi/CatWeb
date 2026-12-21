import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/js_runtime/client.dart';
import 'package:catweb/data/js_runtime/images.dart';
import 'package:catweb/data/js_runtime/preferences.dart';
import 'package:catweb/src/rust/api/dictionary.dart';
import 'package:catweb/src/rust/api/js_runtime.dart' as native;
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:flutter/widgets.dart';
import 'package:uuid/uuid.dart';

import 'app.dart';
import 'offline_panel.dart';

/// An isolated sample installation. Only loopback is authorized.
class DemoSession {
  DemoSession._(
    this.sdk,
    this.site,
    this.server,
    this.root,
    this.id,
    this.installation,
  );
  final String sdk, site, id;
  final HttpServer server;
  final Directory root;
  final native.InstallationSession installation;
  bool audit = true;
  final records = <RecordData>[];
  String get origin => 'http://127.0.0.1:${server.port}';
  late final prefs = InstallationPreferences(installation, site, origin);
  JsRuntimeClient? current;
  bool failWrite = false, missingNote = false, failHome = false;
  String? favorite, gatePath, failurePath;
  Completer<void> arrived = Completer(), gate = Completer();
  void hold(String path) {
    gatePath = path;
    arrived = Completer();
    gate = Completer();
  }

  void release() {
    gatePath = null;
    if (!gate.isCompleted) gate.complete();
  }

  String get localSite => site.replaceAll(
    RegExp(
      r'https://(?:api\.)?e-hentai\.org|https://safebooru\.org|https://(?:www\.cdn[a-z]+|cdn-msp\d*\.jmapiproxy\d*|cdn-msp\d*\.jmdanjonproxy)\.[a-z]+',
    ),
    origin,
  );

  static Future<DemoSession> open(
    String sdk,
    String site,
    String fixtures,
    String images,
  ) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final root = await Directory.systemTemp.createTemp('catweb-eh-');
    final id = const Uuid().v4();
    final installation = await native.openInstallation(
      uuid: id,
      directory: root.path,
      connect: ['127.0.0.1'],
      cookies: true,
    );
    final demo = DemoSession._(sdk, site, server, root, id, installation);
    final routes = jsonDecode(
      fixtures.replaceAll('https://fixture.invalid', demo.origin),
    ) as RecordData;
    final pictures = jsonDecode(images) as RecordData;
    server.listen((req) async {
      final path = req.uri.path, res = req.response;
      var bytes = pictures['https://fixture.invalid$path'];
      String? html = routes[req.uri.toString()];
      final query = req.uri.queryParameters;
      final sample = pictures.values.first;
      if (path == '/index.php') {
        final pid = int.parse(query['pid']!);
        final count = query['tags'] == 'gap' && pid == 1
            ? 0
            : pid == 3
            ? 2
            : 50;
        html =
            '<posts count="152">${List.generate(count, (i) {
              final n = pid * 50 + i + 1;
              return '<post id="$n" preview_url="/thumb/$n" sample_url="/sample/$n" file_url="/original/$n" width="120" height="160" tags="sky" />';
            }).join()}</posts>';
        res.headers.contentType = ContentType(
          'application',
          'xml',
          charset: 'utf-8',
        );
      }
      if (path.startsWith('/media/')) {
        bytes = pictures['https://fixture.invalid/jm-scrambled.png'];
      } else if (RegExp(r'^/(thumb|sample|original)/').hasMatch(path)) {
        bytes = sample;
      }
      final aid = int.tryParse(query['id'] ?? '') ?? 230000;
      final jsonBody = switch (path) {
        '/categories/filter' => {
          'total': 2,
          'content': [
            {'id': 230000, 'name': '春山'},
            {'id': 230001, 'name': '云海'},
          ],
        },
        '/search' => {'redirect_aid': 230000, 'search_query': '春山'},
        '/album' => {
          'id': aid,
          'name': '春山',
          if (aid == 230000)
            'series': [
              {'id': 230002, 'name': '第一章'},
              {'id': 230003, 'name': '第二章'},
            ],
        },
        '/forum' => {
          'list': [
            {'username': '作者', 'content': '本地评论', 'addtime': 'today'},
          ],
        },
        '/chapter' => {
          'id': aid,
          'name': '第 $aid 章',
          'images': ['a.png', 'b.png', 'c.png'],
        },
        _ => null,
      };
      if (jsonBody != null) {
        html = jsonEncode(jsonBody);
        res.headers.contentType = ContentType.json;
      }
      if (path == '/chapter_view_template') html = 'var scramble_id = 220980;';
      if (demo.gatePath == path) {
        if (!demo.arrived.isCompleted) demo.arrived.complete();
        await demo.gate.future;
      }
      if (demo.failurePath == path) res.statusCode = 410;
      if (['/', '/popular', '/watched'].contains(path)) {
        html = routes['/favorites.php'];
      }
      if (path == '/api.php') {
        res.headers.contentType = ContentType.json;
        html = jsonEncode({
          'tags': {
            '1': {'ns': 'language', 'tn': 'chinese', 'mns': '语言', 'mtn': '中文'},
          },
        });
      }
      if (path.startsWith('/g/') && html != null) {
        html += '<table id="taglist"><tr><td class="tc">language:</td><td><div class="gt"><a href="/tag/language:chinese">chinese</a></div></td></tr></table>';
        if (demo.favorite != null) {
          html +=
              '<div id="fav"><div class="i" style="background-position:0px -${2 + 19 * int.parse(demo.favorite!)}px"></div></div>';
        }
      }
      if (path == '/session') {
        for (final name in ['ipb_member_id', 'ipb_pass_hash']) {
          res.cookies.add(
            Cookie(name, 'sample')
              ..httpOnly = false
              ..path = '/'
              ..maxAge = req.uri.query == 'on' ? 3600 : 0,
          );
        }
        bytes = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
      }
      bool? note;
      if (path == '/gallerypopups.php') {
        html =
            '${routes['/favorites.php']}${demo.missingNote ? '' : '<textarea name="favnote">sample note</textarea>'}';
        if (req.method == 'POST') {
          final data = Uri.splitQueryString(
            await utf8.decoder.bind(req).join(),
          );
          note = data['favnote'] == 'sample note';
          if (demo.failWrite) {
            res.statusCode = 503;
          } else {
            demo.favorite = data['favcat'] == 'favdel' ? null : data['favcat'];
            html = '<script>window.close()</script>';
          }
        }
      }
      if (path == '/favorites.php' && demo.failHome) res.statusCode = 503;
      if (bytes == null && html == null) res.statusCode = 404;
      if (path != '/api.php' && path != '/index.php' && jsonBody == null) {
        res.headers.contentType = bytes == null
            ? ContentType.html
            : ContentType('image', 'png');
      }
      if (demo.audit) {
        demo.records.add({
          'type': 'server',
          'path': path,
          if (query['pid'] != null) 'pid': query['pid'],
          if (query['tags'] != null) 'tags': query['tags'],
          if (query['id'] != null) 'id': query['id'],
          'method': req.method,
          'status': res.statusCode,
          'preserved': ?note,
          if (req.uri.queryParameters.containsKey('f_search'))
            'keyword': req.uri.queryParameters['f_search'],
        });
      }
      res.add(bytes == null ? utf8.encode(html ?? '') : base64Decode(bytes));
      await res.close();
    });
    final dict = File('${root.path}/dictionary.json');
    await dict.writeAsString(
      jsonEncode({
        'version': 1,
        'tags': {'language:chinese': '中文'},
      }),
    );
    final database = '${dict.path}.db';
    await importDictionary(jsonPath: dict.path, sqlitePath: database);
    await native.bindDictionary(
      installation: installation,
      name: 'translate',
      path: database,
      table: 'tags',
    );
    await demo.login(true);
    return demo;
  }

  Future<void> login(bool enabled) async {
    final images = InstallationImages(installation);
    try {
      await images.read({
        'url': '$origin/session?${enabled ? 'on' : 'off'}',
      }, refresh: true);
    } finally {
      await images.close();
    }
  }

  Future<JsRuntimeClient> reload([RecordData? settings]) async {
    if (settings != null) await prefs.save(settings);
    final values = await prefs.read(), logged = await prefs.loggedIn;
    await current?.close();
    final c = await JsRuntimeClient.create(
      'globalThis.__preferences=${jsonEncode(values)};globalThis.__loggedIn=$logged;\n$sdk',
      localSite,
      '{}',
      '{}',
      installation: installation,
      downloads: InstallationImages(installation),
      origin: origin,
      measure: audit,
    );
    c.preferences = values;
    c.display = await prefs.read(display: true);
    current = c;
    return c;
  }

  Future<void> close() async {
    await current?.close();
    release();
    await server.close(force: true);
    await native.releaseInstallation(installation: installation);
    installation.dispose();
    await root.delete(recursive: true);
  }
}

Future<void> launchDemo(
  String sdk,
  String site,
  String fixtures,
  String images,
  String safe,
  String jm,
) async {
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  final samples = {'EH': site, 'Safebooru': safe, 'JM': jm};
  final sessions = <String, DemoSession>{};
  var session = sessions['EH'] = await DemoSession.open(
    sdk,
    site,
    fixtures,
    images,
  );
  session.audit = false;
  Future<void> show(RecordData? values) async {
    final client = await session.reload(values);
    runApp(
      PrototypeApp(
        client,
        key: UniqueKey(),
        reload: show,
        offline: (_) => OfflinePanel(session, (key) async {
          await session.current?.close();
          session = sessions[key] ??= await DemoSession.open(
            sdk,
            samples[key]!,
            fixtures,
            images,
          );
          session.audit = false;
          await show(null);
        }),
        toggleSession: () async {
          await session.login(!await session.prefs.loggedIn);
          await show(null);
        },
      ),
    );
  }

  await show(null);
}
