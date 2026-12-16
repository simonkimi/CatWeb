import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/site_runtime/rule_changes.dart';
import 'package:catweb/data/site_runtime/rule_risk.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_install.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_add_page.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/setting_group.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

class RuleImportPreviewPage extends StatefulWidget {
  const RuleImportPreviewPage({
    required this.compiled,
    required this.choice,
    required this.previous,
    this.automatic = false,
    super.key,
  }) : assert((choice is RuleInstallOverwrite) == (previous != null));

  final bool automatic;
  final RuleInstallChoice choice;
  final SiteDefinition? previous;

  final CompiledSite compiled;

  @override
  State<RuleImportPreviewPage> createState() => _RuleImportPreviewPageState();
}

class _RuleImportPreviewPageState extends State<RuleImportPreviewPage> {
  var _importing = false;
  RuleRiskReport? _risk, _oldRisk;
  late final RuleChanges? _changes = widget.previous == null
      ? null
      : RuleChanges(widget.previous!, widget.compiled.definition);

  @override
  void initState() {
    super.initState();
    _resolveRisk();
  }

  Future<void> _resolveRisk() async {
    await loadBundledPublicSuffixList();
    if (!mounted) return;
    setState(() {
      _risk = assessRuleRisk(widget.compiled.definition);
      if (widget.previous case final previous?) {
        _oldRisk = assessRuleRisk(previous);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final definition = widget.compiled.definition;
    final meta = definition.meta;
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(_changes == null ? '导入规则' : '更新规则'),
        transitionBetweenRoutes: false,
      ),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  if (_changes case final changes?) ...[
                    CupertinoListSection.insetGrouped(
                      hasLeading: false,
                      header: const SettingGroupTitle(
                        '目标站点',
                        inset: SettingGroupTitle.baseRowInset,
                      ),
                      footer: _description('只替换规则，保留站点设置、Cookie、环境和缓存。'),
                      children: [
                        _row('名称', changes.before.meta.name),
                        _row('规则 ID', meta.id),
                        _row('命名空间', meta.namespace),
                        _row('版本', '${changes.current} → ${changes.incoming}'),
                      ],
                    ),
                    if (widget.automatic)
                      CupertinoListSection.insetGrouped(
                        hasLeading: false,
                        children: [
                          CupertinoListTile(
                            title: const Text('取消升级，下次再说'),
                            onTap: _importing
                                ? null
                                : () => Navigator.of(context).pop(),
                          ),
                          CupertinoListTile(
                            title: const Text('取消升级，跳过此版本'),
                            onTap: _importing
                                ? null
                                : () => _dismiss(skip: true),
                          ),
                          CupertinoListTile(
                            title: const Text('取消升级，且以后不再更新'),
                            onTap: _importing
                                ? null
                                : () => _dismiss(skip: false),
                          ),
                        ],
                      ),
                    _riskSection(),
                    if (changes.groups.isEmpty)
                      CupertinoListSection.insetGrouped(
                        hasLeading: false,
                        children: [
                          _note(
                            changes.current.compareTo(changes.incoming) == 0
                                ? '规则内容无变化'
                                : '仅版本号变化',
                          ),
                        ],
                      ),
                    for (final entry in changes.groups.entries)
                      CupertinoListSection.insetGrouped(
                        hasLeading: false,
                        header: SettingGroupTitle(
                          entry.key,
                          inset: SettingGroupTitle.baseRowInset,
                        ),
                        children: [for (final line in entry.value) _note(line)],
                      ),
                  ] else ...[
                    _riskSection(),
                    for (final group in definition.options.mirrorGroups)
                      CupertinoListSection.insetGrouped(
                        hasLeading: false,
                        header: SettingGroupTitle(
                          '镜像组 · ${group.id}',
                          inset: SettingGroupTitle.baseRowInset,
                        ),
                        children: [
                          for (final origin in group.origins)
                            CupertinoListTile(
                              title: Text(
                                origin,
                                maxLines: null,
                                style: iosListBodyStyle(context),
                              ),
                            ),
                        ],
                      ),
                    CupertinoListSection.insetGrouped(
                      hasLeading: false,
                      header: const SettingGroupTitle(
                        '基础信息',
                        inset: SettingGroupTitle.baseRowInset,
                      ),
                      footer: _description(meta.description),
                      children: [
                        _row('名称', meta.name),
                        _row('规则 ID', meta.id),
                        _row('命名空间', meta.namespace),
                        _row('站点地址', meta.baseUrl),
                        _row(
                          '版本',
                          meta.version.isEmpty ? '0.0.0' : meta.version,
                        ),
                        _row('作者', meta.author),
                        _row('解析器', '${definition.parsers.length}'),
                        _row('Endpoint', '${definition.endpoints.length}'),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoButton.filled(
                      onPressed: _importing ? null : _import,
                      child: _importing
                          ? const CupertinoActivityIndicator()
                          : Text(_changes?.action ?? '导入'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CupertinoButton(
                      onPressed: _importing ? null : _openEditor,
                      child: Text(_changes == null ? '填入编辑器' : '导入编辑器'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _note(String message) => CupertinoListTile(
    title: Text(message, maxLines: null, style: iosListBodyStyle(context)),
  );

  Widget _riskSection() {
    final report = _risk;
    return CupertinoListSection.insetGrouped(
      hasLeading: false,
      header: const SettingGroupTitle(
        '风险',
        inset: SettingGroupTitle.baseRowInset,
      ),
      children: [
        if (report == null)
          const CupertinoListTile(
            title: Text('等级'),
            additionalInfo: CupertinoActivityIndicator(),
          )
        else ...[
          CupertinoListTile(
            title: Text('等级', style: iosListBodyStyle(context)),
            additionalInfo: Text(
              _oldRisk == null
                  ? report.level.label
                  : '${_oldRisk!.level.label} → ${report.level.label}',
              style: iosListBodyStyle(context)
                  .copyWith(color: _riskColor(report.level)),
            ),
          ),
          if (_oldRisk case final old?) ...[
            for (final reason in old.reasons)
              if (!report.reasons.any((r) => r.message == reason.message))
                _note('已移除 · ${reason.message}'),
            for (final reason in report.reasons)
              _note(
                old.reasons.any((r) => r.message == reason.message)
                    ? reason.message
                    : '新增 · ${reason.message}',
              ),
          ] else
            for (final reason in report.reasons) _note(reason.message),
        ],
      ],
    );
  }

  Color _riskColor(RuleRisk level) {
    return switch (level) {
      RuleRisk.low => CupertinoColors.systemGreen,
      RuleRisk.medium => CupertinoColors.systemOrange,
      RuleRisk.high => CupertinoColors.systemRed,
    }.resolveFrom(context);
  }

  Widget _row(String label, String value) {
    final text = value.trim().isEmpty ? '无' : value.trim();
    return CupertinoListTile(
      title: Text(label, style: iosListBodyStyle(context)),
      additionalInfo: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }

  Widget? _description(String description) {
    final text = description.trim();
    if (text.isEmpty) return null;
    return SettingGroupTitle(text, inset: SettingGroupTitle.baseRowInset);
  }

  Future<void> _dismiss({required bool skip}) async {
    final site = (widget.choice as RuleInstallOverwrite).site;
    setState(() => _importing = true);
    try {
      await context.read<DbService>().webDao.editSettings(
        site,
        (settings) => skip
            ? settings.withUpdates(skip: _changes!.incoming.toString())
            : settings.withUpdates(enabled: false),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _importing = false);
        BotToast.showText(text: '无法保存更新设置，请重新检查');
      }
    }
  }

  Future<void> _import() async {
    final definition = widget.compiled.definition;
    final db = context.read<DbService>();
    setState(() => _importing = true);
    try {
      final serialized = const JsonEncoder.withIndent('  ')
          .convert(definition.toJson());
      await applyRuleInstall(
        db: db,
        choice: widget.choice,
        serialized: serialized,
        settings: SiteSettings.forImportedRule(
          disableSafeMode: definition.options.disableSafeMode,
        ),
      );
      if (!mounted) return;
      BotToast.showText(text: '规则已${_changes?.action ?? '导入'}');
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      await showCupertinoConfirmDialog(
        context: context,
        title: '无法导入规则',
        content: '$error',
        showCancel: false,
      );
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  void _openEditor() {
    Navigator.of(context).pushReplacement(
      CupertinoPageRoute<void>(
        builder: (_) => RulesEditPage(
          initial: widget.compiled.definition,
          db: switch (widget.choice) {
            RuleInstallOverwrite(:final site) => site,
            RuleInstallCopy() => null,
          },
          importAsNew: widget.choice is RuleInstallCopy,
        ),
      ),
    );
  }
}
