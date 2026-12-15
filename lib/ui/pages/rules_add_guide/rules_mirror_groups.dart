import 'package:catweb/data/site_runtime/mirror_rules.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import 'rule_inset_list.dart';
import 'rules_editor_controller.dart';
import 'rules_form_fields.dart';

String mirrorLabel(MirrorGroup group) =>
    group.name.isEmpty ? group.id : '${group.name} (${group.id})';

class RulesMirrorGroups extends StatelessWidget {
  const RulesMirrorGroups({super.key});

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<RulesEditorController>();
    final groups = editor.definition.options.mirrorGroups;
    void save(List<MirrorGroup> values) {
      editor.updateOptions(
        editor.definition.options.copyWith(mirrorGroups: values),
      );
    }

    Future<void> open([MirrorGroup? original]) async {
      final group = await Navigator.of(context).push<MirrorGroup>(
        CupertinoPageRoute(
          builder: (_) => _GroupEditor(
            original: original,
            taken: {
              for (final group in groups)
                if (group != original) group.id.toLowerCase(),
            },
          ),
        ),
      );
      if (group == null || !context.mounted) return;
      save([
        for (final entry in groups) entry == original ? group : entry,
        if (original == null) group,
      ]);
    }

    return RuleInsetSection(
      addLabel: '添加镜像组',
      onAdd: () => open(),
      children: [
        for (final group in groups)
          RuleSwipeRow(
            rowKey: ValueKey(group.id),
            onDelete: () => save([...groups]..remove(group)),
            child: RuleInsetTile(
              title: Text(mirrorLabel(group)),
              subtitle: Text('${group.origins.length} 个地址'),
              onTap: () => open(group),
            ),
          ),
      ],
    );
  }
}

class _GroupEditor extends StatefulWidget {
  const _GroupEditor({required this.original, required this.taken});
  final MirrorGroup? original;
  final Set<String> taken;
  @override
  State<_GroupEditor> createState() => _GroupEditorState();
}

class _GroupEditorState extends State<_GroupEditor> {
  late final id = TextEditingController(text: widget.original?.id);
  late final name = TextEditingController(text: widget.original?.name);
  late final path = TextEditingController(
    text: widget.original?.probePath ?? '/',
  );
  late final origins = [...?widget.original?.origins];

  @override
  void dispose() {
    id.dispose();
    name.dispose();
    path.dispose();
    super.dispose();
  }

  void error(String message) {
    showCupertinoConfirmDialog(
      context: context,
      title: '无法保存',
      content: message,
      showCancel: false,
    );
  }

  Future<void> edit([int? index]) async {
    final raw = await showCupertinoInputDialog(
      context,
      title: '镜像地址',
      initialValue: index == null ? '' : origins[index],
      keyboardType: TextInputType.url,
    );
    if (!mounted || raw == null) return;
    try {
      final origin = normalizeOrigin(raw);
      if (origins.contains(origin) && origins.indexOf(origin) != index) {
        error('该地址已在镜像组中');
        return;
      }
      setState(() {
        if (index == null) {
          origins.add(origin);
        } else {
          origins[index] = origin;
        }
      });
    } on FormatException catch (e) {
      error(e.message);
    }
  }

  void save() {
    if (widget.taken.contains(id.text.trim().toLowerCase())) {
      error('镜像组标识重复');
      return;
    }
    try {
      final result = normalizeGroup(
        MirrorGroup(
          id: id.text.trim(),
          name: name.text.trim(),
          origins: origins,
          probePath: path.text.trim().isEmpty ? '/' : path.text.trim(),
        ),
      );
      Navigator.of(context).pop(result);
    } on FormatException catch (e) {
      error(e.message);
    }
  }

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
    navigationBar: CupertinoNavigationBar(
      middle: const Text('镜像组'),
      trailing: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: save,
        child: const Text('完成'),
      ),
    ),
    child: SafeArea(
      child: RuleFormPage(
        children: [
          RuleTextField(label: '标识符', controller: id, placeholder: 'api'),
          RuleTextField(label: '名称', controller: name, placeholder: '可选'),
          RuleTextField(label: '探测路径', controller: path, placeholder: '/'),
          RuleInsetSection(
            header: const Text('镜像地址'),
            addLabel: '添加地址',
            onAdd: () => edit(),
            children: [
              for (final (i, origin) in origins.indexed)
                RuleSwipeRow(
                  rowKey: ValueKey(origin),
                  onDelete: () => setState(() => origins.removeAt(i)),
                  child: RuleInsetTile(
                    title: Text(origin),
                    onTap: () => edit(i),
                    trailing: i == 0
                        ? const CupertinoListTileChevron()
                        : CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: () => setState(() {
                              origins.insert(i - 1, origins.removeAt(i));
                            }),
                            child: const Icon(
                              CupertinoIcons.arrow_up,
                              semanticLabel: '上移',
                            ),
                          ),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
