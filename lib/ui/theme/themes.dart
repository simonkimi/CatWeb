import 'dart:io';

import 'package:catweb/utils/context_helper.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:catweb/ui/theme/colors.dart';

Color cupertinoLightColors(BuildContext context, int index) {
  final shade = context.isDarkMode ? 700 : 100;
  final list = <MaterialColor>[
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
    Colors.purple,
  ].map((e) => e[shade]!).toList();
  return list[index % list.length];
}

CupertinoThemeData defaultTheme({Brightness? brightness}) {
  return CupertinoThemeData(
    brightness: brightness,
    primaryColor: CupertinoColors.systemBlue,
    primaryContrastingColor: CupertinoColors.white,
    scaffoldBackgroundColor: FixColor.scaffoldBackgroundColor,
    barBackgroundColor: FixColor.navigationBarBackground,
    textTheme: _textTheme(),
  );
}

CupertinoTextThemeData _textTheme() {
  const base = CupertinoTextThemeData();
  final font = systemFont();
  TextStyle withFont(TextStyle style) => style.copyWith(
    fontFamily: font.fontFamily,
    fontFamilyFallback: font.fontFamilyFallback,
  );
  return base.copyWith(
    textStyle: withFont(base.textStyle),
    actionTextStyle: withFont(base.actionTextStyle),
    tabLabelTextStyle: withFont(base.tabLabelTextStyle),
    navTitleTextStyle: withFont(base.navTitleTextStyle),
    navLargeTitleTextStyle: withFont(base.navLargeTitleTextStyle),
    navActionTextStyle: withFont(base.navActionTextStyle),
    pickerTextStyle: withFont(base.pickerTextStyle),
    dateTimePickerTextStyle: withFont(base.dateTimePickerTextStyle),
  );
}

TextStyle systemFont() {
  if (Platform.isWindows) {
    return const TextStyle(fontFamily: 'Microsoft YaHei UI');
  }
  if (Platform.isMacOS || Platform.isIOS) {
    return const TextStyle(fontFamily: 'PingFang SC');
  }
  if (Platform.isLinux) {
    return const TextStyle(
      fontFamily: 'Noto Sans CJK SC',
      fontFamilyFallback: [
        'Noto Sans CJK JP',
        'WenQuanYi Micro Hei',
        'Source Han Sans SC',
        'DejaVu Sans',
      ],
    );
  }
  return const TextStyle(fontFamily: 'Roboto');
}
