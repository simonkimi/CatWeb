import 'site_definition.dart';

final sourceNamePattern = RegExp(r'^[a-zA-Z_][a-zA-Z0-9_.-]*$');

String selectorSource(ParserRule parser, String key, SelectorRule rule) {
  final selectors = parser.config.selectors;
  if (rule.source != null) return rule.source!.toLowerCase();
  final prefix = key.split('.').first;
  if (prefix != key &&
      const {
        'thumbnail',
        'group',
        'comment',
        'tag',
        'badge',
      }.contains(prefix)) {
    final collection = selectors[prefix]?.source;
    if (collection != null) return collection.toLowerCase();
  }
  if ((parser.kind == EndpointKind.list ||
          parser.kind == EndpointKind.autocomplete) &&
      !key.startsWith('extras[') &&
      !const {
        'item',
        'success',
        'failure',
        'nextPage',
        'totalCount',
        'pageCount',
        'countPerPage',
      }.contains(key)) {
    return selectors['item']?.source?.toLowerCase() ?? 'main';
  }
  return 'main';
}

List<String> selectorWarnings(SiteDefinition definition) {
  final warnings = <String>[];
  for (final endpoint in definition.endpoints) {
    final source = endpoint.source;
    final id = switch (source) {
      FetchEndpointSource(:final parserId) ||
      ParentEndpointSource(:final parserId) => parserId,
      ScriptEndpointSource() || DirectImageEndpointSource() => null,
    };
    if (id == null) continue;
    final parser = definition.parsers.firstWhere((p) => p.id == id);
    final formats = <String, DocumentFormat?>{'main': null};
    if (source is FetchEndpointSource) {
      formats['main'] = source.main.format;
      for (final entry in source.additional.entries) {
        formats[entry.key.toLowerCase()] = entry.value.format;
      }
    }
    final rules = {
      ...parser.config.selectors,
      for (final extra in parser.config.extras)
        'extras[${extra.id}]': extra.selector,
    };
    for (final entry in rules.entries) {
      final rule = entry.value;
      final name = selectorSource(parser, entry.key, rule);
      final label = '${endpoint.name} / ${parser.name} / ${entry.key}';
      if (!formats.containsKey(name)) {
        if (rule.source != null) {
          warnings.add('$label 找不到来源「${rule.source}」，将按节点缺失处理。');
        }
        continue;
      }
      if (rule.isEmpty) continue;
      final format = formats[name];
      if (format == null) continue;
      final supported = switch (rule.queryType) {
        SelectorQueryType.self => true,
        SelectorQueryType.css => format == DocumentFormat.html,
        SelectorQueryType.xpath => format != DocumentFormat.json,
        SelectorQueryType.jsonPath => format == DocumentFormat.json,
      };
      if (!supported ||
          (format == DocumentFormat.json &&
              rule.function == SelectorFunctionType.attribute)) {
        warnings.add('$label 的查询或属性与来源 $name 的 ${format.name} 格式不匹配。');
      }
    }
  }
  return warnings;
}
