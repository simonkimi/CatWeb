import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/demo_sites/jmcomic_definition.dart';

/// 把禁漫天堂规则写成 `build/jmcomic.json`。
///
/// 在项目根目录运行：`dart run tool/export_jmcomic_rule.dart`
void main() {
  final definition = buildJmcomicDefinition('jmcomic');
  final encoded = const JsonEncoder.withIndent('  ')
      .convert(definition.toJson());
  final output = File('build/jmcomic.json');
  output.parent.createSync(recursive: true);
  output.writeAsStringSync('$encoded\n');
  stdout.writeln(output.path);
}
