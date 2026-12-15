import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/javascript_editor/editor.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/utils/icons.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'rule_inset_list.dart';
import 'rules_editor_controller.dart';
import 'rules_form_fields.dart';

Future<void> _alert(BuildContext context, String title) async {
  await showCupertinoConfirmDialog(
    context: context,
    title: title,
    showCancel: false,
  );
}

Future<ActionRule?> _edit(
  BuildContext context,
  RulesEditorController editor, [
  ActionRule? initial,
]) async {
  final rule = await Navigator.of(context).push<ActionRule>(
    CupertinoPageRoute(
      builder: (_) => _ActionForm(initial: initial, editor: editor),
    ),
  );
  if (context.mounted && rule != null) editor.upsertAction(rule);
  return rule;
}

class _ActionForm extends HookWidget {
  const _ActionForm({required this.initial, required this.editor});
  final ActionRule? initial;
  final RulesEditorController editor;

  @override
  Widget build(BuildContext context) {
    final id = useTextEditingController(
      text: initial?.id ?? 'action-${DateTime.now().microsecondsSinceEpoch}',
    );
    final title = useTextEditingController(text: initial?.title);
    final selectedTitle = useTextEditingController(
      text: initial?.selectedTitle,
    );
    final icon = useState(initial?.icon ?? 'bolt');
    final selectedIcon = useState(initial?.selectedIcon ?? '');
    final script = useState(initial?.script ?? '');

    Widget iconTile(String label, ValueNotifier<String> name) =>
        CupertinoListTile(
          title: Text(label),
          additionalInfo: name.value.isEmpty
              ? const Text('跟随默认图标')
              : Icon(cupertinoIcons[name.value] ?? CupertinoIcons.bolt),
          trailing: const CupertinoListTileChevron(),
          onTap: () async {
            final value = await showCupertinoIconDialog(context);
            if (context.mounted && value != null) name.value = value;
          },
        );

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(initial == null ? '新建动作' : '编辑动作'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            final key = id.text.trim();
            if (key.isEmpty ||
                title.text.trim().isEmpty ||
                script.value.trim().isEmpty) {
              _alert(context, '请填写动作 ID、标题和脚本');
              return;
            }
            if (initial == null &&
                editor.definition.actions.any((a) => a.id == key)) {
              _alert(context, '动作 ID 已存在');
              return;
            }
            Navigator.pop(
              context,
              ActionRule(
                id: key,
                title: title.text.trim(),
                icon: icon.value,
                selectedTitle: selectedTitle.text.trim(),
                selectedIcon: selectedIcon.value,
                script: script.value,
              ),
            );
          },
          child: const Text('完成'),
        ),
      ),
      child: RuleFormPage(
        children: [
          const RuleSectionTitle('基本信息'),
          if (initial == null)
            RuleTextField(label: '动作 ID', controller: id)
          else
            RuleSelectField(
              label: '动作 ID',
              value: id.text,
              onPressed: () => _alert(context, '动作 ID 供页面引用，创建后不可更改'),
            ),
          RuleTextField(label: '标题', controller: title, placeholder: '收藏'),
          RuleSelectField(
            label: '点击脚本',
            value: script.value.trim().isEmpty ? '未填写' : '已填写',
            onPressed: () => Navigator.of(context).push<void>(
              CupertinoPageRoute(
                builder: (_) => JavaScriptEditor(script: script),
              ),
            ),
          ),
          CupertinoListSection.insetGrouped(
            hasLeading: false,
            children: [
              iconTile('图标', icon),
              iconTile('选中图标', selectedIcon),
              if (selectedIcon.value.isNotEmpty)
                CupertinoListTile(
                  title: const Text('清除选中图标'),
                  onTap: () => selectedIcon.value = '',
                ),
            ],
          ),
          const RuleSectionTitle('选中状态（可选）'),
          RuleTextField(
            label: '选中标题',
            controller: selectedTitle,
            placeholder: '已收藏',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Text(
              r'脚本可以读取 $event 和调用 $fetch。返回 {selected: true} 切换到选中状态。',
              style: TextStyle(
                fontSize: 13,
                color: CupertinoColors.secondaryLabel,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ActionManager extends StatelessWidget {
  const ActionManager({super.key, required this.editor});
  final RulesEditorController editor;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: editor,
    builder: (context, _) => RuleInsetSection(
      addLabel: '新建动作',
      hasLeading: true,
      onAdd: () => _edit(context, editor),
      children: [
        for (final rule in editor.definition.actions)
          RuleInsetTile(
            leading: Icon(cupertinoIcons[rule.icon] ?? CupertinoIcons.bolt),
            title: Text(rule.title),
            subtitle: Text(rule.id),
            onTap: () => _edit(context, editor, rule),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              onPressed: () async {
                final confirmed = await showCupertinoConfirmDialog(
                  context: context,
                  title: '删除“${rule.title}”？',
                  confineText: '删除',
                );
                if (confirmed == true &&
                    context.mounted &&
                    !editor.removeAction(rule.id)) {
                  await _alert(context, '请先解除页面对该动作的绑定');
                }
              },
              child: const Icon(
                CupertinoIcons.trash,
                size: 20,
                color: CupertinoColors.systemRed,
              ),
            ),
          ),
      ],
    ),
  );
}

class ActionBindingsEditor extends StatelessWidget {
  const ActionBindingsEditor({
    super.key,
    required this.editor,
    required this.kind,
    required this.bindings,
    required this.onChanged,
  });
  final RulesEditorController editor;
  final EndpointKind kind;
  final List<ActionBinding> bindings;
  final ValueChanged<List<ActionBinding>> onChanged;

  String _label(ActionTrigger trigger) => switch (trigger) {
    ActionTrigger.galleryButton => '详情操作按钮',
    ActionTrigger.tagTap => '点击标签',
    ActionTrigger.userTap => '点击用户名（上传者）',
    ActionTrigger.listItem => '条目菜单',
    ActionTrigger.readerToolbar || ActionTrigger.listToolbar => '顶部工具栏',
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: editor,
    builder: (context, _) => RuleGroupedPage(
      children: [
        for (final trigger in ActionTrigger.values)
          if (trigger.kind == kind) _section(context, trigger),
      ],
    ),
  );

  Widget _section(BuildContext context, ActionTrigger trigger) {
    final current = bindings.where((b) => b.trigger == trigger).toList();
    final rules = {for (final rule in editor.definition.actions) rule.id: rule};
    final single = trigger.single;
    return CupertinoListSection.insetGrouped(
      header: Text(_label(trigger)),
      children: [
        for (final binding in current)
          RuleInsetTile(
            leading: Icon(
              cupertinoIcons[rules[binding.actionId]?.icon] ??
                  CupertinoIcons.bolt,
            ),
            title: Text(rules[binding.actionId]?.title ?? binding.actionId),
            subtitle: binding.selectedVariable.isEmpty
                ? null
                : Text(binding.selectedVariable),
            onTap: () =>
                _options(context, binding, current, rules[binding.actionId]),
          ),
        if (!single || current.isEmpty)
          CupertinoListTile.notched(
            leading: const Icon(CupertinoIcons.add),
            title: Text(single ? '选择动作' : '添加动作'),
            onTap: () async {
              final chosen = await showCupertinoSelectDialog<Object>(
                context: context,
                title: _label(trigger),
                cancelText: '取消',
                items: [
                  for (final rule in rules.values)
                    if (!current.any((b) => b.actionId == rule.id))
                      SelectTileItem(title: rule.title, value: rule),
                  const SelectTileItem(title: '新建动作', value: 'new'),
                ],
              );
              if (!context.mounted || chosen == null) return;
              final action = chosen is ActionRule
                  ? chosen
                  : await _edit(context, editor);
              if (context.mounted && action != null) {
                onChanged([
                  ...bindings,
                  ActionBinding(actionId: action.id, trigger: trigger),
                ]);
              }
            },
          ),
      ],
    );
  }

  Future<void> _options(
    BuildContext context,
    ActionBinding binding,
    List<ActionBinding> group,
    ActionRule? rule,
  ) async {
    final index = group.indexOf(binding);
    final selected = await showCupertinoSelectDialog<String>(
      context: context,
      title: rule?.title,
      cancelText: '取消',
      items: [
        const SelectTileItem(title: '初始选中状态', value: 'state'),
        if (rule != null)
          const SelectTileItem(title: '编辑动作（所有引用生效）', value: 'edit'),
        if (index > 0) const SelectTileItem(title: '上移', value: 'up'),
        if (index < group.length - 1)
          const SelectTileItem(title: '下移', value: 'down'),
        const SelectTileItem(title: '解除绑定', value: 'remove', destructive: true),
      ],
    );
    if (!context.mounted || selected == null) return;
    final result = [...bindings];
    final position = result.indexOf(binding);
    switch (selected) {
      case 'edit':
        await _edit(context, editor, rule);
        return;
      case 'state':
        final key = await showCupertinoInputDialog(
          context,
          title: '选中变量（如 extra:isFavorite，留空关闭）',
          initialValue: binding.selectedVariable,
        );
        if (!context.mounted || key == null) return;
        if (!validActionVariable(key.trim())) {
          await _alert(context, '请输入有效的变量名');
          return;
        }
        final value = key.trim().isEmpty
            ? ''
            : await showCupertinoInputDialog(
                context,
                title: '匹配值（留空匹配 true 或 1）',
                initialValue: binding.selectedValue,
              );
        if (!context.mounted || value == null) return;
        result[position] = binding.copyWith(
          selectedVariable: key.trim(),
          selectedValue: value,
        );
      case 'remove':
        result.removeAt(position);
      case 'up' || 'down':
        final other = result.indexOf(
          group[index + (selected == 'up' ? -1 : 1)],
        );
        result[position] = result[other];
        result[other] = binding;
    }
    onChanged(result);
  }
}
