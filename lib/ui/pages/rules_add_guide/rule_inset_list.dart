import 'package:catweb/ui/widgets/setting_group.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_swipe_action_cell/core/cell.dart';

class RuleGroupedPage extends StatelessWidget {
  const RuleGroupedPage({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: CupertinoColors.systemGroupedBackground.resolveFrom(context),
      child: ListView(children: children),
    );
  }
}

class RuleInsetSection extends StatelessWidget {
  const RuleInsetSection({
    required this.children,
    required this.addLabel,
    required this.onAdd,
    this.hasLeading = false,
    this.header,
    super.key,
  });

  final List<Widget> children;
  final String addLabel;
  final VoidCallback onAdd;
  final bool hasLeading;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;
    return CupertinoListSection.insetGrouped(
      hasLeading: hasLeading,
      additionalDividerMargin: hasLeading ? 46 : null,
      header: header,
      children: [
        ...children,
        CupertinoListTile.notched(
          leadingToTitle: 16,
          leading: hasLeading
              ? Icon(CupertinoIcons.add, size: 18, color: accent)
              : null,
          title: Text(addLabel, style: TextStyle(color: accent)),
          onTap: onAdd,
        ),
      ],
    );
  }
}

class RuleInsetTile extends StatelessWidget {
  const RuleInsetTile({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing = const CupertinoListTileChevron(),
    this.onTap,
    super.key,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final padding = leading == null
        ? const EdgeInsetsDirectional.fromSTEB(28, 12, 14, 12)
        : const EdgeInsets.symmetric(horizontal: 14, vertical: 12);
    return CupertinoListTile.notched(
      padding: padding,
      leadingToTitle: 16,
      leading: leading,
      title: DefaultTextStyle(style: iosListBodyStyle(context), child: title),
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap,
    );
  }
}

class RuleSwipeRow extends StatelessWidget {
  const RuleSwipeRow({
    required this.rowKey,
    required this.child,
    required this.onDelete,
    super.key,
  });

  final Key rowKey;
  final Widget child;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return SwipeActionCell(
      key: rowKey,
      backgroundColor: CupertinoColors.secondarySystemGroupedBackground
          .resolveFrom(context),
      trailingActions: [
        SwipeAction(
          title: '删除',
          widthSpace: 72,
          performsFirstActionWithFullSwipe: true,
          color: CupertinoColors.systemRed.resolveFrom(context),
          style: const TextStyle(color: CupertinoColors.white, fontSize: 17),
          onTap: (handler) async {
            await handler(false);
            onDelete();
          },
        ),
      ],
      child: child,
    );
  }
}
