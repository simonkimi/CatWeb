import 'package:catweb/data/controller/settings.dart';

import 'package:catweb/i18n.dart';
import 'package:catweb/ui/widgets/cupertino_switch_field.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_base.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_selection.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_tile.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';

class DisplaySettingPage extends StatelessWidget {
  const DisplaySettingPage({super.key, this.fromSetting = true});

  final bool fromSetting;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<SettingService>();
    return SettingScaffold(
      fromSetting: fromSetting,
      title: I.of(context).display,
      children: [
        GlassGroupedSection(
          surfaceStyle: GlassSurfaceStyle.solid,
          children: [
            SettingSelectionTile<AppThemeMode>(
              title: I.of(context).theme,
              value: controller.themeMode,
              items: [
                SelectTileItem(
                  value: AppThemeMode.light,
                  title: I.of(context).theme_light,
                ),
                SelectTileItem(
                  value: AppThemeMode.dark,
                  title: I.of(context).theme_dark,
                ),
                SelectTileItem(
                  value: AppThemeMode.system,
                  title: I.of(context).theme_system,
                ),
              ],
            ),
          ],
        ),
        GlassGroupedSection(
          surfaceStyle: GlassSurfaceStyle.solid,
          header: Text(I.of(context).preview),
          children: [
            SettingTile(
              title: I.of(context).dark_mask,
              autoImplyTrailing: false,
              trailing: CupertinoSwitchField(
                value: controller.imageMaskInDarkMode,
              ),
            ),
            SettingSelectionTile(
              title: I.of(context).image_concurrency,
              value: controller.concurrencyCount,
              items: [
                SelectTileItem(value: -1, title: I.of(context).no_limit),
                for (var i = 1; i <= 10; i += 2)
                  SelectTileItem(value: i, title: '$i'),
              ],
            ),
          ],
        ),
        GlassGroupedSection(
          surfaceStyle: GlassSurfaceStyle.solid,
          header: Text(I.of(context).read),
          children: [
            SettingSelectionTile(
              title: I.of(context).pre_load_count,
              value: controller.preloadCount,
              items: [
                SelectTileItem(
                  value: 0,
                  title: I.of(context).disable,
                ), // 0禁用, 只加载自己
                for (var i = 1; i <= 17; i += 2)
                  SelectTileItem(value: i, title: '$i'),
              ],
            ),
            SettingSelectionTile<ReaderDirection>(
              title: I.of(context).read_direction,
              value: controller.readerDirectory,
              items: [
                SelectTileItem(
                  value: ReaderDirection.ltr,
                  title: I.of(context).ltr,
                ),
                SelectTileItem(
                  value: ReaderDirection.rtl,
                  title: I.of(context).rtl,
                ),
                SelectTileItem(
                  value: ReaderDirection.ttb,
                  title: I.of(context).ttb,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
