import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/site_runtime/rule_identity.dart';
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

/// 没有相同规则 id 时直接复制。有相同 id 时让用户选择复制或覆盖。
///
/// 取消时返回 null。
Future<RuleInstallChoice?> resolveRuleInstall(
  BuildContext context, {
  required DbService db,
  required String ruleId,
}) async {
  final matches = sitesWithRuleId(await db.webDao.getAll(), ruleId);
  if (!context.mounted) return null;
  if (matches.isEmpty) return const RuleInstallCopy();
  return showCupertinoSelectDialog<RuleInstallChoice>(
    context: context,
    title: '已有相同规则',
    message: '这些站点使用同一个规则 id。覆盖会替换规则，并保留该站点的 Cookie、环境和缓存。',
    cancelText: '取消',
    items: [
      const SelectTileItem(title: '复制为新站点', value: RuleInstallCopy()),
      for (final site in matches)
        SelectTileItem(
          title: '覆盖「${ruleInstallTitle(site, matches)}」',
          value: RuleInstallOverwrite(site),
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
}) {
  return switch (choice) {
    RuleInstallCopy() => db.webDao.insert(
      WebTableCompanion.insert(
        blueprint: serialized,
        env: '{}',
        settings: settings == null ? const Value.absent() : Value(settings),
      ),
    ),
    RuleInstallOverwrite(:final site) => db.webDao.replace(
      site.copyWith(blueprint: serialized),
    ),
  };
}
