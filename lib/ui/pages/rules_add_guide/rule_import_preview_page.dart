import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/site_runtime/rule_risk.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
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
  RuleRisk? _risk;

  @override
  void initState() {
    super.initState();
    _resolveRisk();
  }

  @override
  void didUpdateWidget(RuleImportPreviewPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.compiled != widget.compiled) {
      _risk = null;
      _resolveRisk();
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
                  CupertinoListSection.insetGrouped(
                    hasLeading: false,
                    header: const SettingGroupTitle('基础信息'),
                    footer: _description(meta.description),
                    children: [
                      _riskTile(),
                      _row('名称', meta.name),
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

  Widget _riskTile() {
    final risk = _risk;
    if (risk == null) {
      return const CupertinoListTile(
        title: Text('风险'),
        additionalInfo: CupertinoActivityIndicator(),
      );
    }
    final color = switch (risk) {
      RuleRisk.low => CupertinoColors.systemGreen,
      RuleRisk.medium => CupertinoColors.systemOrange,
      RuleRisk.high => CupertinoColors.systemRed,
    }.resolveFrom(context);
    return CupertinoListTile(
      title: const Text('风险'),
      subtitle: risk == RuleRisk.medium
          ? const Text('白名单域名与站点地址不在同一注册域')
          : null,
      additionalInfo: Text(risk.label, style: TextStyle(color: color)),
    );
  }

  Widget _row(String label, String value) {
    final text = value.trim().isEmpty ? '无' : value.trim();
    return CupertinoListTile(
      title: Text(label),
      additionalInfo: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }

  Widget? _description(String description) {
    final text = description.trim();
    if (text.isEmpty) return null;
    return Text(
      text,
      style: TextStyle(
        color: CupertinoColors.secondaryLabel.resolveFrom(context),
        fontSize: 13,
        fontWeight: FontWeight.normal,
      ),
    );
  }

  Future<void> _import() async {
    setState(() => _importing = true);
    try {
      final serialized = const JsonEncoder.withIndent('  ')
          .convert(widget.compiled.definition.toJson());
      await context.read<DbService>().webDao.insert(
        WebTableCompanion.insert(blueprint: serialized, env: '{}'),
      );
      if (!mounted) return;
      BotToast.showText(text: '规则已导入');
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
