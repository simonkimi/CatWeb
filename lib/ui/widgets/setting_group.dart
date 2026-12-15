import 'package:catweb/utils/context_helper.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class SettingGroupSliver extends StatelessWidget {
  const SettingGroupSliver({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: context.isDarkMode
                ? const Color(0xff1c1c1e)
                : CupertinoColors.systemBackground,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
  }
}

/// iOS Settings footnote for inset-grouped section headers and footers.
///
/// Inset-grouped sections otherwise merge a 20pt bold header style, and an
/// unset weight stays bold.
TextStyle iosSectionHeaderStyle(BuildContext context, {Color? color}) {
  return TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.08,
    color: CupertinoDynamicColor.resolve(
      color ?? CupertinoColors.secondaryLabel,
      context,
    ),
  );
}

/// iOS Settings body for inset-grouped row titles, values, and form fields.
TextStyle iosListBodyStyle(BuildContext context) {
  return CupertinoTheme.of(context).textTheme.textStyle;
}

class SettingGroupTitle extends StatelessWidget {
  const SettingGroupTitle(
    this.title, {
    super.key,
    this.color,
    this.inset = rowInset,
  });

  final String title;
  final Color? color;

  /// Extra leading inset. The section already applies the card margin, so this
  /// lines the label up with the row title inside the card.
  final double inset;

  /// Notched inset-grouped rows without a leading icon.
  static const double rowInset = 28;

  /// [CupertinoListTile] and grouped form rows.
  static const double baseRowInset = 20;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(start: inset),
      child: Text(title, style: iosSectionHeaderStyle(context, color: color)),
    );
  }
}

class SettingGroupWidget extends StatelessWidget {
  const SettingGroupWidget({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.isDarkMode
              ? const Color(0xff1c1c1e)
              : CupertinoColors.systemBackground,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}
