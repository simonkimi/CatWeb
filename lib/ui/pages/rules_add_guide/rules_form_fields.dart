import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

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
      final title = header;
      blocks.add(
        CupertinoListSection.insetGrouped(
          header: title == null
              ? null
              : DefaultTextStyle(
                  style: TextStyle(
                    fontSize: 13,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
                  child: Text(title),
                ),
          margin: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 10),
          clipBehavior: Clip.none,
          hasLeading: false,
          separatorColor: _baseSeparator(context),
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

Color _baseSeparator(BuildContext context) {
  final separator = CupertinoColors.separator;
  final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
  final highContrast = MediaQuery.maybeHighContrastOf(context) ?? false;
  if (dark) {
    return highContrast ? separator.darkHighContrastColor : separator.darkColor;
  }
  return highContrast ? separator.highContrastColor : separator.color;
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

class RuleKeyValueEditor extends HookWidget {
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
  Widget build(BuildContext context) {
    final initialEntries = useMemoized(
      () => initialValue.entries
          .map(
            (entry) => _EntryDraft(
              keyText: entry.key,
              valueText: entry.value?.toString() ?? '',
            ),
          )
          .toList(),
    );
    final entries = useState(initialEntries);
    final separator = CupertinoColors.separator.resolveFrom(context);

    void notify(List<_EntryDraft> items) {
      onChanged({
        for (final entry in items)
          if (entry.keyText.trim().isNotEmpty)
            entry.keyText.trim(): entry.valueText,
      });
    }

    return RuleDeleteGroup(
      child: CupertinoListSection.insetGrouped(
        hasLeading: false,
        dividerMargin: 50,
        additionalDividerMargin: 0,
        header: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: CupertinoColors.secondaryLabel.resolveFrom(context),
          ),
        ),
        children: [
          for (final entry in entries.value)
            _KeyValueRow(
              key: ObjectKey(entry),
              entry: entry,
              separator: separator,
              onChanged: () => notify(entries.value),
              onDelete: () {
                final next = [...entries.value]..remove(entry);
                entries.value = next;
                notify(next);
              },
            ),
          RuleAddRow(
            onTap: () => entries.value = [...entries.value, _EntryDraft()],
          ),
        ],
      ),
    );
  }
}

class _KeyValueRow extends HookWidget {
  const _KeyValueRow({
    super.key,
    required this.entry,
    required this.separator,
    required this.onChanged,
    required this.onDelete,
  });

  final _EntryDraft entry;
  final Color separator;
  final VoidCallback onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final keyController = useTextEditingController(text: entry.keyText);
    final valueController = useTextEditingController(text: entry.valueText);
    final hairline = 1 / MediaQuery.devicePixelRatioOf(context);

    void publishText() {
      entry.keyText = keyController.text;
      entry.valueText = valueController.text;
      onChanged();
    }

    return RuleDeletableRow(
      id: entry,
      onDelete: onDelete,
      child: Row(
        children: [
          Expanded(
            child: CupertinoTextField.borderless(
              controller: keyController,
              placeholder: '名称',
              onChanged: (_) => publishText(),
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
              controller: valueController,
              placeholder: '值',
              onChanged: (_) => publishText(),
              padding: const EdgeInsets.symmetric(vertical: 6),
            ),
          ),
        ],
      ),
    );
  }
}

class RuleDeleteGroup extends HookWidget {
  const RuleDeleteGroup({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final active = useState<Object?>(null);
    return _RuleDeleteScope(
      active: active.value,
      select: (id) => active.value = id,
      child: child,
    );
  }
}

class _RuleDeleteScope extends InheritedWidget {
  const _RuleDeleteScope({
    required this.active,
    required this.select,
    required super.child,
  });

  final Object? active;
  final ValueChanged<Object?> select;

  static _RuleDeleteScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_RuleDeleteScope>();
  }

  @override
  bool updateShouldNotify(_RuleDeleteScope oldWidget) =>
      active != oldWidget.active;
}

class RuleDeletableRow extends StatefulWidget {
  const RuleDeletableRow({
    required this.id,
    required this.child,
    required this.onDelete,
    super.key,
  });

  final Object id;
  final Widget child;
  final VoidCallback onDelete;

  @override
  State<RuleDeletableRow> createState() => _RuleDeletableRowState();
}

class _RuleDeletableRowState extends State<RuleDeletableRow>
    with TickerProviderStateMixin {
  late final AnimationController _confirm;
  late final AnimationController _collapse;
  late final CurvedAnimation _confirmSize;
  late final CurvedAnimation _collapseCurve;
  late final Animation<double> _collapseSize;
  late final Animation<double> _collapseOpacity;
  bool _open = false;
  bool _removing = false;

  @override
  void initState() {
    super.initState();
    _confirm = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _collapse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _confirmSize = CurvedAnimation(
      parent: _confirm,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _collapseCurve = CurvedAnimation(
      parent: _collapse,
      curve: Curves.easeInOut,
    );
    _collapseSize = Tween<double>(begin: 1, end: 0).animate(_collapseCurve);
    _collapseOpacity = ReverseAnimation(_collapse);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = _RuleDeleteScope.maybeOf(context);
    if (scope == null || _removing) return;
    final shouldOpen = scope.active == widget.id;
    if (shouldOpen == _open) return;
    _open = shouldOpen;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _removing) return;
      if (_open) {
        _confirm.forward();
      } else {
        _confirm.reverse();
      }
    });
  }

  void _toggle() {
    if (_removing) return;
    final scope = _RuleDeleteScope.maybeOf(context);
    if (scope == null) {
      setState(() => _open = !_open);
      if (_open) {
        _confirm.forward();
      } else {
        _confirm.reverse();
      }
      return;
    }
    scope.select(_open ? null : widget.id);
  }

  void _commit() {
    if (_removing) return;
    _removing = true;
    FocusManager.instance.primaryFocus?.unfocus();
    _collapse.forward().then((_) {
      if (mounted) widget.onDelete();
    });
  }

  @override
  void dispose() {
    _confirmSize.dispose();
    _collapseCurve.dispose();
    _confirm.dispose();
    _collapse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SizeTransition(
        sizeFactor: _collapseSize,
        alignment: Alignment.topCenter,
        child: FadeTransition(
          opacity: _collapseOpacity,
          child: AnimatedBuilder(
            animation: _confirmSize,
            builder: (context, child) {
              final buttonWidth = 76 * _confirmSize.value;
              return Stack(
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: buttonWidth),
                    child: child,
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    bottom: 0,
                    width: buttonWidth,
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.centerRight,
                        minWidth: 76,
                        maxWidth: 76,
                        child: GestureDetector(
                          onTap: _commit,
                          child: ColoredBox(
                            color: CupertinoColors.systemRed.resolveFrom(
                              context,
                            ),
                            child: const SizedBox(
                              width: 76,
                              child: Center(
                                child: Text(
                                  '删除',
                                  style: TextStyle(
                                    color: CupertinoColors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: RuleRemoveButton(onPressed: _toggle),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 8, 16, 8),
                    child: widget.child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RuleRemoveButton extends StatelessWidget {
  const RuleRemoveButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(22, 22),
      onPressed: onPressed,
      child: const Icon(
        CupertinoIcons.minus_circle_fill,
        color: CupertinoColors.systemRed,
        size: 22,
      ),
    );
  }
}

class RuleAddRow extends StatelessWidget {
  const RuleAddRow({required this.onTap, super.key});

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

class _EntryDraft {
  _EntryDraft({this.keyText = '', this.valueText = ''});

  String keyText;
  String valueText;
}
