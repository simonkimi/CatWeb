import 'dart:convert';
import 'dart:io';

import 'package:catweb/ui/js_prototype/restart_check.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const path = String.fromEnvironment('PHASE6_RESTART');
  const recover = bool.fromEnvironment('RECOVER');
  test('真实进程重建', () async {
    await RustLib.init(
      externalLibrary: ExternalLibrary.open(
        const String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY'),
      ),
    );
    String read(String name) =>
        File('rules/phase0/dist/phase1/$name').readAsStringSync();
    final result = await restartCheck(
      read('catweb.runtime.js'),
      read('jm.site.js'),
      read('images.json'),
      Directory(path),
      recover,
    );
    print('RESTART_RESULT=${jsonEncode(result)}');
    // Deliberately skip graceful shutdown in the interrupted process.
    if (recover) RustLib.dispose();
  }, skip: path.isEmpty);
}
