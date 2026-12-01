import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class SettingScaffold extends StatelessWidget {
  const SettingScaffold({
    super.key,
    this.fromSetting = true,
    this.title = '',
    required this.children,
  });

  final bool fromSetting;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final background = CupertinoColors.systemGroupedBackground.resolveFrom(
      context,
    );
    return GlassScaffold(
      backgroundColor: background,
      statusBarStyle: GlassStatusBarStyle.auto,
      appBar: GlassAppBar(
        backgroundColor: background,
        surfaceStyle: GlassAppBarSurfaceStyle.transparent,
        title: Text(title),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          onPressed: () => Navigator.maybePop(context),
          child: Icon(
            CupertinoIcons.back,
            color: CupertinoColors.label.resolveFrom(context),
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.only(
          top: padding.top + 44,
          bottom: padding.bottom + 12,
        ),
        children: children,
      ),
    );
  }
}
