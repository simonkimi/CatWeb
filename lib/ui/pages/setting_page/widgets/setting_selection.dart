import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_tile.dart';
import 'package:catweb/utils/widget.dart';
import 'package:collection/collection.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class SettingSelectionTile<T> extends StatelessWidget {
  const SettingSelectionTile({
    super.key,
    required this.title,
    required this.items,
    required this.value,
    this.useDialog = false,
    this.previousPageTitle,
    this.placeholder,
    this.enabled = true,
  });

  static SettingSelectionTile<int> number({
    required String title,
    required ValueNotifier<int> value,
    required List<int> items,
    bool useDialog = false,
    String? previousPageTitle,
  }) => SettingSelectionTile<int>(
    title: title,
    value: value,
    useDialog: useDialog,
    items: items.map((e) => SelectTileItem(title: e.toString(), value: e)),
    previousPageTitle: previousPageTitle,
  );

  final String title;
  final Iterable<SelectTileItem<T>> items;
  final ValueNotifier<T> value;
  final String? previousPageTitle;
  final bool useDialog;
  final String? placeholder;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return value.obx(
      (v) => SettingTile(
        title: title,
        trailingText:
            items.firstWhereOrNull((e) => e.value == v)?.title ?? placeholder,
        onTap: enabled ? () => _onTap(context) : null,
      ),
    );
  }

  Future<void> _onTap(BuildContext context) async {
    if (useDialog) {
      final result = await showCupertinoSelectDialog<T>(
        context: context,
        items: items,
      );
      if (result != null) {
        value.value = result;
      }
    } else {
      final result = await Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (context) => _SettingSelectionPage(
            title: title,
            value: value,
            items: items,
            previousPageTitle: previousPageTitle,
          ),
        ),
      );
      if (result != null) {
        value.value = result;
      }
    }
  }
}

class _SettingSelectionPage<T> extends StatelessWidget {
  const _SettingSelectionPage({
    super.key,
    required this.title,
    required this.items,
    required this.value,
    this.previousPageTitle,
  });

  final String title;
  final Iterable<SelectTileItem<T>> items;
  final ValueNotifier<T> value;
  final String? previousPageTitle;

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(
        context,
      ),
      navigationBar: CupertinoNavigationBar(
        backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(
          context,
        ),
        middle: Text(title),
        border: null,
        previousPageTitle: previousPageTitle,
      ),
      child: ListView(
        children: [
          CupertinoListSection.insetGrouped(
            hasLeading: false,
            children: items
                .map(
                  (e) => SettingTile(
                    title: e.title,
                    trailing: value.value == e.value
                        ? const Icon(CupertinoIcons.checkmark, size: 18)
                        : const SizedBox(),
                    onTap: () {
                      value.value = e.value;
                      Navigator.of(context).pop();
                    },
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
