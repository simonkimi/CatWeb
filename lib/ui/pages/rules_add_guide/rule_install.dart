import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/site_runtime/rule_identity.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';

/// 把一份规则装进站点：新建一行，或替换已有站点的规则正文。
sealed class RuleInstallChoice {
  const RuleInstallChoice();
}

final class RuleInstallCopy extends RuleInstallChoice {
  const RuleInstallCopy();
}

final class RuleInstallOverwrite extends RuleInstallChoice {
  const RuleInstallOverwrite(this.site);

  final WebTableData site;
}

/// 匹配规则身份后选择新建或更新。
///
/// 取消时返回 null。
Future<RuleInstallChoice?> resolveRuleInstall(
  BuildContext context, {
  required DbService db,
  required SiteMeta meta,
}) async {
  final matches = matchingRuleSites(
    await db.webDao.getAll(),
    meta.id,
    meta.namespace,
  );
  if (!context.mounted) return null;
  if (matches.isEmpty) return const RuleInstallCopy();
  return showCupertinoSelectDialog<RuleInstallChoice>(
    context: context,
    title: '已有相同规则',
    message: '规则 ID 和命名空间相同。请选择要更新的站点，或创建新配置。',
    cancelText: '取消',
    items: [
      const SelectTileItem(title: '创建新配置', value: RuleInstallCopy()),
      for (final match in matches)
        SelectTileItem(
          title: ruleInstallTitle(match, matches),
          value: RuleInstallOverwrite(match.site),
        ),
    ],
  );
}

/// 按 [choice] 写入规则。覆盖只替换规则正文，uuid、Cookie、环境和缓存都留在原站点。
Future<void> applyRuleInstall({
  required DbService db,
  required RuleInstallChoice choice,
  required String serialized,
  String? settings,
}) async {
  switch (choice) {
    case RuleInstallCopy():
      await db.webDao.insert(
        WebTableCompanion.insert(
          blueprint: serialized,
          env: '{}',
          settings: settings == null ? const Value.absent() : Value(settings),
        ),
      );
    case RuleInstallOverwrite(:final site):
      if (!await db.webDao.updateBlueprint(site, serialized)) {
        throw const RuleInstallConflict();
      }
  }
}

class RuleInstallConflict implements Exception {
  const RuleInstallConflict();

  @override
  String toString() => '站点已删除或规则已变化，请重新打开站点或重新导入。';
}
