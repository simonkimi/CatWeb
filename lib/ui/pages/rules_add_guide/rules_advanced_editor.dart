import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_active_domains_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_domain_value_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/modal_sheet.dart';
import 'package:catweb/ui/widgets/setting_group.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'rules_action_editor.dart';
import 'rules_image_transformer.dart';
import 'rules_mirror_groups.dart';
import 'rules_processor_editor.dart';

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
            header: const SettingGroupTitle(
              '标志',
              inset: SettingGroupTitle.baseRowInset,
            ),
            hasLeading: false,
            children: [
              CupertinoListTile(
                title: Text('忽略证书错误', style: iosListBodyStyle(context)),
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
                title: Text('禁用安全模式', style: iosListBodyStyle(context)),
                trailing: CupertinoSwitch(
                  value: options.disableSafeMode,
                  onChanged: (value) => editor.updateOptions(
                    editor.definition.options.copyWith(disableSafeMode: value),
                  ),
                ),
              ),
              CupertinoListTile(
                title: Text('缓存', style: iosListBodyStyle(context)),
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
                child: DomainValueRulesSection(
                  rules: options.headers,
                  onChanged: (rules) => editor.updateOptions(
                    editor.definition.options.copyWith(headers: rules),
                  ),
                ),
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
                title: '镜像组',
                count: options.mirrorGroups.length,
                child: const RulesMirrorGroups(),
              ),
              _sheetEntry(
                context,
                editor,
                title: '请求处理器',
                count: 0,
                emptyText: options.requestProcessor.enabled ? '已启用' : '未启用',
                child: RulesProcessorEditor(editor: editor, response: false),
              ),
              _sheetEntry(
                context,
                editor,
                title: '响应处理器',
                count: 0,
                emptyText: options.responseProcessor.enabled ? '已启用' : '未启用',
                child: RulesProcessorEditor(editor: editor, response: true),
              ),
              _sheetEntry(
                context,
                editor,
                title: '自定义动作',
                count: editor.definition.actions.length,
                child: ActionManager(editor: editor),
              ),
              _sheetEntry(
                context,
                editor,
                title: '图片转换器',
                count: editor.definition.imageTransformers.length,
                child: ImageTransformerManager(editor: editor),
              ),
              _sheetEntry(
                context,
                editor,
                title: '主动访问域名白名单',
                count: options.activeDomains.length,
                emptyText: options.mirrorGroups.isEmpty ? '仅站点地址' : '站点及镜像',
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
    title: Text(title, style: iosListBodyStyle(context)),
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
