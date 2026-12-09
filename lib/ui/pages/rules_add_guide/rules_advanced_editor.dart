import 'package:catweb/app.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_active_domains_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_cookies_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_header_page.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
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
