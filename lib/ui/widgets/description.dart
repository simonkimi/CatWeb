import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_linkify/flutter_linkify.dart';

import '../theme/colors.dart';

class DescriptionWidget extends HookWidget {
  const DescriptionWidget({super.key, required this._text});

  final String _text;

  @override
  Widget build(BuildContext context) {
    final isExtended = useState<bool>(false);

    return LayoutBuilder(
      builder: (context, constraints) {
        final textStyle = TextStyle(
          fontSize: 14,
          color: FixColor.text.resolveFrom(context),
        );
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final overflow =
            (TextPainter(
                  maxLines: 3,
                  textDirection: TextDirection.ltr,
                  text: TextSpan(text: _text, style: textStyle),
                )..layout(maxWidth: maxWidth))
                .didExceedMaxLines;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Linkify(
                        text: _text,
                        overflow: TextOverflow.ellipsis,
                        maxLines: isExtended.value ? 100 : 3,
                        options: const LinkifyOptions(looseUrl: true),
                        style: TextStyle(
                          height: 1.1,
                          fontSize: 14,
                          color: FixColor.title.resolveFrom(context),
                        ),
                      ),
                    ),
                  ],
                ),
                if (overflow && !isExtended.value)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: _buildMore(context, isExtended),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildMore(BuildContext context, ValueNotifier<bool> isExtended) {
    return GestureDetector(
      onTap: () {
        isExtended.value = true;
      },
      child: Stack(
        children: [
          ShaderMask(
            blendMode: BlendMode.src,
            shaderCallback: (bounds) {
              return LinearGradient(
                colors: [
                  CupertinoTheme.of(
                    context,
                  ).scaffoldBackgroundColor.withValues(alpha: 0),
                  CupertinoTheme.of(context).scaffoldBackgroundColor,
                  CupertinoTheme.of(context).scaffoldBackgroundColor,
                ],
                stops: const [0, 0.65, 1],
              ).createShader(bounds);
            },
            child: Container(
              width: 100,
              height: 15,
              color: CupertinoTheme.of(context).scaffoldBackgroundColor,
            ),
          ),
          const Positioned(
            right: 0,
            bottom: 0,
            child: Text(
              '更多',
              style: TextStyle(
                height: 1,
                color: CupertinoColors.activeBlue,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
