import 'dart:math' as math;

import 'package:catweb/ui/widgets/cupertino_divider.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class GalleryActionBar extends StatelessWidget {
  const GalleryActionBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = (MediaQuery.textScalerOf(context).scale(12) / 12)
                  .clamp(1.0, 1.5);
              final width = math.min(96 * scale, constraints.maxWidth);
              return Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final child in children)
                    SizedBox(width: width, child: child),
                ],
              );
            },
          ),
        ),
        const CupertinoDivider(height: 1),
      ],
    );
  }
}

class GalleryActionButton extends StatelessWidget {
  const GalleryActionButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onPressed,
    this.selected = false,
  });

  final String title;
  final Widget icon;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        minimumSize: const Size(44, 56),
        onPressed: onPressed,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 24,
              child: Center(
                child: IconTheme.merge(
                  data: const IconThemeData(size: 24),
                  child: icon,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.25,
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
