import 'package:catweb/ui/widgets/cupertino_divider.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/utils/widget.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class SettingIconDivider extends StatelessWidget {
  const SettingIconDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoDivider(
      height: 1,
      padding: EdgeInsets.only(left: 54),
    );
  }
}

class SettingDivider extends StatelessWidget {
  const SettingDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoDivider(
      height: 1,
      padding: EdgeInsets.only(left: 10),
    );
  }
}

class SettingTileTrailing extends StatelessWidget {
  const SettingTileTrailing({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(text),
        const Icon(
          CupertinoIcons.forward,
          size: 18,
          color: CupertinoColors.inactiveGray,
        ),
      ],
    );
  }
}

class SettingTile extends StatelessWidget {
  const SettingTile({
    super.key,
    required this.title,
    this.color,
    this.icon,
    this.onTap,
    this.trailing,
    this.trailingText,
    this.autoImplyTrailing = true,
  });

  final String title;
  final Color? color;
  final IconData? icon;
  final VoidCallback? onTap;
  final Widget? trailing;
  final String? trailingText;
  final bool autoImplyTrailing;

  @override
  Widget build(BuildContext context) {
    return GlassListTile(
      title: Text(title),
      onTap: onTap,
      leading: icon != null && color != null
          ? Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, size: 16, color: CupertinoColors.white),
            )
          : null,
      trailing: _trailing(context),
    );
  }

  Widget? _trailing(BuildContext context) {
    final info = trailingText == null
        ? null
        : Text(
            trailingText!,
            style: TextStyle(
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
              fontSize: 17,
            ),
          );
    final disclosure =
        trailing ?? (autoImplyTrailing ? GlassListTile.chevron : null);
    if (info == null) return disclosure;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        info,
        if (disclosure != null) ...[const SizedBox(width: 6), disclosure],
      ],
    );
  }
}

class SettingNumberTile extends StatelessWidget {
  const SettingNumberTile({
    super.key,
    required this.value,
    required this.title,
  });

  final String title;
  final ValueNotifier<int> value;

  @override
  Widget build(BuildContext context) {
    return value.obx(
      (v) => SettingTile(
        title: title,
        trailingText: v.toString(),
        onTap: () {
          showCupertinoInputDialog(
            context,
            initialValue: v.toString(),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ).then((e) {
            if (e != null) {
              value.value = int.tryParse(e) ?? value.value;
            }
          });
        },
      ),
    );
  }
}
