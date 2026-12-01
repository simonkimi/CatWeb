import 'package:cupertino_ui/cupertino_ui.dart';

extension ContextHelper on BuildContext {
  bool get isDarkMode => CupertinoTheme.brightnessOf(this) == Brightness.dark;

  void pop<T extends Object?>([T? result]) {
    Navigator.of(this).pop(result);
  }
}
