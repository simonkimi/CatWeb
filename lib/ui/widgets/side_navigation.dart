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
  const SiteManagerInSidebar({required super.child});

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
    this.footer = const [],
    this.extended = true,
    this.width,
    super.key,
  });

  final List<SideNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<SideNavigationAction> footer;
  final bool extended;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final railWidth = width ?? (extended ? 208 : 64);
    final horizontal = extended ? 8.0 : 4.0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FixColor.groupedColor.resolveFrom(context),
        border: Border(
          right: BorderSide(
            color: CupertinoColors.separator.resolveFrom(context),
          ),
        ),
      ),
      child: SizedBox(
        width: railWidth,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 12),
                children: [
                  for (var i = 0; i < destinations.length; i++)
                    _SideNavigationTile(
                      label: destinations[i].label,
                      icon: destinations[i].icon,
                      selected: i == selectedIndex,
                      extended: extended || destinations[i].icon == null,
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
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  State<_SideNavigationTile> createState() => _SideNavigationTileState();
}

class _SideNavigationTileState extends State<_SideNavigationTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final color = widget.selected
        ? primary
        : CupertinoColors.label.resolveFrom(context);
    final background = widget.selected
        ? primary.withValues(alpha: 0.16)
        : _hovered
        ? CupertinoColors.systemFill.resolveFrom(context)
        : const Color(0x00000000);
    final icon = widget.icon;
    final label = Text(
      widget.label,
      maxLines: widget.extended ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      textAlign: widget.extended ? TextAlign.start : TextAlign.center,
      style: TextStyle(
        color: color,
        fontSize: widget.extended ? 14 : 11,
        fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w400,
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
            horizontal: widget.extended ? 12 : 4,
            vertical: widget.extended ? 10 : 8,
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
                    Icon(icon, size: 20, color: color),
                    const SizedBox(width: 12),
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
