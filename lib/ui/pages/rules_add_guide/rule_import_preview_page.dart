import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/site_runtime/rule_identity.dart';
import 'package:catweb/data/site_runtime/rule_risk.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_install.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_add_page.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/setting_group.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

class RuleImportPreviewPage extends StatefulWidget {
  const RuleImportPreviewPage({required this.compiled, super.key});

  final CompiledSite compiled;

  @override
  State<RuleImportPreviewPage> createState() => _RuleImportPreviewPageState();
}

class _RuleImportPreviewPageState extends State<RuleImportPreviewPage> {
  var _importing = false;
  var _matchesReady = false;
  RuleRiskReport? _risk;
  List<WebTableData> _sameRuleSites = const [];

  @override
  void initState() {
    super.initState();
    _resolveRisk();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_matchesReady) return;
    _matchesReady = true;
    _loadSameRuleSites();
  }

  Future<void> _loadSameRuleSites() async {
    try {
      final sites = await context.read<DbService>().webDao.getAll();
      if (!mounted) return;
      setState(() {
        _sameRuleSites = sitesWithRuleId(
          sites,
          widget.compiled.definition.meta.id,
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _sameRuleSites = const []);
    }
  }

  @override
  void didUpdateWidget(RuleImportPreviewPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.compiled != widget.compiled) {
      _risk = null;
      _resolveRisk();
      _loadSameRuleSites();
    }
  }

  Future<void> _resolveRisk() async {
    await loadBundledPublicSuffixList();
    if (!mounted) return;
    setState(() => _risk = assessRuleRisk(widget.compiled.definition));
  }

  @override
  Widget build(BuildContext context) {
    final definition = widget.compiled.definition;
    final meta = definition.meta;
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('导入规则'),
        transitionBetweenRoutes: false,
      ),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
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
                      if (_sameRuleSites.isNotEmpty)
                        _row('相同规则', '${_sameRuleSites.length} 个已有站点'),
                      _row('命名空间', meta.namespace),
                      _row('站点地址', meta.baseUrl),
                      _row('版本', meta.version),
                      _row('作者', meta.author),
                      _row('解析器', '${definition.parsers.length}'),
                      _row('Endpoint', '${definition.endpoints.length}'),
                    ],
                  ),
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
                          : const Text('导入'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CupertinoButton(
                      onPressed: _importing ? null : _openEditor,
                      child: const Text('填入编辑器'),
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
              report.level.label,
              style: iosListBodyStyle(context)
                  .copyWith(color: _riskColor(report.level)),
            ),
          ),
          for (final reason in report.reasons)
            CupertinoListTile(
              title: Text(reason.message, style: iosListBodyStyle(context)),
            ),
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

  Future<void> _import() async {
    final definition = widget.compiled.definition;
    final db = context.read<DbService>();
    setState(() => _importing = true);
    try {
      final choice = await resolveRuleInstall(
        context,
        db: db,
        ruleId: definition.meta.id,
      );
      if (choice == null || !mounted) return;
      final serialized = const JsonEncoder.withIndent('  ')
          .convert(definition.toJson());
      await applyRuleInstall(
        db: db,
        choice: choice,
        serialized: serialized,
        settings: SiteSettings.forImportedRule(
          disableSafeMode: definition.options.disableSafeMode,
        ),
      );
      if (!mounted) return;
      BotToast.showText(
        text: switch (choice) {
          RuleInstallCopy() => '规则已导入',
          RuleInstallOverwrite() => '规则已覆盖',
        },
      );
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
        builder: (_) => RulesEditPage(initial: widget.compiled.definition),
      ),
    );
  }
}
