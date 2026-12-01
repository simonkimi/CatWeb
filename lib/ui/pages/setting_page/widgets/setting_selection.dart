import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_tile.dart';
import 'package:catweb/utils/widget.dart';
import 'package:collection/collection.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class SettingSelectionTile<T> extends StatelessWidget {
  const SettingSelectionTile({
    super.key,
    required this.title,
    required this.items,
    required this.value,
  });

  static SettingSelectionTile<int> number({
    required String title,
    required ValueNotifier<int> value,
    required List<int> items,
  }) => SettingSelectionTile<int>(
    title: title,
    value: value,
    items: items.map((e) => SelectTileItem(title: e.toString(), value: e)),
  );

  final String title;
  final Iterable<SelectTileItem<T>> items;
  final ValueNotifier<T> value;

  @override
  Widget build(BuildContext context) {
    return value.obx((current) {
      return GlassMenu(
        menuSemanticLabel: title,
        autoAdjustToScreen: true,
        menuPadding: const EdgeInsets.all(12),
        trigger: SettingTile(
          title: title,
          trailingText: items
              .firstWhereOrNull((e) => e.value == current)
              ?.title,
        ),
        items: [
          for (final item in items)
            GlassMenuItem(
              title: item.title,
              isDestructive: item.destructive,
              semanticsSelected: item.value == current,
              trailing: item.value == current
                  ? Icon(
                      CupertinoIcons.checkmark,
                      size: 16,
                      color: CupertinoColors.activeBlue.resolveFrom(context),
                    )
                  : null,
              onTap: () => value.value = item.value,
            ),
        ],
      );
    });
  }
}
