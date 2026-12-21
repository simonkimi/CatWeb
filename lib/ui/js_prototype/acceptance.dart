// Shared live desktop and Widget-test driver. All business mutations go through the rule.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:catweb/data/js_runtime/client.dart';
import 'package:crypto/crypto.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'http_replay.dart';
import 'network_checks.dart';
import 'front_checks.dart';
import 'demo.dart';
import 'phase6_checks.dart';
import 'offline_panel.dart';
import 'restart_check.dart';
part 'benchmark.dart';

void require(bool ok, String detail) {
  if (!ok) throw StateError(detail);
}

String sample(String source, bool large) {
  if (!large) return source;
  final routes = jsonDecode(source) as RecordData;
  String html(int first, int last) =>
      '<html><body>${[for (var n = first; n <= last; n++) '<div class="gl1t"><div class="gl3t"><a href="/g/${n == 2 ? 1 : n}/demo$n/"><img src="/img/101.png"><span class="glink">作品 $n</span></a></div></div>', if (first == 1) '<a id="unext" href="/favorites.php?next=1001">下一页</a>'].join()}</body></html>';
  routes['/favorites.php'] = html(1, 1000);
  routes['/favorites.php?next=1001'] = html(1001, 1050);
  return jsonEncode(routes);
}

const cases = [
  '2.1',
  '2.2',
  '2.3',
  '2.3-direct',
  '2.4-first',
  '2.4-hidden',
  '2.4-fail',
  '2.4-cancel',
  '2.4-held',
  '2.5',
  '2.6-append',
  '2.6-favorite',
  '2.6-comments',
];
typedef AsyncWork = Future<void> Function(Future<void> Function());

class Replay {
  Replay(this.c, this.key, this.frame, this.work, this.tap, this.shot);
  final JsRuntimeClient c;
  final GlobalKey key;
  final Future<void> Function() frame;
  final AsyncWork work;
  final Future<void> Function(Offset) tap;
  final Future<void> Function(String) shot;
  JsPageStore get p => c.current!;
  List<RecordData> events(String t) =>
      c.events.where((e) => e['type'] == t).toList();
  List<RecordData> get reads => events('read');
  Iterable<Element> tree(Element e) sync* {
    yield e;
    final children = <Element>[];
    e.visitChildren(children.add);
    for (final child in children) {
      yield* tree(child);
    }
  }

  Iterable<Element> get visible {
    final pages = tree(key.currentContext! as Element);
    final current = pages.firstWhere(
      (e) => e.widget.key == ValueKey(p.id),
      orElse: () => throw StateError('missing page ${p.id}'),
    );
    return tree(current);
  }

  bool textIs(String title) =>
      visible.any((e) => e.widget is Text && (e.widget as Text).data == title);
  Element lookup(String name) =>
      (name == 'back' ? tree(key.currentContext! as Element) : visible)
          .firstWhere(
            (e) => e.widget.key == ValueKey(name),
            orElse: () => throw StateError('missing $name on ${p.kind}'),
          );
  void picture(String type, String file) {
    final path = type == 'image' && c.downloads != null ? 'full' : 'img';
    final url = '${c.origin}/$path/$file.png';
    final element = lookup('$type-$url');
    final img = tree(element).map((e) => e.widget).whereType<Image>().single;
    final provider = img.image;
    final bytes = provider is FileImage
        ? provider.file.readAsBytesSync()
        : (provider as MemoryImage).bytes;
    if (c.downloads == null) {
      require(identical(bytes, c.images[url]), 'wrong $file');
    }
    if (c.downloads != null) {
      require((provider is FileImage) == (type == 'image'), 'wrong transport');
    }
    if (c.downloads != null) {
      c.events.add({
        'type': 'picture',
        'sha256': sha256.convert(bytes).toString(),
        'actionId': c.lastAction,
        'url': url,
        'bytes': bytes.length,
      });
    }
  }

  void log(String step) {
    c.events.add({
      'type': 'ui',
      'at': c.clock.elapsedMicroseconds,
      'actionId': c.lastAction,
      'step': step,
      'instanceId': p.id,
      'kind': p.kind,
      'count': p.items.length,
      'position': p.config['selected'],
      'title': p.fields['title'],
      'pending': c.pending.keys.toList(),
    });
  }

  Future<void> step(String name, Future<void> Function() action) async {
    final before = c.lastAction;
    print('step $name');
    await action();
    require(c.lastAction == before + 1, '$name did not dispatch once');
    await work(() async {
      final stop = Stopwatch()..start();
      while (!c.events.any(
        (e) => e['type'] == 'actionDone' && e['actionId'] == c.lastAction,
      )) {
        if (stop.elapsed.inSeconds > 60) throw StateError('no marker');
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
      await c.idle;
    });
    await paint();
    require(c.failure == null, '$name ${c.failure}');
    log(name);
  }

  Future<void> click(String name) async {
    final e = lookup(name);
    if (name != 'back') {
      await Scrollable.ensureVisible(
        e,
        duration: Duration.zero,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
      await frame();
    }
    final box = e.renderObject! as RenderBox;
    await step(
      name,
      () => tap(box.localToGlobal(box.size.center(Offset.zero))),
    );
  }

  Future<void> cmd(String name, String type, [RecordData args = const {}]) =>
      step(name, () => work(() => c.send(type, args)));
  Future<void> hold(String kind) =>
      cmd('hold-$kind', 'fixtureControl', {'action': 'hold', 'kind': kind});
  int pending(String kind, [String suffix = '']) =>
      c.pending.values.singleWhere(
        (e) => e['kind'] == kind && e['url'].endsWith(suffix),
      )['requestId'];
  Future<void> release(
    String kind, {
    String suffix = '',
    bool fail = false,
    bool defer = false,
  }) => cmd('${fail ? 'fail' : 'release'}-$kind$suffix', 'fixtureControl', {
    'action': fail ? 'fail' : 'release',
    'requestId': pending(kind, suffix),
    'holdBatch': defer,
  });
  Future<void> row(int number) async {
    final scroll = visible
        .map((e) => e)
        .whereType<StatefulElement>()
        .map((e) => e.state)
        .whereType<ScrollableState>()
        .firstWhere((s) => s.position.axis == Axis.vertical);
    scroll.position.jumpTo(
      ((number - 1) * 128.0).clamp(0.0, scroll.position.maxScrollExtent),
    );
    await frame();
    final title = '作品 $number';
    require(textIs(title), 'row $number');
    final box = lookup('row-${number - 1}').renderObject! as RenderBox;
    final center = box.localToGlobal(box.size.center(Offset.zero));
    require(
      (Offset.zero & MediaQuery.sizeOf(scroll.context)).contains(center),
      'off screen $number',
    );
    log('scroll-$number');
  }

  Future<void> paint() async {
    await frame();
    if (c.downloads != null) {
      await work(() => c.painted);
      await frame();
    }
  }

  Future<void> run(String id) async {
    await paint();
    require(c.failure == null, 'launch ${c.failure}');
    log('first');
    final list = p;
    if (id == '2.6-append' || id == '2.6-favorite') {
      require(p.items.length == 1000 && textIs('1000 项'), 'initial 1000');
      final original = jsonEncode(p.items);
      final initial = events('wire').last['raw'] as String;
      await row(1);
      if (id == '2.6-append') {
        await row(1000);
        await click('next');
        require(
          p.items.length == 1050 &&
              textIs('1050 项') &&
              jsonEncode(p.items.take(1000).toList()) == original,
          'old rows changed',
        );
        for (final n in [1, 1000, 1001, 1050]) {
          await row(n);
        }
      } else {
        await click('favorite');
        require(
          p.items[0]['id'] == p.items[1]['id'] &&
              p.items[0]['favorite'] == true &&
              p.items[1]['favorite'] != true &&
              p.items.length == 1000,
          'favorite identity',
        );
        require(
          (tree(lookup('favorite'))
                      .map((e) => e.widget)
                      .whereType<Icon>()
                      .single
                      .icon ==
                  Icons.favorite) &&
              (lookup('marker-1').widget as Icon).icon != Icons.favorite,
          'icons',
        );
        require(
          initial == events('wire')[1]['raw'] &&
              !initial.contains('"favorite":true'),
          'aliased history',
        );
      }
      await shot(id);
      return;
    }
    require(
      textIs('星河') && textIs('风景') && list.items.length == 3,
      'first screen',
    );
    if (id == '2.1') {
      require(reads.single['url'].endsWith('/favorites.php'), 'all query');
      await click('category-0');
      require(
        textIs('风景精选') &&
            p.items.length == 2 &&
            reads.last['url'].endsWith('?favcat=0'),
        'category 0',
      );
      await click('category-null');
      require(
        textIs('风景') && reads.last['url'].endsWith('/favorites.php'),
        'return all',
      );
      final old = jsonEncode(p.items);
      await click('next');
      require(
        reads.last['url'].endsWith('?next=105') &&
            p.items.length == 5 &&
            textIs('5 项') &&
            jsonEncode(p.items.take(3).toList()) == old &&
            events('parse').length == 4,
        'pagination',
      );
      await shot(id);
      return;
    }
    final delay = id == '2.2' || id == '2.4-first';
    if (delay) await hold('gallery');
    await click('row-1');
    final gallery = p;
    if (delay) {
      require(
        textIs('星河') &&
            !textIs('阅读') &&
            c.pending[pending('gallery')]!['url'].endsWith(
              '/g/102/demo102/?p=0',
            ),
        'initial',
      );
      picture('cover', '102');
      if (id == '2.2') await shot('initial');
      if (id == '2.4-first') {
        await release('comments');
        require(
          textIs('星河的独立评论') && textIs('加载中…') && textIs('星河'),
          'early comments',
        );
      }
      await release('gallery');
    }
    require(
      p == gallery &&
          textIs('星河 · 作品详情') &&
          textIs('阅读') &&
          c.stores.length == 2,
      'gallery',
    );
    picture('cover', 'detail102');
    if (id == '2.2' || id == '2.4-first') {
      if (id == '2.4-first') require(textIs('星河的独立评论'), 'lost comments');
      await shot(id);
      return;
    }
    if (id == '2.4-fail') {
      await release('comments', fail: true);
      require(
        textIs('阅读') &&
            p.status['comments'].toString().contains(
              c.downloads == null ? '模拟请求失败' : 'HTTP 503',
            ),
        'failure',
      );
      await click('read');
      picture('image', '102-1');
      return;
    }
    if (id == '2.4-cancel' || id == '2.4-held') {
      final r = c.pending[pending('comments')]!;
      if (id == '2.4-held') await release('comments', defer: true);
      await click('back');
      await click('row-0');
      final before = jsonEncode(p.fields);
      if (id == '2.4-held') {
        await cmd('deliver-old-batch', 'flushHeld');
        require(
          events('discarded').any(
            (e) => e['reason'] == 'disposed' && e['instanceId'] == gallery.id,
          ),
          'missing Dart discard',
        );
      } else {
        await cmd('deliver-old-response', 'respond', {
          'requestId': r['requestId'],
          'url': r['url'],
        });
        require(
          events('discarded').any((e) => e['reason'] == 'cancelled'),
          'missing SDK discard',
        );
      }
      require(
        before == jsonEncode(p.fields) && textIs('山岚 · 作品详情'),
        'late A affected B',
      );
      await shot(id);
      return;
    }
    if (id == '2.5') {
      await click('batch');
      require(
        textIs('星河 · 同步修改') && c.pending.isNotEmpty,
        'not visible before await',
      );
      picture('cover', '105');
      await shot('before-error');
      await release('comments');
      require(
        events('diagnostic').single['message']
                .contains('PHASE2_AFTER_COMMENTS') &&
            textIs('星河 · 同步修改'),
        'rollback',
      );
      picture('cover', '105');
      await shot(id);
      return;
    }
    if (id == '2.6-comments') {
      final before = jsonEncode({...p.fields}..remove('comments'));
      double offset() => visible
          .whereType<StatefulElement>()
          .map((e) => e.state)
          .whereType<ScrollableState>()
          .first
          .position
          .pixels;
      final old = offset();
      await release('comments');
      require(
        textIs('星河的独立评论') &&
            before == jsonEncode({...p.fields}..remove('comments')) &&
            offset() == old,
        'comments changed body',
      );
      await shot(id);
      return;
    }
    if (id == '2.4-hidden') {
      await click('read');
      await release('comments');
      require(
        !gallery.visible &&
            gallery.fields['comments'] != null &&
            p.kind == 'reader',
        'hidden',
      );
      await click('back');
      require(textIs('星河的独立评论'), 'return');
      return;
    }
    if (id == '2.3-direct') {
      await click('thumb-1');
      picture('image', '102-2');
      return;
    }
    await click('more');
    final reader = p;
    require(
      p.items.length == 3 &&
          events('requestTrace').where((e) => e['state'] == 'hit').length ==
              1 &&
          reads.where((e) => e['url'].endsWith('p=0')).length == 1 &&
          events('parse')
                  .where((e) => [gallery.id, p.id].contains(e['instanceId']))
                  .length ==
              2,
      'cache',
    );
    await click('next');
    require(
      gallery.fields['previews'].length == 3 &&
          p.items.length == 5 &&
          events('requestTrace')
              .every((e) => e['kind'] != 'image' && !e['url'].contains('/s/')),
      'preview',
    );
    await shot('preview');
    await hold('image');
    await click('thumb-3');
    await click('nextImage');
    await click('prevImage');
    await release('image', suffix: '-5');
    require(
      textIs('4 / 5') &&
          p.items[3]['image'] == null &&
          p.items[4]['image'] != null &&
          visible.every((e) => e.widget is! Image),
      'race',
    );
    await release('image', suffix: '-4');
    picture('image', '102-4');
    await click('preview');
    await click('resume');
    require(
      reader == p &&
          textIs('4 / 5') &&
          reads.where((e) => e['url'].contains('/g/')).length == 2,
      'reader position',
    );
    picture('image', '102-4');
    await shot(id);
  }
}

Future<void> runDesktop(
  String sdk,
  String site,
  String fixtures,
  String images,
  String parsers,
  String full,
  String safe,
  String jm,
) async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await Directory.systemTemp.createTemp('catweb-phase2-');
  stdout.writeln('PHASE2_DIR=${dir.path}');
  try {
    require(kProfileMode, 'requires Profile');
    await RustLib.init();
    final restart = Platform.environment['CATWEB_RESTART'];
    if (restart != null) {
      final folder = restart == 'start' ? dir : Directory(restart);
      final result = await restartCheck(
        sdk,
        jm,
        images,
        folder,
        restart != 'start',
      );
      stdout.writeln('RESTART_RESULT=${jsonEncode(result)}');
      await stdout.flush();
      exit(0);
    }
    int pointer = 1;
    int frameRetries = 0;
    Future<void> frame() async {
      final binding = WidgetsBinding.instance;
      binding.scheduleFrame();
      // macOS may drop a pending vsync while the test window changes visibility.
      // Re-request the same frame. Only a real post-frame callback completes it.
      final retry = Timer.periodic(const Duration(milliseconds: 250), (_) {
        frameRetries++;
        binding.scheduleWarmUpFrame();
      });
      try {
        await binding.endOfFrame.timeout(const Duration(seconds: 45));
      } finally {
        retry.cancel();
      }
    }

    Future<void> tap(Offset p) async {
      final n = ++pointer;
      GestureBinding.instance.handlePointerEvent(
        PointerDownEvent(pointer: n, position: p),
      );
      GestureBinding.instance.handlePointerEvent(
        PointerUpEvent(pointer: n, position: p),
      );
    }

    FlutterError.onError = (d) {
      stderr.writeln(d.exceptionAsString());
      stderr.writeln(d.stack);
      exit(2);
    };
    if (Platform.environment['CATWEB_BENCH'] == '1') {
      await benchmark(sdk, site, fixtures, images, frame, tap);
    }
    final http = Platform.environment['CATWEB_HTTP'] == '1';
    for (int round = 0; round <= (http ? 5 : 3); round++) {
      if (Platform.environment['CATWEB_PHASE6'] == '1') {
        await phase6Checks(
          sdk,
          full,
          safe,
          jm,
          fixtures,
          images,
          File('${dir.path}/$round-offline.jsonl'),
          display: (site, path) async {
            final key = GlobalKey();
            final decoded = Completer<void>();
            runApp(
              RepaintBoundary(
                key: key,
                child: MaterialApp(
                  home: Scaffold(
                    appBar: AppBar(title: Text('$site · 离线阅读')),
                    body: Center(
                      child: OfflinePicture(
                        path,
                        onDecoded: () {
                          if (!decoded.isCompleted) decoded.complete();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            );
            await decoded.future.timeout(const Duration(seconds: 15));
            await frame();
            if (round == 1) {
              final image =
                  await (key.currentContext!.findRenderObject()
                          as RenderRepaintBoundary)
                      .toImage();
              final png = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              image.dispose();
              await File('${dir.path}/offline-$site.png')
                  .writeAsBytes(png!.buffer.asUint8List());
            }
            runApp(const SizedBox.shrink());
            await frame();
            await FileImage(File(path)).evict();
          },
        );
      }
      if (Platform.environment['CATWEB_FRONT'] == '1') {
        final demo = await DemoSession.open(sdk, full, fixtures, images);
        try {
          final c = await demo.reload();
          final key = GlobalKey();
          runApp(
            RepaintBoundary(
              key: key,
              child: PrototypeApp(c, key: UniqueKey()),
            ),
          );
          final driver = Replay(c, key, frame, (fn) => fn(), tap, (_) async {});
          await driver.paint();
          await driver.click('row-1');
          await driver.click('action-0');
          require(c.dialogs.length == 1, 'missing favorite dialog');
          final choice = driver
              .tree(key.currentContext! as Element)
              .firstWhere(
                (e) =>
                    e.widget is ListTile &&
                    (e.widget as ListTile).title is Text &&
                    ((e.widget as ListTile).title as Text).data == '风景',
              );
          if (round == 1) {
            final image =
                await (key.currentContext!.findRenderObject()
                        as RenderRepaintBoundary)
                    .toImage();
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            image.dispose();
            await File('${dir.path}/favorite-dialog.png')
                .writeAsBytes(png!.buffer.asUint8List());
          }
          final box = choice.renderObject! as RenderBox;
          await driver.step(
            'choose-zero',
            () => tap(box.localToGlobal(box.size.center(Offset.zero))),
          );
          require(
            c.current!.fields['favoriteIndex'] == 0 &&
                driver.textIs('已收藏 · 风景'),
            'favorite result',
          );
          require(
            demo.records.where((r) => r['method'] == 'POST').length == 1,
            'unexpected writes',
          );
          await File('${dir.path}/$round-favorite.jsonl').writeAsString(
            [...c.events, ...demo.records].map(jsonEncode).join('\n'),
          );
        } finally {
          await demo.close();
        }
        await frontChecks(
          sdk,
          full,
          fixtures,
          images,
          File('${dir.path}/$round-front.jsonl'),
        );
      }
      if (http) {
        await networkChecks(
          sdk,
          parsers,
          File('${dir.path}/$round-checks.jsonl'),
        );
      }
      for (final id in cases) {
        stdout.writeln('REPLAY $round $id');
        final transport = http
            ? await HttpReplay.open(
                sdk,
                site,
                sample(fixtures, id == '2.6-append' || id == '2.6-favorite'),
                images,
                failComments: id == '2.4-fail',
              )
            : null;
        final c =
            transport?.client ??
            await JsRuntimeClient.create(
              sdk,
              site,
              sample(fixtures, id == '2.6-append' || id == '2.6-favorite'),
              images,
              measure: true,
            );
        final key = GlobalKey();
        runApp(
          RepaintBoundary(
            key: key,
            child: PrototypeApp(c, key: UniqueKey()),
          ),
        );
        await frame();
        Future<void> shot(String name) async {
          if (round != 1) return;
          await frame();
          final boundary =
              key.currentContext!.findRenderObject() as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 1);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          await File('${dir.path}/$name.png')
              .writeAsBytes(png!.buffer.asUint8List());
        }

        try {
          await Replay(c, key, frame, (fn) => fn(), tap, shot).run(id);
          final output = File('${dir.path}/$round-$id.jsonl');
          if (transport != null) {
            await transport.save(output);
          } else {
            await output.writeAsString(c.jsonLines);
          }
        } catch (e) {
          stderr.writeln(c.events.take(12));
          rethrow;
        }
        if (transport != null) {
          await transport.close();
        } else {
          await c.close();
        }
      }
    }
    await File('${dir.path}/frame-retries.json')
        .writeAsString(jsonEncode({'retries': frameRetries}));
    stdout.writeln('PHASE2_OK');
    await stdout.flush();
    exit(0);
  } catch (e, st) {
    stderr.writeln('$e\n$st');
    exit(1);
  }
}
