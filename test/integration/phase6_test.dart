import 'dart:io';

import 'package:catweb/ui/js_prototype/phase6_checks.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const path = String.fromEnvironment('PHASE6_DIR');
  test(
    '三站独立阅读与离线下载',
    () async {
      await RustLib.init(
        externalLibrary: ExternalLibrary.open(
          const String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY'),
        ),
      );
      String read(String name) =>
          File('rules/phase0/dist/phase1/$name').readAsStringSync();
      try {
        await phase6Checks(
          read('catweb.runtime.js'),
          read('full.site.js'),
          read('safebooru.site.js'),
          read('jm.site.js'),
          read('fixtures.json'),
          read('images.json'),
          File('$path/offline.jsonl'),
        );
      } finally {
        RustLib.dispose();
      }
    },
    skip: path.isEmpty,
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
