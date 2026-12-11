import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/javascript_editor/editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_active_domains_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_domain_value_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/modal_sheet.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class RulesAdvancedEditor extends StatelessWidget {
  const RulesAdvancedEditor({super.key});

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<RulesEditorController>();
    final options = editor.definition.options;
    return ColoredBox(
      color: CupertinoColors.systemGroupedBackground.resolveFrom(context),
      child: ListView(
        children: [
          CupertinoListSection.insetGrouped(
            header: const Text('标志'),
            hasLeading: false,
            children: [
              CupertinoListTile(
                title: const Text('忽略证书错误'),
                trailing: CupertinoSwitch(
                  value: options.ignoreCertificate,
                  onChanged: (value) => editor.updateOptions(
                    editor.definition.options.copyWith(
                      ignoreCertificate: value,
                    ),
                  ),
                ),
              ),
              CupertinoListTile(
                title: const Text('禁用安全模式'),
                trailing: CupertinoSwitch(
                  value: options.disableSafeMode,
                  onChanged: (value) => editor.updateOptions(
                    editor.definition.options.copyWith(disableSafeMode: value),
                  ),
                ),
              ),
              CupertinoListTile(
                title: const Text('缓存'),
                additionalInfo: Text(_cacheLabel(options)),
                trailing: const CupertinoListTileChevron(),
                onTap: () => _editCache(context, editor),
              ),
            ],
          ),
          CupertinoListSection.insetGrouped(
            hasLeading: false,
            children: [
              _sheetEntry(
                context,
                editor,
                title: 'Headers',
                count: options.headers.length,
                emptyText: options.headerScript.trim().isEmpty ? null : '脚本已配置',
                child: _HeaderRulesEditor(editor: editor),
              ),
              _sheetEntry(
                context,
                editor,
                title: 'Cookies',
                count: options.cookies.length,
                child: DomainValueRulesSection(
                  rules: options.cookies,
                  onChanged: (rules) => editor.updateOptions(
                    editor.definition.options.copyWith(cookies: rules),
                  ),
                ),
              ),
              _sheetEntry(
                context,
                editor,
                title: '主动访问域名白名单',
                count: options.activeDomains.length,
                emptyText: '仅站点地址',
                child: ActiveDomainsSection(
                  domains: options.activeDomains,
                  baseUrl: editor.definition.meta.baseUrl,
                  onChanged: (domains) => editor.updateOptions(
                    editor.definition.options.copyWith(activeDomains: domains),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _sheetEntry(
  BuildContext context,
  RulesEditorController editor, {
  required String title,
  required int count,
  required Widget child,
  String? emptyText,
}) {
  return CupertinoListTile(
    title: Text(title),
    additionalInfo: Text(count == 0 ? (emptyText ?? '未设置') : '$count 项'),
    trailing: const CupertinoListTileChevron(),
    onTap: () => showCupertinoModalSheet<void>(
      context: context,
      builder: (_) => ChangeNotifierProvider<RulesEditorController>.value(
        value: editor,
        child: _EditorSheet(title: title, child: child),
      ),
    ),
  );
}

class _EditorSheet extends StatelessWidget {
  const _EditorSheet({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        automaticallyImplyLeading: false,
        middle: Text(title),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            '完成',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      child: ListView(children: [child]),
    );
  }
}

Future<void> _editCache(
  BuildContext context,
  RulesEditorController editor,
) async {
  final current = editor.definition.options;
  final selected = await showCupertinoSelectDialog<SiteCacheMode>(
    context: context,
    title: '缓存',
    selectedValue: current.cacheMode,
    cancelText: '取消',
    items: const [
      SelectTileItem(title: '默认', value: SiteCacheMode.standard),
      SelectTileItem(title: '临时缓存', value: SiteCacheMode.temporary),
      SelectTileItem(title: '永久缓存', value: SiteCacheMode.permanent),
      SelectTileItem(title: '按天数', value: SiteCacheMode.days),
    ],
  );
  if (selected == null || !context.mounted) return;
  var days = current.cacheDays;
  if (selected == SiteCacheMode.days) {
    final input = await showCupertinoInputDialog(
      context,
      title: '缓存天数',
      initialValue: '${days < 1 ? 1 : days}',
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    );
    if (!context.mounted) return;
    final parsed = int.tryParse(input?.trim() ?? '');
    if (parsed == null || parsed < 1) return;
    days = parsed;
  }
  editor.updateOptions(
    editor.definition.options.copyWith(cacheMode: selected, cacheDays: days),
  );
}

String _cacheLabel(SiteOptions options) => switch (options.cacheMode) {
  SiteCacheMode.standard => '默认',
  SiteCacheMode.temporary => '临时',
  SiteCacheMode.permanent => '永久',
  SiteCacheMode.days => '${options.cacheDays} 天',
};

class _HeaderRulesEditor extends StatelessWidget {
  const _HeaderRulesEditor({required this.editor});
  final RulesEditorController editor;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: editor,
    builder: (context, _) => Column(
      children: [
        CupertinoListSection.insetGrouped(
          hasLeading: false,
          footer: const Text(
            r'注入 $url；支持 $var、$fetch、$crypto 等页面脚本接口。返回的 Header 与固定规则合并，同名字段以脚本为准，空结果沿用固定规则。脚本内部 $fetch 只使用手动 Header，不再次执行脚本。',
          ),
          children: [
            CupertinoListTile(
              title: const Text('脚本'),
              additionalInfo: Text(
                editor.definition.options.headerScript.trim().isEmpty
                    ? '未配置'
                    : '已配置',
              ),
              trailing: const CupertinoListTileChevron(),
              onTap: () async {
                final script = ValueNotifier(
                  editor.definition.options.headerScript,
                );
                await Navigator.of(context).push<void>(
                  CupertinoPageRoute(
                    builder: (_) => JavaScriptEditor(script: script),
                  ),
                );
                editor.updateOptions(
                  editor.definition.options.copyWith(
                    headerScript: script.value,
                  ),
                );
                script.dispose();
              },
            ),
          ],
        ),
        DomainValueRulesSection(
          header: '固定规则',
          rules: editor.definition.options.headers,
          onChanged: (rules) => editor.updateOptions(
            editor.definition.options.copyWith(headers: rules),
          ),
        ),
      ],
    ),
  );
}
