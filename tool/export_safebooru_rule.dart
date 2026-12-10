import 'dart:convert';
import 'dart:io';

import 'package:catweb/data/site_runtime/safebooru_definition.dart';

/// Run `dart run tool/export_safebooru_rule.dart` from the project root.
void main() {
  final definition = buildSafebooruDefinition('safebooru');
  final output = File('build/safebooru.json');
  output.parent.createSync(recursive: true);
  output.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(definition.toJson())}\n',
  );
  stdout.writeln(output.path);
}
