import 'package:cupertino_modal_sheet/cupertino_modal_sheet.dart' as sheet;
import 'package:cupertino_ui/cupertino_ui.dart';

export 'package:cupertino_modal_sheet/cupertino_modal_sheet.dart'
    show CupertinoModalSheetRoute;

/// The modal sheet package raises Flutter's interface level. These colors read
/// cupertino_ui's level, so the sheet is marked elevated here as well.
Future<T?> showCupertinoModalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool useRootNavigator = true,
  bool barrierDismissible = true,
}) {
  return sheet.showCupertinoModalSheet<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    builder: (context) {
      return CupertinoUserInterfaceLevel(
        data: CupertinoUserInterfaceLevelData.elevated,
        child: Builder(builder: builder),
      );
    },
  );
}
