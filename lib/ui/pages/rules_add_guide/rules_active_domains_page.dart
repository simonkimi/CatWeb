import 'package:catweb/data/site_runtime/active_request_hosts.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/widgets/cupertino_deletable_tile.dart';
import 'package:catweb/ui/widgets/cupertino_input.dart';
import 'package:catweb/utils/context_helper.dart';
import 'package:catweb/utils/hook_helper.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:provider/provider.dart';

class RulesActiveDomainsPage extends StatelessWidget {
  const RulesActiveDomainsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<RulesEditorController>();
    return _ActiveDomainList(
      domains: editor.definition.options.activeDomains,
      baseUrl: editor.definition.meta.baseUrl,
      onChanged: (domains) => editor.updateOptions(
        editor.definition.options.copyWith(activeDomains: domains),
      ),
    );
  }
}

class _ActiveDomainList extends HookWidget {
  const _ActiveDomainList({
    required this.domains,
    required this.baseUrl,
    required this.onChanged,
  });

  final List<String> domains;
  final String baseUrl;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    final swipeController = useSwipeActionController();
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('主动访问域名白名单'),
        previousPageTitle: '高级',
      ),
      child: Builder(
        builder: (context) {
          final padding = MediaQuery.paddingOf(context);
          return ListView(
            padding: EdgeInsets.only(
              top: padding.top + 10,
              bottom: padding.bottom + 10,
            ),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: CupertinoColors.systemBackground.resolveFrom(context),
                  border: Border.symmetric(
                    horizontal: BorderSide(
                      width: 0.4,
                      color: CupertinoColors.separator.resolveFrom(context),
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    for (final entry in domains.asMap().entries)
                      CupertinoDeletableTile(
                        index: entry.key,
                        controller: swipeController,
                        text: entry.value,
                        onDelete: (index) =>
                            onChanged([...domains]..removeAt(index)),
                        onTap: () => _edit(context, entry.key),
                      ),
                    CupertinoClassicalListTile(
                      icon: Icon(
                        CupertinoIcons.add_circled_solid,
                        color: CupertinoColors.systemGreen.resolveFrom(context),
                      ),
                      text: I.of(context).add,
                      onTap: () => _add(context),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  '安全模式下，页面请求和 \$fetch 只能访问站点地址以及这里的域名。'
                  '页面内容里指向外部的地址不受限制。关闭安全模式后不限制域名。',
                  style: TextStyle(
                    fontSize: 13,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final host = await _ask(context);
    if (host == null) return;
    onChanged([...domains, host]);
  }

  Future<void> _edit(BuildContext context, int index) async {
    final host = await _ask(context, initial: domains[index], index: index);
    if (host == null) return;
    final next = [...domains];
    next[index] = host;
    onChanged(next);
  }

  Future<String?> _ask(BuildContext context, {String? initial, int? index}) {
    final baseHost = normalizeActiveDomain(Uri.tryParse(baseUrl)?.host ?? '');
    return showCupertinoDialog<String>(
      barrierDismissible: true,
      context: context,
      builder: (_) => _DomainDialog(
        initial: initial ?? '',
        baseHost: baseHost,
        existing: [
          for (var i = 0; i < domains.length; i++)
            if (i != index) normalizeActiveDomain(domains[i]) ?? domains[i],
        ],
      ),
    );
  }
}

class _DomainDialog extends HookWidget {
  const _DomainDialog({
    required this.initial,
    required this.baseHost,
    required this.existing,
  });

  final String initial;
  final String? baseHost;
  final List<String> existing;

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController(text: initial);
    final error = useState<String?>(null);
    return CupertinoAlertDialog(
      content: Column(
        children: [
          TripleTextField(
            labelText: '域名',
            controller: controller,
            hintText: 'api.e-hentai.org',
            description: '可以填写域名，或带路径的 http(s) 地址',
          ),
          if (error.value != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                error.value!,
                style: TextStyle(
                  color: CupertinoColors.systemRed.resolveFrom(context),
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => context.pop(),
          child: const Text('取消'),
        ),
        CupertinoDialogAction(
          onPressed: () {
            final host = normalizeActiveDomain(controller.text);
            if (host == null) {
              error.value = '请输入域名或 http(s) 地址';
              return;
            }
            if (host == baseHost) {
              error.value = '站点地址已默认允许';
              return;
            }
            if (existing.contains(host)) {
              error.value = '该域名已在白名单中';
              return;
            }
            context.pop(host);
          },
          child: const Text('确定'),
        ),
      ],
    );
  }
}
