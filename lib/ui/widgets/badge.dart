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
    this.contentScale = 5 / 3,
    this.textColor,
    this.disable = false,
  });

  final Color? color;
  final Color? textColor;
  final String text;
  final EdgeInsets padding;
  final double borderRadius;
  final double fontSize;

  /// `null` sizes the chip to the text. The default fits an emoji line box.
  final double? contentScale;
  final bool disable;

  Widget _label(Color background) {
    final text = Text(
      this.text,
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
    );
    final scale = contentScale;
    if (scale == null) return text;
    return SizedBox(
      // Emoji line box is 25 at font size 15; shorter labels stay centered in it.
      height: fontSize * scale,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [text],
      ),
    );
  }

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
      child: _label(background),
    );
  }
}
