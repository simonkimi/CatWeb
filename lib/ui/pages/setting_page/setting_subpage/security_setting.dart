import 'dart:io';

import 'package:catweb/data/controller/settings.dart';

import 'package:catweb/i18n.dart';
import 'package:catweb/ui/widgets/cupertino_switch_field.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/setting_group.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_base.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_tile.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

class SecuritySettingPage extends StatelessWidget {
  const SecuritySettingPage({super.key, this.fromSetting = true});

  final bool fromSetting;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<SettingService>();
    return SettingScaffold(
      title: I.of(context).security,
      children: [
        CupertinoListSection.insetGrouped(
          children: [
            SettingTile(
              title: '切到后台后模糊',
              trailing: CupertinoSwitchField(
                scale: 0.9,
                value: controller.blurWhenBackground,
                onChanged: (value) async {
                  if (Platform.isAndroid && value) {
                    showCupertinoConfirmDialog(
                      context: context,
                      useRootNavigator: false,
                      title: '提示',
                      content: I.of(context).blur_android_warning,
                      showCancel: false,
                    );
                  }
                  return value;
                },
              ),
            ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: const SettingGroupTitle('Cookie保护'),
          footer: const SettingGroupTitle(
            '安全模式将保护您登录令牌不被恶意规则窃取, 若您想为某规则单独关闭, 请前往网站设置',
          ),
          children: [
            SettingTile(
              title: '启用安全模式',
              trailing: CupertinoSwitchField(
                scale: 0.9,
                value: controller.protectCookie,
                onChanged: (value) async {
                  if (!value) {
                    return (await showCupertinoConfirmDialog(
                          context: context,
                          useRootNavigator: false,
                          content: '此开关为全局安全模式开关, 若您想为莫规则单独关闭, 请前往设置主页',
                          confineText: '关闭',
                          confineTextColor: CupertinoColors.systemRed
                              .resolveFrom(context),
                        ) !=
                        true);
                  } else {
                    return value;
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // SettingTile _buildSecuritySwitch(BuildContext context) {
  //   return SettingTile(
  //     title: '启用安全模式',
  //     trailing: CupertinoObxSwitch(
  //       scale: 0.9,
  //       value: controller.protectCookie,
  //       onChange: (value) async {
  //         if (!value) {
  //           return (await showCupertinoConfirmDialog(
  //                 context: context,
  //                 content: '此开关为全局安全模式开关, 若您想为莫规则单独关闭, 请前往设置主页',
  //                 confineText: '关闭',
  //                 confineTextColor:
  //                     CupertinoColors.systemRed.resolveFrom(context),
  //               ) !=
  //               true);
  //         } else {
  //           return value;
  //         }
  //       },
  //     ),
  //   );
  // }
}
