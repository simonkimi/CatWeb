import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/widgets/cupertino_deletable_tile.dart';
import 'package:catweb/ui/widgets/cupertino_input.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/utils/context_helper.dart';
import 'package:catweb/utils/hook_helper.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class DomainValueRulesPage extends HookWidget {
  const DomainValueRulesPage({
    super.key,
    required this.title,
    required this.rules,
    required this.onChanged,
  });

  final String title;
  final List<DomainValueRule> rules;
  final ValueChanged<List<DomainValueRule>> onChanged;

  @override
  Widget build(BuildContext context) {
    final swipeController = useSwipeActionController();

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(title),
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
                    for (final entry in rules.asMap().entries)
                      CupertinoDeletableTile(
                        index: entry.key,
                        controller: swipeController,
                        text: _ruleText(entry.value),
                        onDelete: (index) => _remove(index),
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
            ],
          );
        },
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final value = await _editRule(
      context,
      const DomainValueRule(mode: DomainMatchMode.all),
    );
    if (value == null) return;
    onChanged([...rules, value]);
  }

  Future<void> _edit(BuildContext context, int index) async {
    final next = [...rules];
    final value = await _editRule(context, next[index]);
    if (value == null) return;
    next[index] = value;
    onChanged(next);
  }

  void _remove(int index) {
    onChanged([...rules]..removeAt(index));
  }

  Future<DomainValueRule?> _editRule(
    BuildContext context,
    DomainValueRule initialValue,
  ) {
    return showCupertinoDialog<DomainValueRule>(
      barrierDismissible: true,
      context: context,
      builder: (_) => _DomainValueDialog(initialValue: initialValue),
    );
  }
}

String _ruleText(DomainValueRule rule) {
  final scope = rule.mode == DomainMatchMode.all
      ? '全部'
      : '${_modeLabel(rule.mode)} ${rule.pattern}';
  return '$scope: ${rule.value}';
}

String _modeLabel(DomainMatchMode mode) {
  return switch (mode) {
    DomainMatchMode.all => '全部',
    DomainMatchMode.exact => '完整域名',
    DomainMatchMode.suffix => '域名后缀',
    DomainMatchMode.keyword => '域名关键字',
    DomainMatchMode.regex => '域名正则',
  };
}

String _patternLabel(DomainMatchMode mode) {
  return switch (mode) {
    DomainMatchMode.exact => '域名',
    DomainMatchMode.suffix => '域名后缀',
    DomainMatchMode.keyword => '关键字',
    DomainMatchMode.regex => '正则',
    DomainMatchMode.all => '匹配',
  };
}

class _DomainValueDialog extends HookWidget {
  const _DomainValueDialog({required this.initialValue});

  final DomainValueRule initialValue;

  @override
  Widget build(BuildContext context) {
    final mode = useState(initialValue.mode);
    final pattern = useTextEditingController(text: initialValue.pattern);
    final value = useTextEditingController(text: initialValue.value);
    return CupertinoAlertDialog(
      content: Column(
        children: [
          TripleReadonlyTextField(
            labelText: '匹配方式',
            value: _modeLabel(mode.value),
            onTap: () async {
              final selected = await showCupertinoSelectDialog<DomainMatchMode>(
                context: context,
                selectedValue: mode.value,
                cancelText: '取消',
                items: DomainMatchMode.values.map(
                  (item) =>
                      SelectTileItem(title: _modeLabel(item), value: item),
                ),
              );
              if (selected != null) mode.value = selected;
            },
          ),
          if (mode.value != DomainMatchMode.all)
            TripleTextField(
              labelText: _patternLabel(mode.value),
              controller: pattern,
            ),
          TripleTextField(labelText: '内容', controller: value),
        ],
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => context.pop(),
          child: const Text('取消'),
        ),
        CupertinoDialogAction(
          onPressed: () => context.pop(
            DomainValueRule(
              mode: mode.value,
              pattern: mode.value == DomainMatchMode.all ? '' : pattern.text,
              value: value.text,
            ),
          ),
          child: const Text('确定'),
        ),
      ],
    );
  }
}
