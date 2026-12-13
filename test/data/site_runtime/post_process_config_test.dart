import 'dart:convert';

import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Existing v6 configs default to no script', () {
    final config = ParserConfig.fromJson({'format': 'html'});
    expect(config.postProcessScript, isEmpty);
  });

  test('Result script survives site export/import and format changes', () {
    const script = r'$arg.items = []; return $arg;';
    const definition = SiteDefinition(
      schemaVersion: SiteDefinition.currentSchemaVersion,
      meta: SiteMeta(id: 'test', name: 'Test', baseUrl: 'https://example.com/'),
      parsers: [
        ParserRule(
          id: 'list',
          kind: EndpointKind.list,
          config: ParserConfig(
            format: DocumentFormat.html,
            postProcessScript: script,
          ),
        ),
      ],
    );
    final compiled = const SiteCompiler().compileJson(
      jsonDecode(jsonEncode(definition.toJson())) as Map<String, dynamic>,
    );
    final config = compiled.parser('list').config;
    expect(config.postProcessScript, script);
    expect(config.withFormat(DocumentFormat.json).postProcessScript, script);
  });
}
