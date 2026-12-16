import 'dart:convert';

import 'package:catweb/data/database/database.dart';

/// 规则文件里的身份。`id` 用来认出同一份规则，允许多个站点重复。
final class RuleIdentity {
  const RuleIdentity({
    required this.id,
    required this.name,
    required this.baseUrl,
  });

  final String id;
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
      name: name is String ? name.trim() : '',
      baseUrl: baseUrl is String ? baseUrl.trim() : '',
    );
  } catch (_) {
    return null;
  }
}

/// 找出规则 id 相同的已保存站点。比较时忽略首尾空白。
List<WebTableData> sitesWithRuleId(
  Iterable<WebTableData> sites,
  String ruleId,
) {
  final id = ruleId.trim();
  if (id.isEmpty) return const [];
  return [
    for (final site in sites)
      if (readRuleIdentity(site.blueprint)?.id == id) site,
  ];
}

/// 覆盖选项上的站点名称。名称相同时附上地址或 uuid。
String ruleInstallTitle(WebTableData site, Iterable<WebTableData> matches) {
  final identity = readRuleIdentity(site.blueprint);
  final name = identity == null || identity.name.isEmpty
      ? '未命名站点'
      : identity.name;
  final collisions = matches.where((other) {
    final otherIdentity = readRuleIdentity(other.blueprint);
    final otherName = otherIdentity == null || otherIdentity.name.isEmpty
        ? '未命名站点'
        : otherIdentity.name;
    return otherName == name;
  }).length;
  if (collisions < 2) return name;
  final baseUrl = identity?.baseUrl ?? '';
  if (baseUrl.isNotEmpty) return '$name · $baseUrl';
  return '$name · ${site.uuid}';
}
