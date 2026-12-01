import 'package:catweb/ui/theme/colors.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

class SlimBadge extends StatelessWidget {
  const SlimBadge({
    super.key,
    required this.text,
    this.color,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    this.borderRadius = 8,
    this.fontSize = 15,
    this.textColor,
    this.disable = false,
  });

  final Color? color;
  final Color? textColor;
  final String text;
  final EdgeInsets padding;
  final double borderRadius;
  final double fontSize;
  final bool disable;

  @override
  Widget build(BuildContext context) {
    final background = disable
        ? CupertinoColors.systemGrey4.resolveFrom(context)
        : color ?? FixColor.badge.resolveFrom(context);

    return AnimatedContainer(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      duration: const Duration(milliseconds: 100),
      child: SizedBox(
        // Emoji line box is 25 at font size 15; shorter labels stay centered in it.
        height: fontSize * 5 / 3,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: fontSize,
                color:
                    textColor ??
                    (background.isDark
                        ? Colors.white.withValues(alpha: 0.9)
                        : FixColor.text.color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
