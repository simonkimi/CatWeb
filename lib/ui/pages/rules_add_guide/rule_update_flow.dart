import 'dart:async';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/site_runtime/rule_import.dart';
import 'package:catweb/data/site_runtime/rule_update.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import 'rule_import_preview_page.dart';
import 'rule_install.dart';

class _Check {
  BuildContext? manual;
  final done = Completer<void>();
}

/// 生命周期与应用一致。手动检查接管同一站点正在进行的自动检查。
class RuleUpdateFlow {
  RuleUpdateFlow({this.download});
  final Future<List<int>> Function(String)? download;
  final _checked = <String>{};
  final _pending = <String, _Check>{};
  String? _active;
  int _selection = 0;

  void activate(
    BuildContext context,
    WebTableData? site,
    SiteDefinition? definition,
  ) {
    if (_active == site?.uuid) return;
    _active = site?.uuid;
    _selection++;
    if (site == null ||
        definition == null ||
        !definition.update.available ||
        !SiteSettings.parse(site.settings).autoUpdate ||
        !_checked.add(site.uuid)) {
      return;
    }
    unawaited(check(context, site, definition, automatic: true));
  }

  Future<void> check(
    BuildContext context,
    WebTableData site,
    SiteDefinition definition, {
    bool automatic = false,
  }) async {
    final pending = _pending[site.uuid];
    if (pending != null) {
      if (!automatic) pending.manual = context;
      return pending.done.future;
    }
    final job = _Check();
    if (!automatic) job.manual = context;
    _pending[site.uuid] = job;
    final selection = _selection;
    final db = context.read<DbService>();
    final client = download == null ? RuleDocumentClient() : null;
    try {
      final result = await checkRuleUpdate(
        definition,
        download: download ?? client!.downloadLink,
        skippedVersion: () => job.manual == null
            ? SiteSettings.parse(site.settings).skippedUpdateVersion
            : null,
      );
      if (result == null) {
        if (job.manual?.mounted == true) BotToast.showText(text: '已是最新版本');
        return;
      }
      final latest = await db.webDao.get(site.id);
      final target = job.manual ?? context;
      if (!target.mounted) return;
      if (latest == null ||
          latest.uuid != site.uuid ||
          latest.blueprint != site.blueprint) {
        throw const RuleImportException('站点已删除或规则已变化，请重新检查');
      }
      final auto = job.manual == null;
      if (auto) {
        final settings = SiteSettings.parse(latest.settings);
        if (selection != _selection ||
            !settings.autoUpdate ||
            settings.skippedUpdateVersion == result.definition.meta.version) {
          return;
        }
      }
      await Navigator.of(target, rootNavigator: true).push<void>(
        CupertinoPageRoute<void>(
          builder: (_) => RuleImportPreviewPage(
            compiled: result,
            previous: definition,
            choice: RuleInstallOverwrite(latest),
            automatic: auto,
          ),
        ),
      );
    } catch (error) {
      if (job.manual?.mounted == true) {
        BotToast.showText(
          text: error is RuleImportException ? error.message : '检查更新失败',
        );
      }
    } finally {
      client?.close();
      _pending.remove(site.uuid);
      job.done.complete();
    }
  }
}
