import 'package:cupertino_ui/cupertino_ui.dart';

class RuleGroupedForm extends InheritedWidget {
  const RuleGroupedForm({super.key, required super.child});

  static bool contains(BuildContext context) {
    return context.getInheritedWidgetOfExactType<RuleGroupedForm>() != null;
  }

  @override
  bool updateShouldNotify(covariant RuleGroupedForm oldWidget) => false;
}

class RuleFormPage extends StatelessWidget {
  const RuleFormPage({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final blocks = <Widget>[];
    String? header;
    final rows = <Widget>[];

    void flushRows() {
      if (rows.isEmpty) return;
      blocks.add(
        CupertinoFormSection.insetGrouped(
          header: header == null ? null : Text(header!),
          children: [...rows],
        ),
      );
      rows.clear();
      header = null;
    }

    for (final child in children) {
      if (child is RuleSectionTitle) {
        flushRows();
        header = child.text;
        continue;
      }
      if (child is RuleTextField ||
          child is RuleSelectField ||
          child is RuleSwitchField) {
        rows.add(child);
        continue;
      }
      flushRows();
      header = null;
      blocks.add(child);
    }
    flushRows();

    return RuleGroupedForm(
      child: ColoredBox(
        color: CupertinoColors.systemGroupedBackground.resolveFrom(context),
        child: ListView(children: blocks),
      ),
    );
  }
}

class RuleSectionTitle extends StatelessWidget {
  const RuleSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          color: CupertinoColors.secondaryLabel.resolveFrom(context),
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class RuleTextField extends StatelessWidget {
  const RuleTextField({
    required this.label,
    required this.controller,
    super.key,
    this.placeholder,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.autofocus = false,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? placeholder;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? minLines;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (RuleGroupedForm.contains(context)) {
      final multiline = maxLines > 1;
      return Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          20,
          multiline ? 10 : 4,
          16,
          multiline ? 10 : 4,
        ),
        child: Row(
          crossAxisAlignment: multiline
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 112,
              child: Padding(
                padding: EdgeInsets.only(top: multiline ? 8 : 0),
                child: Text(label),
              ),
            ),
            Expanded(
              child: CupertinoTextField.borderless(
                controller: controller,
                placeholder: placeholder,
                keyboardType: keyboardType,
                minLines: minLines,
                maxLines: maxLines,
                autofocus: autofocus,
                onChanged: onChanged,
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 5),
          CupertinoTextField(
            controller: controller,
            placeholder: placeholder,
            keyboardType: keyboardType,
            maxLines: maxLines,
            autofocus: autofocus,
            onChanged: onChanged,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          ),
        ],
      ),
    );
  }
}

class RuleSelectField extends StatelessWidget {
  const RuleSelectField({
    required this.label,
    required this.value,
    required this.onPressed,
    super.key,
  });

  final String label;
  final String value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (RuleGroupedForm.contains(context)) {
      return CupertinoListTile(
        title: Text(label),
        additionalInfo: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        trailing: const CupertinoListTileChevron(),
        onTap: onPressed,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 5),
          CupertinoButton(
            color: CupertinoColors.systemGrey6.resolveFrom(context),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
            onPressed: onPressed,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      color: CupertinoColors.label.resolveFrom(context),
                      fontSize: 15,
                    ),
                  ),
                ),
                const Icon(CupertinoIcons.chevron_down, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RuleSwitchField extends StatelessWidget {
  const RuleSwitchField({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    if (RuleGroupedForm.contains(context)) {
      return CupertinoListTile(
        title: Text(label),
        trailing: CupertinoSwitch(value: value, onChanged: onChanged),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
          CupertinoSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class RuleKeyValueEditor extends StatefulWidget {
  const RuleKeyValueEditor({
    required this.label,
    required this.initialValue,
    required this.onChanged,
    super.key,
  });

  final String label;
  final Map<String, Object?> initialValue;
  final ValueChanged<Map<String, Object?>> onChanged;

  @override
  State<RuleKeyValueEditor> createState() => _RuleKeyValueEditorState();
}

class _RuleKeyValueEditorState extends State<RuleKeyValueEditor> {
  late final List<_EntryControllers> entries;

  @override
  void initState() {
    super.initState();
    entries = widget.initialValue.entries
        .map(
          (entry) => _EntryControllers(
            keyText: entry.key,
            valueText: entry.value?.toString() ?? '',
          ),
        )
        .toList();
  }

  void _notify() {
    widget.onChanged({
      for (final entry in entries)
        if (entry.key.text.trim().isNotEmpty)
          entry.key.text.trim(): entry.value.text,
    });
  }

  @override
  Widget build(BuildContext context) {
    final separator = CupertinoColors.separator.resolveFrom(context);
    return CupertinoListSection.insetGrouped(
      hasLeading: false,
      dividerMargin: 50,
      additionalDividerMargin: 0,
      header: Text(
        widget.label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: CupertinoColors.secondaryLabel.resolveFrom(context),
        ),
      ),
      children: [
        for (var index = 0; index < entries.length; index++)
          _KeyValueRow(
            entry: entries[index],
            separator: separator,
            onChanged: _notify,
            onDelete: () {
              final removed = entries.removeAt(index);
              setState(_notify);
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => removed.dispose(),
              );
            },
          ),
        _KeyValueAddRow(
          onTap: () => setState(() => entries.add(_EntryControllers())),
        ),
      ],
    );
  }

  @override
  void dispose() {
    for (final entry in entries) {
      entry.dispose();
    }
    super.dispose();
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({
    required this.entry,
    required this.separator,
    required this.onChanged,
    required this.onDelete,
  });

  final _EntryControllers entry;
  final Color separator;
  final VoidCallback onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final hairline = 1 / MediaQuery.devicePixelRatioOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          CupertinoButton(
            padding: EdgeInsets.zero,
            minimumSize: const Size(22, 22),
            onPressed: onDelete,
            child: const Icon(
              CupertinoIcons.minus_circle_fill,
              color: CupertinoColors.systemRed,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CupertinoTextField.borderless(
              controller: entry.key,
              placeholder: '名称',
              onChanged: (_) => onChanged(),
              padding: const EdgeInsets.symmetric(vertical: 6),
            ),
          ),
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
              controller: entry.value,
              placeholder: '值',
              onChanged: (_) => onChanged(),
              padding: const EdgeInsets.symmetric(vertical: 6),
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyValueAddRow extends StatelessWidget {
  const _KeyValueAddRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final green = CupertinoColors.systemGreen.resolveFrom(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
        child: Row(
          children: [
            Icon(CupertinoIcons.plus_circle_fill, color: green, size: 22),
            const SizedBox(width: 12),
            Text('添加', style: TextStyle(color: green, fontSize: 17)),
          ],
        ),
      ),
    );
  }
}

class _EntryControllers {
  _EntryControllers({String keyText = '', String valueText = ''})
    : key = TextEditingController(text: keyText),
      value = TextEditingController(text: valueText);

  final TextEditingController key;
  final TextEditingController value;

  void dispose() {
    key.dispose();
    value.dispose();
  }
}
