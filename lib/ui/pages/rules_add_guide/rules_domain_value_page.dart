import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_form_fields.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class DomainValueRulesSection extends StatefulWidget {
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
  State<DomainValueRulesSection> createState() =>
      _DomainValueRulesSectionState();
}

class _DomainValueRulesSectionState extends State<DomainValueRulesSection> {
  late final List<_RuleDraft> drafts = [
    for (final rule in widget.rules) _RuleDraft(rule),
  ];

  @override
  Widget build(BuildContext context) {
    final separator = CupertinoColors.separator.resolveFrom(context);
    return RuleDeleteGroup(
      child: CupertinoListSection.insetGrouped(
        hasLeading: false,
        dividerMargin: 50,
        additionalDividerMargin: 0,
        header: widget.header == null
            ? null
            : Text(
                widget.header!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                ),
              ),
        children: [
          for (var index = 0; index < drafts.length; index++)
            _RuleRow(
              key: ObjectKey(drafts[index]),
              draft: drafts[index],
              separator: separator,
              onChanged: _publish,
              onPickMode: () => _pickMode(index),
              onDelete: () {
                final removed = drafts.removeAt(index);
                _publish();
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => removed.dispose(),
                );
              },
            ),
          RuleAddRow(
            onTap: () {
              drafts.add(
                _RuleDraft(const DomainValueRule(mode: DomainMatchMode.all)),
              );
              _publish();
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pickMode(int index) async {
    final draft = drafts[index];
    final selected = await showCupertinoSelectDialog<DomainMatchMode>(
      context: context,
      selectedValue: draft.mode,
      cancelText: '取消',
      items: DomainMatchMode.values.map(
        (item) => SelectTileItem(title: _modeLabel(item), value: item),
      ),
    );
    if (selected == null) return;
    draft.mode = selected;
    _publish();
  }

  void _publish() {
    widget.onChanged([
      for (final draft in drafts)
        DomainValueRule(
          mode: draft.mode,
          pattern: draft.mode == DomainMatchMode.all ? '' : draft.pattern.text,
          value: draft.value.text,
        ),
    ]);
    setState(() {});
  }

  @override
  void dispose() {
    for (final draft in drafts) {
      draft.dispose();
    }
    super.dispose();
  }
}

class _RuleDraft {
  _RuleDraft(DomainValueRule rule)
    : mode = rule.mode,
      pattern = TextEditingController(text: rule.pattern),
      value = TextEditingController(text: rule.value);

  DomainMatchMode mode;
  final TextEditingController pattern;
  final TextEditingController value;

  void dispose() {
    pattern.dispose();
    value.dispose();
  }
}

class _RuleRow extends StatelessWidget {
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
    final hairline = 1 / MediaQuery.devicePixelRatioOf(context);
    final accent = CupertinoTheme.of(context).primaryColor;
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
                controller: draft.pattern,
                placeholder: _patternLabel(draft.mode),
                onChanged: (_) => onChanged(),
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
              controller: draft.value,
              placeholder: '内容',
              onChanged: (_) => onChanged(),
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
