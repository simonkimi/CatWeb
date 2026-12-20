import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/js_runtime/client.dart';
import 'package:catweb/data/js_runtime/images.dart';
import 'package:catweb/src/rust/api/js_runtime.dart' as native;
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

/// Dedicated loopback listener. Fixture bytes never enter the client image map.
class HttpReplay {
  HttpReplay._(this.root, this.server, this.installation);
  final Directory root;
  final HttpServer server;
  final native.InstallationSession installation;
  final records = <RecordData>[];
  String get origin => 'http://127.0.0.1:${server.port}';
  late final JsRuntimeClient client;
  JsRuntimeClient? _active;
  static Future<HttpReplay> open(
    String sdk,
    String site,
    String fixtures,
    String images, {
    HttpClient Function()? httpClient,
    bool failComments = false,
  }) async {
    final watch = Stopwatch()..start();
    final root = await Directory.systemTemp.createTemp('cw-http-');
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    const old = 'https://fixture.invalid';
    final id = const Uuid().v4();
    final installation = await native.openInstallation(
      uuid: id,
      directory: root.path,
      connect: ['127.0.0.1'],
      cookies: false,
    );
    final run = HttpReplay._(root, server, installation);
    final routes =
        jsonDecode(fixtures.replaceAll(old, run.origin)) as RecordData;
    final png = jsonDecode(images) as RecordData;
    server.listen((req) async {
      final path = req.uri.toString();
      final response = req.response;
      final picture =
          png[old + path.replaceFirst('/full/', '/img/')] as String?;
      final raw = routes[path] as String?;
      final html = path.startsWith('/s/')
          ? raw?.replaceAll('/img/', '/full/')
          : raw;
      final bytes = picture == null
          ? utf8.encode(html ?? '')
          : base64Decode(picture);
      response.headers.contentType = picture == null
          ? ContentType.html
          : ContentType('image', 'png');
      if (picture == null && html == null) response.statusCode = 404;
      if (failComments && path.startsWith('/prototype/comments/')) {
        response.statusCode = 503;
      }
      run.records.add({
        'type': 'server',
        'actionId': run._active?.lastAction ?? 2,
        'method': req.method,
        'url': run.origin + path,
        'status': response.statusCode,
        'bytes': bytes.length,
        if (picture != null) 'sha256': sha256.convert(bytes).toString(),
      });
      response.add(bytes);
      await response.close();
    });
    final downloads = InstallationImages(
      installation,
      id,
      root,
      client: httpClient,
    );
    run.client = await JsRuntimeClient.create(
      sdk,
      site.replaceAll(old, run.origin),
      '{}',
      '{}',
      installation: installation,
      downloads: downloads,
      measure: true,
      origin: run.origin,
    );
    run._active = run.client;
    run.client.events.add({
      'type': 'httpBoot',
      'elapsedUs': watch.elapsedMicroseconds,
      'rss': ProcessInfo.currentRss,
    });
    return run;
  }

  Future<void> save(File file) async {
    await client.painted;
    final stats = jsonDecode(
      await native.installationStats(installation: installation),
    ) as RecordData;
    client.events.addAll(records);
    client.events.addAll(client.downloads!.records);
    client.events.add({
      'type': 'sessionStats',
      ...stats,
      'rss': ProcessInfo.currentRss,
      'peak': ProcessInfo.maxRss,
    });
    await client.close();
    client.events.add(await client.terminal.future);
    await file.writeAsString(client.jsonLines);
  }

  Future<void> close() async {
    await client.close();
    await native.releaseInstallation(installation: installation);
    installation.dispose();
    await server.close(force: true);
    await root.delete(recursive: true);
  }
}
