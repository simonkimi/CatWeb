import 'dart:io';

import 'package:catweb/data/controller/settings.dart';

import 'package:catweb/i18n.dart';
import 'package:catweb/ui/widgets/cupertino_switch_field.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_base.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_tile.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';

class SecuritySettingPage extends StatelessWidget {
  const SecuritySettingPage({super.key, this.fromSetting = true});

  final bool fromSetting;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<SettingService>();
    return SettingScaffold(
      fromSetting: fromSetting,
      title: I.of(context).security,
      children: [
        GlassGroupedSection(
          surfaceStyle: GlassSurfaceStyle.solid,
          children: [
            SettingTile(
              title: '切到后台后模糊',
              autoImplyTrailing: false,
              trailing: CupertinoSwitchField(
                value: controller.blurWhenBackground,
                onChanged: (value) async {
                  if (Platform.isAndroid && value) {
                    await GlassDialog.show<void>(
                      context: context,
                      barrierDismissible: true,
                      title: '提示',
                      message: I.of(context).blur_android_warning,
                      actions: [
                        GlassDialogAction(
                          label: I.of(context).positive,
                          isPrimary: true,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    );
                  }
                  return value;
                },
              ),
            ),
          ],
        ),
        GlassGroupedSection(
          surfaceStyle: GlassSurfaceStyle.solid,
          header: const Text('Cookie保护'),
          footer: const Text('安全模式将保护您登录令牌不被恶意规则窃取, 若您想为某规则单独关闭, 请前往网站设置'),
          children: [
            SettingTile(
              title: '启用安全模式',
              autoImplyTrailing: false,
              trailing: CupertinoSwitchField(
                value: controller.protectCookie,
                onChanged: (value) async {
                  if (value) return value;
                  final confirmed = await GlassDialog.show<bool>(
                    context: context,
                    barrierDismissible: true,
                    message: '此开关为全局安全模式开关, 若您想为莫规则单独关闭, 请前往设置主页',
                    actions: [
                      GlassDialogAction(
                        label: I.of(context).negative,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                      GlassDialogAction(
                        label: '关闭',
                        isDestructive: true,
                        onPressed: () => Navigator.of(context).pop(true),
                      ),
                    ],
                  );
                  return confirmed != true;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
