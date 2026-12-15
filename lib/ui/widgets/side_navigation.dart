import 'package:catweb/ui/theme/colors.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class SideNavigationDestination {
  const SideNavigationDestination({required this.label, this.icon});

  final String label;
  final IconData? icon;
}

class SideNavigationAction {
  const SideNavigationAction({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
}

class SiteManagerInSidebar extends InheritedWidget {
  const SiteManagerInSidebar({super.key, required super.child});

  static bool of(BuildContext context) {
    return context.getInheritedWidgetOfExactType<SiteManagerInSidebar>() !=
        null;
  }

  @override
  bool updateShouldNotify(covariant SiteManagerInSidebar oldWidget) => false;
}

class SideNavigation extends StatelessWidget {
  const SideNavigation({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.title,
    this.footer = const [],
    this.extended = true,
    this.onExtendedChanged,
    this.width,
    this.filledSelection = false,
    super.key,
  });

  final List<SideNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  /// Shown beside the collapse button while the rail is expanded.
  final String? title;
  final List<SideNavigationAction> footer;
  final bool extended;
  final ValueChanged<bool>? onExtendedChanged;
  final double? width;
  final bool filledSelection;

  @override
  Widget build(BuildContext context) {
    final railWidth = width ?? (extended ? 208 : 64);
    final horizontal = extended ? 8.0 : 4.0;
    final onExtendedChanged = this.onExtendedChanged;
    final topInset = MediaQuery.paddingOf(context).top;
    final siteName = title?.trim() ?? '';
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      width: railWidth,
      decoration: BoxDecoration(
        color: FixColor.groupedColor.resolveFrom(context),
        border: Border(
          right: BorderSide(
            color: CupertinoColors.separator.resolveFrom(context),
          ),
        ),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          if (onExtendedChanged != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                extended ? 20 : horizontal,
                8 + topInset,
                horizontal,
                4,
              ),
              child: SizedBox(
                height: 32,
                child: extended
                    ? Row(
                        children: [
                          if (siteName.isNotEmpty)
                            Expanded(
                              child: Text(
                                siteName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: CupertinoColors.label.resolveFrom(
                                    context,
                                  ),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          else
                            const Spacer(),
                          _SidebarExtendButton(
                            extended: true,
                            onPressed: () => onExtendedChanged(!extended),
                          ),
                        ],
                      )
                    : Center(
                        child: _SidebarExtendButton(
                          extended: false,
                          onPressed: () => onExtendedChanged(!extended),
                        ),
                      ),
              ),
            ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                horizontal,
                onExtendedChanged == null ? 8 : 4,
                horizontal,
                12,
              ),
              children: [
                for (var i = 0; i < destinations.length; i++)
                  _SideNavigationTile(
                    label: destinations[i].label,
                    icon: destinations[i].icon,
                    selected: i == selectedIndex,
                    extended: extended || destinations[i].icon == null,
                    filledSelection: filledSelection,
                    onTap: () => onDestinationSelected(i),
                  ),
              ],
            ),
          ),
          if (footer.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(
                horizontal,
                4,
                horizontal,
                12 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 0.5,
                    margin: EdgeInsets.fromLTRB(
                      extended ? 8 : 6,
                      0,
                      extended ? 8 : 6,
                      6,
                    ),
                    color: CupertinoColors.separator.resolveFrom(context),
                  ),
                  for (final action in footer)
                    _SideNavigationTile(
                      label: action.label,
                      icon: action.icon,
                      selected: false,
                      extended: extended || action.icon == null,
                      onTap: action.onPressed,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SidebarExtendButton extends StatefulWidget {
  const _SidebarExtendButton({required this.extended, required this.onPressed});

  final bool extended;
  final VoidCallback onPressed;

  @override
  State<_SidebarExtendButton> createState() => _SidebarExtendButtonState();
}

class _SidebarExtendButtonState extends State<_SidebarExtendButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = CupertinoColors.secondaryLabel.resolveFrom(context);
    return Semantics(
      button: true,
      label: widget.extended ? '收起侧边栏' : '展开侧边栏',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            width: 36,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _hovered
                  ? CupertinoColors.systemFill.resolveFrom(context)
                  : const Color(0x00000000),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              widget.extended
                  ? CupertinoIcons.chevron_left
                  : CupertinoIcons.chevron_right,
              size: 16,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

class _SideNavigationTile extends StatefulWidget {
  const _SideNavigationTile({
    required this.label,
    required this.selected,
    required this.extended,
    required this.onTap,
    this.icon,
    this.filledSelection = false,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final bool extended;
  final bool filledSelection;
  final VoidCallback onTap;

  @override
  State<_SideNavigationTile> createState() => _SideNavigationTileState();
}

class _SideNavigationTileState extends State<_SideNavigationTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final filled = widget.selected && widget.filledSelection;
    final color = filled
        ? CupertinoColors.white
        : widget.selected
        ? primary
        : CupertinoColors.label.resolveFrom(context);
    final background = filled
        ? primary
        : widget.selected
        ? primary.withValues(alpha: 0.16)
        : _hovered
        ? CupertinoColors.systemFill.resolveFrom(context)
        : const Color(0x00000000);
    final icon = widget.icon;
    // iPadOS sidebar body is 17pt regular; the compact rail uses the tab caption.
    // Selection changes color and background only.
    final label = Text(
      widget.label,
      maxLines: widget.extended ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      textAlign: widget.extended ? TextAlign.start : TextAlign.center,
      style: TextStyle(
        color: color,
        fontSize: widget.extended ? 17 : 11,
        height: widget.extended ? 22 / 17 : 13 / 11,
        fontWeight: FontWeight.w400,
      ),
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: EdgeInsets.symmetric(
            horizontal: widget.extended ? 10 : 4,
            vertical: widget.extended ? 7 : 8,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(8),
          ),
          child: icon == null
              ? Align(alignment: Alignment.centerLeft, child: label)
              : widget.extended
              ? Row(
                  children: [
                    Icon(icon, size: 22, color: color),
                    const SizedBox(width: 8),
                    Expanded(child: label),
                  ],
                )
              : Column(
                  children: [
                    Icon(icon, size: 22, color: color),
                    const SizedBox(height: 4),
                    label,
                  ],
                ),
        ),
      ),
    );
  }
}
