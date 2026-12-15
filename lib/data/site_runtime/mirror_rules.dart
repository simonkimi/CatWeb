import 'selector_sources.dart';
import 'site_definition.dart';

final mirrorToken = RegExp(
  r'\$\{mirror:([a-zA-Z_][\w.-]*)\}',
  caseSensitive: false,
);
final mirrorStart = RegExp(r'\$\{mirror:', caseSensitive: false);

String expandMirrors(String text, Map<String, String> snapshot) =>
    text.replaceAllMapped(
      mirrorToken,
      (m) =>
          snapshot[m[1]!.toLowerCase()] ??
          (throw FormatException('未知镜像组 ${m[1]}')),
    );

bool parserUsesMirrors(ParserConfig config) {
  bool uses(SelectorRule rule) => switch (rule.script) {
    JavaScriptSelectorScript(:final source) => source.contains(r'$mirror'),
    _ => false,
  };
  return config.postProcessScript.contains(r'$mirror') ||
      config.selectors.values.any(uses) ||
      config.extras.any((e) => uses(e.selector));
}

String normalizeOrigin(String raw) {
  final text = raw.trim();
  final url = text.contains('://') ? text : 'https://$text';
  final uri = Uri.tryParse(url);
  if (!RegExp(
        r'^https?://(?:[a-zA-Z0-9_.-]+|\[[0-9a-fA-F:.]+\])(?::[0-9]+)?/?$',
        caseSensitive: false,
      ).hasMatch(url) ||
      uri == null ||
      uri.host.isEmpty ||
      uri.port < 1 ||
      uri.port > 65535 ||
      uri.host.startsWith('.') ||
      uri.host.contains('..')) {
    throw FormatException('镜像地址无效 $raw');
  }
  return uri.origin;
}

bool isMirrorPath(String text) =>
    text.startsWith('/') &&
    !text.startsWith('//') &&
    !text.contains(r'\') &&
    !RegExp(r'[\x00-\x1f]').hasMatch(text) &&
    Uri.tryParse(text)?.hasAuthority == false;

MirrorGroup normalizeGroup(MirrorGroup group) {
  if (!sourceNamePattern.hasMatch(group.id)) {
    throw FormatException('镜像组标识无效 ${group.id}');
  }
  if (group.origins.isEmpty) throw FormatException('镜像组 ${group.id} 缺少地址');
  if (!isMirrorPath(group.probePath) || group.probePath.contains('#')) {
    throw FormatException('镜像组 ${group.id} 探测路径无效');
  }
  return group.copyWith(
    origins: group.origins.map(normalizeOrigin).toSet().toList(),
  );
}

SiteDefinition compileMirrors(SiteDefinition site, List<String> errors) {
  final groups = <MirrorGroup>[];
  final ids = <String>{};
  for (final group in site.options.mirrorGroups) {
    if (!ids.add(group.id.toLowerCase())) errors.add('重复镜像组 ${group.id}');
    try {
      groups.add(normalizeGroup(group));
    } on FormatException catch (e) {
      errors.add('镜像组 ${group.id} ${e.message}');
    }
  }
  void check(String value, String field, {bool image = false}) {
    if (!mirrorStart.hasMatch(value)) return;
    final matches = mirrorToken.allMatches(value).toList();
    if (mirrorStart.hasMatch(value.replaceAll(mirrorToken, '')) ||
        (image && (matches.length != 1 || matches.first.start != 0))) {
      errors.add('$field 镜像占位符无效');
      return;
    }
    for (final match in matches) {
      if (!ids.contains(match[1]!.toLowerCase())) {
        errors.add('$field 未知镜像组 ${match[1]}');
      }
    }
    if (image) {
      final path = value.substring(matches.first.end);
      if (!isMirrorPath(path) && !RegExp(r'^\$\{[0-9]+\}').hasMatch(path)) {
        errors.add('$field 镜像后必须是站内路径');
      }
    }
  }

  for (final (i, h) in site.options.headers.indexed) {
    check(h.value, 'headers[$i]');
  }
  for (final endpoint in site.endpoints) {
    if (endpoint.source case FetchEndpointSource(
      :final main,
      :final additional,
    )) {
      for (final entry in {
        'main': main.request,
        for (final e in additional.entries) e.key: e.value.request,
      }.entries) {
        final req = entry.value;
        final label = '${endpoint.id}.${entry.key}';
        final id = req.mirrorGroup;
        if (id != null && !ids.contains(id.toLowerCase())) {
          errors.add('$label 未知镜像组 $id');
        }
        for (final h in req.headers.entries) {
          if (h.value is String) {
            check(h.value as String, '$label.headers.${h.key}');
          }
        }
      }
    }
  }
  for (final parser in site.parsers) {
    for (final e in parser.config.selectors.entries) {
      if (!e.key.endsWith('.url')) continue;
      final label = '${parser.id}.${e.key}';
      check(e.value.replace, '$label.replace', image: true);
      check(e.value.defaultValue, '$label.defaultValue', image: true);
      if (e.value.script case ReplaceSelectorScript(:final values)) {
        for (final value in values.values) {
          check(value, '$label.script', image: true);
        }
      }
    }
  }
  return groups.isEmpty
      ? site
      : site.copyWith(options: site.options.copyWith(mirrorGroups: groups));
}
