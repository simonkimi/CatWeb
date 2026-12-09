import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/site_runtime/ehentai_debug_definition.dart';

/// 把当前 E-Hentai 调试规则写成 `build/ehentai.json`。
///
/// 在项目根目录运行：`dart run tool/export_ehentai_rule.dart`
void main() {
  final definition = buildEhentaiDebugDefinition('ehentai');
  final encoded = const JsonEncoder.withIndent('  ')
      .convert(definition.toJson());
  final output = File('build/ehentai.json');
  output.parent.createSync(recursive: true);
  output.writeAsStringSync('$encoded\n');
  stdout.writeln(output.path);
}
