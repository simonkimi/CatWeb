import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';

import 'package:catweb/data/js_runtime/client.dart';
import 'package:crypto/crypto.dart';

import 'demo.dart';

Future<void> phase6Checks(
  String sdk,
  String eh,
  String safe,
  String jm,
  String fixtures,
  String images,
  File output, {
  Future<void> Function(String site, String path)? display,
}) async {
  final log = <RecordData>[];
  void check(String name, bool valid, [Object? details]) {
    if (!valid) throw StateError('$name $details');
    log.add({'type': 'check', 'name': name});
  }

  final probe = await DemoSession.open(sdk, eh, fixtures, images);
  try {
    final service = (await probe.reload()).downloads!;
    const path = '/original/90';
    final image = {'url': '${probe.origin}$path'};
    Future<RecordData> stats() async => await service.command({'op': 'stats'});
    probe.hold(path);
    final a = service.acquire(image, large: true, priority: 2);
    await probe.arrived.future.timeout(const Duration(seconds: 10));
    final b = service.acquire(image, large: true, priority: 0);
    await b.registered.timeout(const Duration(seconds: 10));
    final shared = await stats();
    check(
      'shared',
      shared['leases'] == 2 && shared['downloads'].single['priority'] == 0,
      shared,
    );
    await b.release().timeout(const Duration(seconds: 5));
    check('detach', (await stats())['downloads'].single['priority'] == 2);
    probe.release();
    await a.ready;
    final old = File(a.path!);
    final replacement = service.acquire(image, large: true, refresh: true);
    await replacement.ready;
    check(
      'pinned',
      await old.exists() &&
          replacement.path != a.path &&
          replacement.path != null,
    );
    await a.release();
    await replacement.release();
    await service.read(image);
    check(
      'disk',
      !await old.exists() &&
          service.records.last['source'] == 'disk' &&
          probe.records.where((r) => r['path'] == path).length == 2,
    );
    await service.read({...image, 'quality': 'rawImage'});
    check('quality', service.records.last['source'] == 'reqwest');
    probe.hold(path);
    final only = service.acquire(image, refresh: true);
    await probe.arrived.future.timeout(const Duration(seconds: 10));
    await only.release().timeout(const Duration(seconds: 5));
    check('cancel', (await stats())['pending'] == 0);
    probe.release();
    for (final test in ['html', 'expired', 'missing-transform']) {
      probe.failurePath = test == 'expired' ? path : null;
      final lease = service.acquire({
        'url': '${probe.origin}${test == 'html' ? '/favorites.php' : path}',
        if (test == 'missing-transform') 'transform': {'id': 'missing'},
      }, refresh: true);
      await lease.ready;
      final error = lease.failure.toString();
      check(
        test,
        lease.failure != null &&
            (test == 'html' ||
                error.contains(
                  test == 'expired' ? '410' : 'missing transformer',
                )),
        error,
      );
      await lease.release();
    }
    check('released', (await stats())['leases'] == 0);
    log.addAll(probe.records.map((r) => {...r, 'site': 'probe'}));
  } finally {
    await probe.close();
  }
  // A Reader can mutate its local business context without touching the list.
  final copyProbe = await DemoSession.open(
    sdk,
    safe
        .replaceFirst(
          'const __catweb_default = defineReader({ list: posts });',
          """
      const __catweb_default = defineReader({ list: posts });
      __catweb_default.on('dispose', () => {
        globalThis.__changed = (__catweb_default.main.pages.get(1)[0].context.tags='changed');
      });
    """,
        )
        .replaceFirst(
          'return __catweb_default;\n  });\n\n  // sites/safebooru/site.ts',
          """
      __catweb_default.on('show', () => {
        const row=__catweb_default.main.pages.get(1)?.[0];
        if (row) __catweb_default.config.probe=globalThis.__changed+':'+row.context.tags;
      });
      return __catweb_default;
    });
    // sites/safebooru/site.ts""",
        ),
    fixtures,
    images,
  );
  try {
    final c = await copyProbe.reload();
    final list = c.current!;
    await c.send('tapItem', {'itemKey': list.items.first['itemKey']});
    await c.idle;
    await c.send('dispose');
    await c.idle;
    check(
      'context-copy',
      list.config['probe'] == 'changed:sky' &&
          !c.events.any((e) => e['type'] == 'diagnostic'),
      list.config,
    );
  } finally {
    await copyProbe.close();
  }
  final standalone = await DemoSession.open(
    sdk,
    safe.replaceFirst('passPages: true', 'passPages: false'),
    fixtures,
    images,
  );
  try {
    final c = await standalone.reload();
    await c.send('query', {
      'query': {'keyword': 'gap'},
    });
    await c.idle;
    await c.send('loadNextPage');
    await c.idle;
    final list = c.current!;
    check(
      'empty-page',
      list.items.length == 100 &&
          list.pages[3]?.first['id'] == '101' &&
          list.config['totalPages'] == 4,
      list.config,
    );
    await c.send('tapItem', {'itemKey': list.items.last['itemKey']});
    await c.idle;
    final reader = c.current!;
    check(
      'no-transfer',
      reader.kind == 'reader' &&
          reader.items.length == 50 &&
          reader.config['selected'] == null &&
          standalone.records.last['pid'] == '0' &&
          standalone.records.last['tags'] == 'gap',
      reader.config,
    );
  } finally {
    await standalone.close();
  }
  for (final entry in {'eh': eh, 'safebooru': safe, 'jm': jm}.entries) {
    final demo = await DemoSession.open(sdk, entry.value, fixtures, images);
    try {
      final timer = Stopwatch()..start();
      final c = await demo.reload();
      final service = c.downloads!;
      JsPageStore page() => c.current!;
      Future<void> send(String name, [RecordData fields = const {}]) async {
        await c.send(name, fields);
        await c.idle;
      }

      Future<void> tap(int i) =>
          send('tapItem', {'itemKey': page().items[i]['itemKey']});
      check('${entry.key}.open', page().items.isNotEmpty, [
        page().status,
        c.events.where((e) => e['type'] == 'diagnostic').toList(),
      ]);
      final expected = switch (entry.key) {
        'eh' => 5,
        'jm' => 3,
        _ => 152,
      };
      if (entry.key == 'safebooru') {
        await send('query', {
          'query': {'keyword': 'sky'},
        });
        await send('loadNextPage');
        await send('loadNextPage');
        final list = page();
        check('three-pages', list.items.length == 150, list.status);
        final before = demo.records.length;
        await tap(119);
        check(
          'position',
          page().config['selected'] == 119 &&
              page().items[119]['id'] == '120' &&
              demo.records.length == before,
          page().config,
        );
        await send('loadNextPage');
        check(
          'reader-fourth',
          page().items.length == 152 &&
              demo.records.last['pid'] == '3' &&
              demo.records.last['tags'] == 'sky',
          demo.records.last,
        );
        await send('dispose');
        check('list-unchanged', page() == list && list.items.length == 150);
        await tap(119);
      } else if (entry.key == 'jm') {
        await send('openEntry', {'index': 1});
        await send('selectCategory', {'value': 'mv_w'});
        check('ranking', page().items.length == 2);
        await send('openEntry', {'index': 2});
        await send('query', {
          'query': {'keyword': '230000'},
        });
        check('redirect', page().items.single['id'] == '230000');
        await send('openEntry', {'index': 0});
        await tap(1);
        await send('openReader', {'index': 0});
        check('single', page().kind == 'reader' && page().items.length == 3, [
          page().status,
          page().fields,
          c.events.where((e) => e['type'] == 'diagnostic').toList(),
        ]);
        await send('dispose');
        await send('dispose');
        await tap(0);
        check(
          'comments',
          page().fields['comments']?.single['content'] == '本地评论',
          [
            page().status,
            c.events.where((e) => e['type'] == 'diagnostic').toList(),
            demo.records.take(18).toList(),
          ],
        );
        await send('chapter', {'index': 0});
        final previous = page();
        await send('switchChapter', {'index': 1});
        check(
          'chapter',
          previous != page() &&
              page().items.length == 3 &&
              page().offlineSource!['params']['id'] == '230003',
          page().status,
        );
      } else {
        await tap(1);
        await send('openReader', {'index': 0});
      }
      final source = {
        ...page().offlineSource!,
        'quality': entry.key == 'safebooru' ? 'rawImage' : 'image',
      };
      final item = page().items[page().config['selected'] ?? 0];
      final descriptor = <String, dynamic>{
        ...item[source['quality']] as RecordData,
        'quality': source['quality'],
      };
      final file = service.acquire(descriptor, large: true, priority: 0);
      await file.ready;
      check(
        '${entry.key}.file',
        file.path != null && file.bytes == null,
        file.failure,
      );
      final hash = sha256
          .convert(await File(file.path!).readAsBytes())
          .toString();
      if (entry.key == 'jm') {
        Future<String> pixels(Uint8List data) async {
          final codec = await ui.instantiateImageCodec(data);
          try {
            final frame = await codec.getNextFrame();
            try {
              final rgba = await frame.image.toByteData(
                format: ui.ImageByteFormat.rawRgba,
              );
              return sha256.convert(rgba!.buffer.asUint8List()).toString();
            } finally {
              frame.image.dispose();
            }
          } finally {
            codec.dispose();
          }
        }

        final samples = jsonDecode(images) as Map;
        final original = await pixels(base64Decode(samples.values.first));
        final input = await pixels(
          base64Decode(samples['https://fixture.invalid/jm-scrambled.png']),
        );
        final restored = await pixels(await File(file.path!).readAsBytes());
        log.add({
          'type': 'pixels',
          'original': original,
          'input': input,
          'restored': restored,
        });
        check(
          'transformed',
          input != original &&
              original == restored &&
              file.path!.endsWith('.png'),
          descriptor,
        );
      }
      await file.release();
      final before = demo.records.length;
      final expectedGate = switch (entry.key) {
        'eh' => '/img/102-2.png',
        'jm' => '/media/photos/230003/b.png',
        _ => '/original/1',
      };
      final switchSite = entry.key == 'safebooru';
      demo.hold(switchSite ? '/index.php' : expectedGate);
      var id = await service.command({'op': 'submit', 'source': source});
      Future<RecordData> until(Set<String> states) async {
        RecordData status = await service.command({'op': 'status', 'id': id});
        while (!states.contains(status['status'])) {
          if (status['status'] == 'failed' || status['status'] == 'complete') {
            throw StateError('$status');
          }
          status = await service.command({
            'op': 'watch',
            'id': id,
            'revision': status['revision'],
          });
        }
        return status;
      }

      if (switchSite) {
        await demo.arrived.future.timeout(const Duration(seconds: 20));
        await c.close();
        final other = await DemoSession.open(sdk, eh, fixtures, images);
        try {
          final front = await other.reload();
          final original = front.current!;
          demo.release();
          demo.hold(expectedGate);
          await demo.arrived.future.timeout(const Duration(seconds: 20));
          check(
            'switch-site',
            original == front.current &&
                original.items.isNotEmpty &&
                front.dialogs.isEmpty &&
                (await front.downloads!.command({
                  'op': 'list',
                }) as List).isEmpty,
          );
        } finally {
          await other.close();
        }
      }
      await Future.any([
        demo.arrived.future,
        until({'failed', 'paused'}).then((s) => throw StateError('$s')),
      ]).timeout(const Duration(seconds: 30));
      await service.command({'op': 'pause', 'id': id});
      final paused = await until({'paused'});
      check(
        '${entry.key}.paused',
        paused['total'] == expected &&
            paused['hooks'].join(',') == 'load,dispose',
        paused,
      );
      demo.release();
      await c.close();
      if (entry.key == 'eh') demo.failurePath = '/img/102-3.png';
      await service.command({'op': 'resume', 'id': id});
      if (entry.key == 'eh') {
        final failed = await until({'failed'});
        check(
          'failed-address',
          failed['completed'] == 2 && failed['error'].contains('410'),
          failed,
        );
        demo.failurePath = null;
        await service.command({'op': 'clear'});
        final old = id;
        final offset = demo.records.length;
        id = await service.command({'op': 'submit', 'source': source});
        await until({'complete'});
        await service.command({'op': 'delete', 'id': old});
        check(
          'reuse-files',
          demo.records
                  .skip(offset)
                  .where((r) => r['path'].startsWith('/img/'))
                  .map((r) => r['path'])
                  .join(',') ==
              '/img/102-3.png,/img/102-4.png,/img/102-5.png',
        );
      }
      final done = await until({'complete'});
      check('${entry.key}.complete', done['completed'] == expected, done);
      final after = demo.records.skip(before);
      if (entry.key == 'safebooru') {
        check(
          'scan-query',
          after.where((e) => e['pid'] != null).map((e) => e['pid']).join() ==
                  '0123' &&
              after
                  .where((e) => e['pid'] != null)
                  .every((e) => e['tags'] == 'sky'),
        );
      }
      if (entry.key == 'jm') {
        check(
          'scan-chapter',
          after.where((e) => e['path'] == '/chapter').single['id'] ==
                  '230003' &&
              after
                      .where((e) => e['path'] == '/chapter_view_template')
                      .length ==
                  1,
        );
      }
      if (entry.key == 'eh') {
        check(
          'scan-addresses',
          after.where((e) => e['path'].startsWith('/s/')).length == 10,
          after.toList(),
        );
      }
      await service.command({'op': 'clear'});
      await demo.server.close(force: true);
      final local = await service.command({
        'op': 'page',
        'id': id,
        'index': entry.key == 'safebooru' ? 119 : 0,
      });
      check(
        '${entry.key}.offline',
        local['sha256'] == hash &&
            local['path'] != file.path &&
            !await File(file.path!).exists(),
        local,
      );
      if (display != null) {
        await display(entry.key, local['path']);
        log.add({
          'type': 'render',
          'site': entry.key,
          'sha256': local['sha256'],
        });
      }
      await service.command({'op': 'delete', 'id': id});
      check('${entry.key}.deleted', !await File(local['path']).exists());
      done['elapsedUs'] = timer.elapsedMicroseconds;
      done.remove('source');
      log.add({...done, 'type': 'task', 'site': entry.key});
      log.addAll(demo.records.map((e) => {...e, 'site': entry.key}));
      log.addAll(service.records);
    } finally {
      await demo.close();
    }
  }
  await output.writeAsString(log.map(jsonEncode).join('\n'));
}
