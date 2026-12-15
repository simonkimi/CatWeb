import 'package:catweb/data/controller/settings.dart';

import 'package:catweb/i18n.dart';
import 'package:catweb/ui/widgets/cupertino_switch_field.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/setting_group.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_base.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_selection.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_tile.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

class DisplaySettingPage extends StatelessWidget {
  const DisplaySettingPage({super.key, this.fromSetting = true});

  final bool fromSetting;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<SettingService>();
    return SettingScaffold(
      title: I.of(context).display,
      children: [
        CupertinoListSection.insetGrouped(
          hasLeading: false,
          children: [
            SettingSelectionTile<AppThemeMode>(
              title: I.of(context).theme,
              previousPageTitle: I.of(context).display,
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
        CupertinoListSection.insetGrouped(
          header: SettingGroupTitle(I.of(context).preview),
          hasLeading: false,
          children: [
            SettingTile(
              title: I.of(context).dark_mask,
              trailing: CupertinoSwitchField(
                scale: 0.8,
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
        CupertinoListSection.insetGrouped(
          header: SettingGroupTitle(I.of(context).read),
          hasLeading: false,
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
              previousPageTitle: I.of(context).display,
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
                  value: ReaderDirection.ttbPaged,
                  title: I.of(context).ttbPaged,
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
