import 'dart:convert';

import 'package:catweb/data/database/database.dart';

/// 同一 id 和命名空间允许对应多个本地站点。
final class RuleIdentity {
  const RuleIdentity({
    required this.id,
    required this.namespace,
    required this.version,
    required this.name,
    required this.baseUrl,
  });

  final String id;
  final String namespace;
  final String version;
  final String name;
  final String baseUrl;
}

/// 从已保存的规则 JSON 读取身份。无法解析或 id 为空时返回 null。
RuleIdentity? readRuleIdentity(String blueprint) {
  try {
    final decoded = jsonDecode(blueprint);
    if (decoded is! Map) return null;
    final meta = decoded['meta'];
    if (meta is! Map) return null;
    final id = meta['id'];
    if (id is! String || id.trim().isEmpty) return null;
    final name = meta['name'];
    final baseUrl = meta['baseUrl'];
    return RuleIdentity(
      id: id.trim(),
      namespace: (meta['namespace'] as String? ?? '').trim(),
      version: meta['version'] as String? ?? '',
      name: name is String ? name.trim() : '',
      baseUrl: baseUrl is String ? baseUrl.trim() : '',
    );
  } catch (_) {
    return null;
  }
}

typedef RuleMatch = ({WebTableData site, RuleIdentity identity});

List<RuleMatch> matchingRuleSites(
  Iterable<WebTableData> sites,
  String ruleId,
  String namespace,
) {
  final id = ruleId.trim();
  final ns = namespace.trim();
  if (id.isEmpty) return const [];
  return [
    for (final site in sites)
      if (readRuleIdentity(site.blueprint) case final identity?
          when identity.id == id && identity.namespace == ns)
        (site: site, identity: identity),
  ];
}

String ruleInstallTitle(RuleMatch match, Iterable<RuleMatch> matches) {
  String name(RuleIdentity i) => i.name.isEmpty ? '未命名站点' : i.name;
  final identity = match.identity;
  final version = identity.version.isEmpty ? '0.0.0' : identity.version;
  var title = '${name(identity)} · $version';
  final others = matches.where(
    (m) => m.site.uuid != match.site.uuid && name(m.identity) == name(identity),
  );
  if (others.isEmpty) return title;
  if (identity.baseUrl.isNotEmpty) title += ' · ${identity.baseUrl}';
  if (others.any((m) => m.identity.baseUrl == identity.baseUrl)) {
    title += ' · ${match.site.uuid}';
  }
  return title;
}
