import 'dart:io';

import 'package:catweb/data/js_runtime/client.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:catweb/ui/js_prototype/acceptance.dart';
import 'package:catweb/ui/js_prototype/app.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const lib = String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY');
  const dir = String.fromEnvironment('PHASE2_DIR');
  String read(String file) =>
      File('rules/phase0/dist/phase1/$file').readAsStringSync();
  group('phase2', skip: dir.isEmpty ? 'use verify:phase2' : false, () {
    setUpAll(() async {
      await RustLib.init(externalLibrary: ExternalLibrary.open(lib));
    });
    tearDownAll(RustLib.dispose);
    for (final id in cases) {
      testWidgets(id, (tester) async {
        final key = GlobalKey();
        final c = (await tester.runAsync(
          () => JsRuntimeClient.create(
            read('catweb.runtime.js'),
            read('eh.site.js'),
            sample(
              read('fixtures.json'),
              id == '2.6-append' || id == '2.6-favorite',
            ),
            read('images.json'),
            measure: true,
          ),
        ))!;
        await tester.pumpWidget(
          RepaintBoundary(key: key, child: PrototypeApp(c)),
        );
        Future<void> work(Future<void> Function() fn) async {
          await tester.runAsync(fn);
          final error = tester.takeException();
          if (error != null) throw error;
        }

        try {
          await Replay(
            c,
            key,
            () => tester.pump(const Duration(milliseconds: 16)),
            work,
            (p) => tester.tapAt(p),
            (_) async {},
          ).run(id);
          await work(() async {
            await File('$dir/$id.jsonl').writeAsString(c.jsonLines);
          });
        } finally {
          await tester.runAsync(c.close);
        }
      }, timeout: const Timeout(Duration(minutes: 4)));
    }
  });
}
