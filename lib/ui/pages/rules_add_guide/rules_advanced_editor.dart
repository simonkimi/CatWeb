import 'package:catweb/app.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_active_domains_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_cookies_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_header_page.dart';
import 'package:catweb/ui/widgets/dialog.dart';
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
              _entry(
                context,
                editor,
                title: 'Headers',
                count: options.headers.length,
                page: const RulesHeaderPage(),
              ),
              _entry(
                context,
                editor,
                title: 'Cookies',
                count: options.cookies.length,
                page: const RulesCookiesPage(),
              ),
              _entry(
                context,
                editor,
                title: '主动访问域名白名单',
                count: options.activeDomains.length,
                emptyText: '仅站点地址',
                page: const RulesActiveDomainsPage(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _entry(
    BuildContext context,
    RulesEditorController editor, {
    required String title,
    required int count,
    required Widget page,
    String? emptyText,
  }) {
    return CupertinoListTile(
      title: Text(title),
      additionalInfo: Text(count == 0 ? (emptyText ?? '未设置') : '$count 项'),
      trailing: const CupertinoListTileChevron(),
      onTap: () => context.to(page, [
        ChangeNotifierProvider<RulesEditorController>.value(value: editor),
      ]),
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
