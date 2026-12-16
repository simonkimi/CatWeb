import 'rule_import.dart';
import 'rule_version.dart';
import 'site_compiler.dart';
import 'site_definition.dart';

extension UpdateSource on SiteUpdate {
  bool get available =>
      updateURL.trim().isNotEmpty || downloadURL.trim().isNotEmpty;
}

/// 更新信息只有 meta 和 update。确认有新版后才下载并编译完整规则。
Future<CompiledSite?> checkRuleUpdate(
  SiteDefinition local, {
  required Future<List<int>> Function(String) download,
  String? Function()? skippedVersion,
}) async {
  final current = RuleVersion.tryParse(local.meta.version)!;
  RuleVersion validate(SiteMeta meta) {
    if (meta.id.trim() != local.meta.id.trim() ||
        meta.namespace.trim() != local.meta.namespace.trim()) {
      throw const RuleImportException('规则 ID 或命名空间与本站不一致');
    }
    return RuleVersion.tryParse(meta.version) ??
        (throw const RuleImportException('更新版本号无效'));
  }

  bool wanted(RuleVersion version) =>
      version.compareTo(current) > 0 &&
      version.toString() != skippedVersion?.call();

  var url = local.update.downloadURL.trim();
  final updateUrl = local.update.updateURL.trim();
  RuleVersion? announced;
  if (updateUrl.isNotEmpty) {
    final json = decodeRuleDocument(await download(updateUrl));
    final SiteMeta meta;
    final SiteUpdate update;
    try {
      meta = SiteMeta.fromJson(json['meta'] as Map<String, dynamic>);
      update = SiteUpdate.fromJson(
        json['update'] as Map<String, dynamic>? ?? {},
      );
    } catch (_) {
      throw const RuleImportException('更新信息格式无效');
    }
    announced = validate(meta);
    if (!wanted(announced)) return null;
    if (update.downloadURL.trim().isNotEmpty) url = update.downloadURL.trim();
  }
  if (url.isEmpty) throw const RuleImportException('缺少规则下载地址');
  final compiled = compileRuleDocument(await download(url));
  final incoming = validate(compiled.definition.meta);
  if (announced != null && incoming.compareTo(announced) != 0) {
    throw const RuleImportException('下载的规则版本与更新信息不一致');
  }
  return wanted(incoming) ? compiled : null;
}
