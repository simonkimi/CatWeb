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

/// An isolated EH installation. Only loopback is authorized.
class DemoSession {
  DemoSession._(
    this.sdk,
    this.site,
    this.server,
    this.root,
    this.id,
    this.installation,
    this.httpClient,
  );
  final String sdk, site, id;
  final HttpServer server;
  final Directory root;
  final native.InstallationSession installation;
  final HttpClient Function()? httpClient;
  bool audit = true;
  final records = <RecordData>[];
  String get origin => 'http://127.0.0.1:${server.port}';
  late final prefs = InstallationPreferences(installation, site, origin);
  JsRuntimeClient? current;
  bool failWrite = false, missingNote = false, failHome = false;
  String? favorite;
  static Future<DemoSession> open(
    String sdk,
    String site,
    String fixtures,
    String images, {
    HttpClient Function()? httpClient,
  }) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final root = await Directory.systemTemp.createTemp('catweb-eh-');
    final id = const Uuid().v4();
    final installation = await native.openInstallation(
      uuid: id,
      directory: root.path,
      connect: ['127.0.0.1'],
      cookies: true,
    );
    final demo = DemoSession._(
      sdk,
      site,
      server,
      root,
      id,
      installation,
      httpClient,
    );
    final routes = jsonDecode(
      fixtures.replaceAll('https://fixture.invalid', demo.origin),
    ) as RecordData;
    final pictures = jsonDecode(images) as RecordData;
    server.listen((req) async {
      final path = req.uri.path, res = req.response;
      final bytes = pictures['https://fixture.invalid$path'];
      String? html = routes[req.uri.toString()];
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
        html = 'ok';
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
      if (path != '/api.php') {
        res.headers.contentType = bytes == null
            ? ContentType.html
            : ContentType('image', 'png');
      }
      if (demo.audit) {
        demo.records.add({
          'type': 'server',
          'path': path,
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
    final images = InstallationImages(
      installation,
      id,
      root,
      client: httpClient,
    );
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
      site
          .replaceAll('https://api.e-hentai.org', origin)
          .replaceAll('https://e-hentai.org', origin),
      '{}',
      '{}',
      installation: installation,
      downloads: InstallationImages(installation, id, root, client: httpClient),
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
) async {
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  final session = await DemoSession.open(sdk, site, fixtures, images);
  session.audit = false;
  Future<void> show(RecordData? values) async {
    final client = await session.reload(values);
    runApp(
      PrototypeApp(
        client,
        key: UniqueKey(),
        reload: show,
        toggleSession: () async {
          await session.login(!await session.prefs.loggedIn);
          await show(null);
        },
      ),
    );
  }

  await show(null);
}
