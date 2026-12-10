import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_form_fields.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class DomainValueRulesSection extends HookWidget {
  const DomainValueRulesSection({
    super.key,
    this.header,
    required this.rules,
    required this.onChanged,
  });

  final String? header;
  final List<DomainValueRule> rules;
  final ValueChanged<List<DomainValueRule>> onChanged;

  @override
  Widget build(BuildContext context) {
    final initialDrafts = useMemoized(
      () => rules.map((rule) => _RuleDraft(rule)).toList(),
    );
    final drafts = useState(initialDrafts);
    final separator = CupertinoColors.separator.resolveFrom(context);

    void publish(List<_RuleDraft> items) {
      onChanged(
        items
            .map(
              (draft) => DomainValueRule(
                mode: draft.mode,
                pattern: draft.mode == DomainMatchMode.all ? '' : draft.pattern,
                value: draft.value,
              ),
            )
            .toList(),
      );
      drafts.value = [...items];
    }

    Future<void> pickMode(_RuleDraft draft) async {
      final selected = await showCupertinoSelectDialog<DomainMatchMode>(
        context: context,
        selectedValue: draft.mode,
        cancelText: '取消',
        items: DomainMatchMode.values.map(
          (item) => SelectTileItem(title: _modeLabel(item), value: item),
        ),
      );
      if (selected == null || !context.mounted) return;
      draft.mode = selected;
      publish(drafts.value);
    }

    return RuleDeleteGroup(
      child: CupertinoListSection.insetGrouped(
        hasLeading: false,
        dividerMargin: 50,
        additionalDividerMargin: 0,
        header: header == null
            ? null
            : Text(
                header!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                ),
              ),
        children: [
          for (final draft in drafts.value)
            _RuleRow(
              key: ObjectKey(draft),
              draft: draft,
              separator: separator,
              onChanged: () => publish(drafts.value),
              onPickMode: () => pickMode(draft),
              onDelete: () => publish([...drafts.value]..remove(draft)),
            ),
          RuleAddRow(
            onTap: () => publish([
              ...drafts.value,
              _RuleDraft(const DomainValueRule(mode: DomainMatchMode.all)),
            ]),
          ),
        ],
      ),
    );
  }
}

class _RuleDraft {
  _RuleDraft(DomainValueRule rule)
    : mode = rule.mode,
      pattern = rule.pattern,
      value = rule.value;

  DomainMatchMode mode;
  String pattern;
  String value;
}

class _RuleRow extends HookWidget {
  const _RuleRow({
    super.key,
    required this.draft,
    required this.separator,
    required this.onChanged,
    required this.onPickMode,
    required this.onDelete,
  });

  final _RuleDraft draft;
  final Color separator;
  final VoidCallback onChanged;
  final VoidCallback onPickMode;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final patternController = useTextEditingController(text: draft.pattern);
    final valueController = useTextEditingController(text: draft.value);
    final hairline = 1 / MediaQuery.devicePixelRatioOf(context);
    final accent = CupertinoTheme.of(context).primaryColor;

    void publishText() {
      draft.pattern = patternController.text;
      draft.value = valueController.text;
      onChanged();
    }

    return RuleDeletableRow(
      id: draft,
      onDelete: onDelete,
      child: Row(
        children: [
          CupertinoButton(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            onPressed: onPickMode,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 88),
              child: Text(
                _modeLabel(draft.mode),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: accent, fontSize: 15),
              ),
            ),
          ),
          if (draft.mode != DomainMatchMode.all) ...[
            const SizedBox(width: 8),
            Expanded(
              child: CupertinoTextField.borderless(
                controller: patternController,
                placeholder: _patternLabel(draft.mode),
                onChanged: (_) => publishText(),
                padding: const EdgeInsets.symmetric(vertical: 6),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: SizedBox(
              width: hairline,
              height: 18,
              child: ColoredBox(color: separator),
            ),
          ),
          Expanded(
            child: CupertinoTextField.borderless(
              controller: valueController,
              placeholder: '内容',
              onChanged: (_) => publishText(),
              padding: const EdgeInsets.symmetric(vertical: 6),
            ),
          ),
        ],
      ),
    );
  }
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
