import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/setting_page/setting_subpage/display_setting.dart';
import 'package:catweb/ui/pages/setting_page/setting_subpage/security_setting.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_tile.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'package:catweb/app.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _titles = GlassLargeTitleController();

  @override
  void dispose() {
    _titles.dispose();
    super.dispose();
  }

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
        title: Text(I.of(context).setting),
        largeTitleController: _titles,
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
      body: CupertinoScrollbar(
        controller: _titles.scrollController,
        child: CustomScrollView(
          controller: _titles.scrollController,
          slivers: [
            SliverToBoxAdapter(child: SizedBox(height: padding.top + 44)),
            GlassLargeTitle(text: I.of(context).setting, controller: _titles),
            SliverToBoxAdapter(
              child: GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                children: [
                  SettingTile(
                    title: I.of(context).display,
                    color: CupertinoColors.systemBlue.resolveFrom(context),
                    icon: CupertinoIcons.book,
                    onTap: () {
                      context.to(const DisplaySettingPage());
                    },
                  ),
                  SettingTile(
                    title: I.of(context).download,
                    color: CupertinoColors.systemGreen.resolveFrom(context),
                    icon: CupertinoIcons.cloud_download,
                  ),
                  SettingTile(
                    title: I.of(context).security,
                    color: CupertinoColors.systemRed.resolveFrom(context),
                    icon: CupertinoIcons.lock,
                    onTap: () => context.to(const SecuritySettingPage()),
                  ),
                  SettingTile(
                    title: I.of(context).advanced,
                    color: CupertinoColors.systemTeal.resolveFrom(context),
                    icon: CupertinoIcons.chevron_left_slash_chevron_right,
                  ),
                  SettingTile(
                    title: I.of(context).about,
                    color: CupertinoColors.systemBlue.resolveFrom(context),
                    icon: CupertinoIcons.info,
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: padding.bottom + 12)),
          ],
        ),
      ),
    );
  }
}
