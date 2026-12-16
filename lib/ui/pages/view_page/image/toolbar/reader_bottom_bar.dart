import 'dart:ui';

import 'package:catweb/ui/theme/colors.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:provider/provider.dart';

import '../preview/image_preview_slider.dart';
import '../preview/scrub_preview.dart';
import '../controller/image_read_notifier.dart';
import 'image_slider.dart';
import 'reader_top_bar.dart';

class ReaderBottomBar extends HookWidget {
  const ReaderBottomBar({super.key, required this.offset});
  final Animation<Offset> offset;

  @override
  Widget build(BuildContext context) {
    final target = useState<({int index, double fraction, String caption})?>(
      null,
    );
    final active = useState(offset.value.dy == 0);
    useEffect(() {
      void sync() {
        active.value = offset.value.dy == 0;
        if (!active.value) target.value = null;
      }

      offset.addListener(sync);
      return () => offset.removeListener(sync);
    }, [offset]);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              color: FixColor.navigationBarBackground.darkColor,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(5, 8, 5, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _ChapterNavigation(),
                    const ImagePreviewSlider(),
                    CupertinoImageSlider(
                      key: ValueKey(active.value),
                      onScrub: (index, fraction, caption) {
                        target.value = index == null
                            ? null
                            : (
                                index: index,
                                fraction: fraction,
                                caption: caption,
                              );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (target.value case final t?)
          Positioned.fill(
            child: IgnorePointer(
              child: LayoutBuilder(
                builder: (context, box) {
                  final width = box.maxWidth;
                  final height =
                      (MediaQuery.sizeOf(context).height - box.maxHeight - 80)
                          .clamp(36.0, 164.0);
                  final x = 26 + (width - 52) * t.fraction;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        bottom: box.maxHeight + 8,
                        left: (x - 52).clamp(
                          0.0,
                          (width - 104).clamp(0.0, width),
                        ),
                        width: 104,
                        height: height,
                        child: ScrubPreview(
                          key: ValueKey(t.index),
                          index: t.index,
                          caption: t.caption,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _ChapterNavigation extends HookWidget {
  const _ChapterNavigation();

  @override
  Widget build(BuildContext context) {
    final reader = context.watch<ReaderNotifier>();
    final chapters = reader.chapters;
    useStream(chapters?.changes);
    if (chapters == null) return const SizedBox.shrink();
    final previous = reader.atStart && chapters.hasPrevious;
    final next = reader.atEnd && chapters.hasNext;
    return Row(
      children: [
        if (previous)
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            onPressed: chapters.busy
                ? null
                : () => switchReaderChapter(chapters.previousChapter),
            child: const Text('上一章'),
          ),
        const Spacer(),
        if (chapters.busy)
          const CupertinoActivityIndicator(color: CupertinoColors.white),
        const Spacer(),
        if (next)
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            onPressed: chapters.busy
                ? null
                : () => switchReaderChapter(chapters.nextChapter),
            child: const Text('下一章'),
          ),
      ],
    );
  }
}
