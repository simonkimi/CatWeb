import 'dart:io';

import 'package:catweb/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:path/path.dart' as p;

/// Builds the matching bridge rather than silently testing an old native binary.
Future<void> initializeNativeLibrary() async {
  final result = await Process.run('cargo', [
    'build',
    '--locked',
    '--manifest-path',
    'rust/Cargo.toml',
  ]);
  if (result.exitCode != 0) {
    throw StateError(
      'Native test build failed:\n${result.stdout}\n${result.stderr}',
    );
  }
  final name = Platform.isWindows
      ? 'rust_lib_catweb.dll'
      : Platform.isMacOS
      ? 'librust_lib_catweb.dylib'
      : 'librust_lib_catweb.so';
  await RustLib.init(
    externalLibrary: ExternalLibrary.open(
      p.absolute('rust', 'target', 'debug', name),
    ),
  );
}
