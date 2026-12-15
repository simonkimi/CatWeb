import 'package:catweb/data/site_runtime/selector_sources.dart';

import 'dart:convert';

import 'package:catweb/data/demo_sites/jmcomic_definition.dart';
import 'package:catweb/data/site_runtime/request_resolver.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const compiler = SiteCompiler();
  final site = buildJmcomicDefinition('jmcomic');
  final album = site.endpoints.singleWhere((e) => e.id == 'jm-album');
  final fetch = album.source as FetchEndpointSource;
  const extra = AdditionalRequestRule(
    format: DocumentFormat.html,
    request: RequestRule(
      method: RequestMethod.post,
      url: '/extra',
      body: RequestBodyRule.text(r'${search}'),
    ),
  );
  EndpointRule page(Map<String, AdditionalRequestRule> additional) =>
      album.copyWith(source: fetch.copyWith(additional: additional));
  final example = page({'Comments': extra});
  final definition = site.copyWith(
    endpoints: [for (final e in site.endpoints) e == album ? example : e],
    parsers: [
      for (final p in site.parsers)
        p.id != fetch.parserId
            ? p
            : p.copyWith(
                config: p.config.copyWith(
                  selectors: {
                    for (final e in p.config.selectors.entries)
                      if (!e.key.startsWith('comment')) e.key: e.value,
                    'comment': const SelectorRule(
                      source: 'comments',
                      selector: '.comment',
                    ),
                    'comment.content': const SelectorRule(selector: '.content'),
                  },
                ),
              ),
    ],
  );
  final invalid = throwsA(isA<SiteCompileException>());
  test(
    'schema 8 round trip with inherited HTML and search in additional body',
    () {
      expect(RequestResolver.supportsSearch(album), isFalse);
      expect(RequestResolver.supportsSearch(example), isFalse);
      expect(
        compiler.compileJson(jsonDecode(jsonEncode(definition))).definition,
        definition,
      );
    },
  );
  test('reject schema 7 and version-only upgrades', () {
    final json = jsonDecode(jsonEncode(definition));
    expect(
      () => compiler.compileJson({...definition.toJson(), 'schemaVersion': 7}),
      invalid,
    );
    final source = json['endpoints'].firstWhere(
      (e) => e['id'] == album.id,
    )['source'];
    source['request'] = source.remove('main')['request'];
    expect(() => compiler.compileJson(json), invalid);
  });
  test('missing and mismatched sources only warn at final save', () {
    for (final additional in <Map<String, AdditionalRequestRule>>[
      {},
      {'comments': extra.copyWith(format: DocumentFormat.xml)},
    ]) {
      final draft = definition.copyWith(
        endpoints: [
          ...definition.endpoints,
          page(additional).copyWith(id: 'second'),
        ],
      );
      final saved = compiler
          .compileJson(jsonDecode(jsonEncode(draft)))
          .definition;
      expect(selectorWarnings(saved), isNotEmpty);
      expect(saved.parsers, draft.parsers);
    }
    expect(selectorWarnings(definition), isEmpty);
    expect(definition.parsers.first.config.toJson(), isNot(contains('format')));
    expect(fetch.main.format, DocumentFormat.json);
  });
  test('reject duplicate or invalid request names', () {
    for (final additional in <Map<String, AdditionalRequestRule>>[
      {'comments': extra, 'COMMENTS': extra},
      {'comments': extra, 'MAIN': extra},
      {'comments': extra, 'bad name': extra},
    ]) {
      expect(
        () => compiler.compile(
          definition.copyWith(
            endpoints: [
              ...definition.endpoints,
              page(additional).copyWith(id: 'second'),
            ],
          ),
        ),
        invalid,
      );
    }
  });
}
