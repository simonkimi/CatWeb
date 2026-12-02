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

class SettingGroupTitle extends StatelessWidget {
  const SettingGroupTitle(this.title, {super.key, this.color});

  final String title;
  final Color? color;

  /// Lines the label up with a notched inset-grouped row that has no leading.
  static const double rowInset = 28;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: rowInset),
      child: Text(
        title,
        style: TextStyle(
          color: CupertinoDynamicColor.resolve(
            color ?? CupertinoColors.secondaryLabel,
            context,
          ),
          fontSize: 13,
          fontWeight: FontWeight.normal,
        ),
      ),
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
