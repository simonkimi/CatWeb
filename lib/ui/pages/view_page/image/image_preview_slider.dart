import 'dart:math' as math;

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/ui/pages/view_page/image/controller/image_read_notifier.dart';
import 'package:catweb/ui/widgets/preview_image.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

class ImagePreviewSlider extends StatefulWidget {
  const ImagePreviewSlider({super.key});

  static const barHeight = 50.0;
  static const aspectRatio = 0.618;
  static const gap = 2.0;
  static const itemExtent = barHeight * aspectRatio + gap;

  @override
  State<ImagePreviewSlider> createState() => _ImagePreviewSliderState();
}

class _ImagePreviewSliderState extends State<ImagePreviewSlider> {
  late final ScrollController _scrollController;
  late final ReaderNotifier _reader;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_loadVisible);
    _reader = context.read<ReaderNotifier>()..addListener(_revealCurrent);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _revealCurrent();
    });
  }

  @override
  void dispose() {
    _reader.removeListener(_revealCurrent);
    _scrollController.dispose();
    super.dispose();
  }

  void _revealCurrent() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (!position.hasContentDimensions) return;
    final target = _stripOffset(
      index: _reader.currentPage,
      forward: _reader.isForwardDirection,
      viewport: position.viewportDimension,
      minExtent: position.minScrollExtent,
      maxExtent: position.maxScrollExtent,
    );
    final delta = (target - position.pixels).abs();
    if (delta < 1) return;
    if (delta > position.viewportDimension * 1.5) {
      position.jumpTo(target);
      return;
    }
    position.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }

  void _loadVisible() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (!position.hasContentDimensions) return;
    final info = _reader.imageLoadNotifier.readerInfo;
    final start = math.max(
      0,
      (position.pixels / ImagePreviewSlider.itemExtent).floor(),
    );
    final end = math.min(
      info.itemCount,
      ((position.pixels + position.viewportDimension) /
              ImagePreviewSlider.itemExtent)
          .ceil(),
    );
    for (var index = start; index < end; index++) {
      info.loadIndexModel(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingService = context.read<SettingService>();
    final siteSettings = context.read<SiteService>().siteSettings;
    final info = _reader.imageLoadNotifier.readerInfo;

    return SizedBox(
      height: ImagePreviewSlider.barHeight,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          settingService.readerDirectory,
          siteSettings,
          info,
        ]),
        builder: (context, _) {
          final direction = siteSettings.value.direction(settingService);
          return ListView.builder(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            reverse: direction == ReaderDirection.rtl,
            itemExtent: ImagePreviewSlider.itemExtent,
            itemCount: info.itemCount,
            itemBuilder: (context, index) =>
                _PreviewThumb(index: index, reader: _reader),
          );
        },
      ),
    );
  }
}

double _stripOffset({
  required int index,
  required bool forward,
  required double viewport,
  required double minExtent,
  required double maxExtent,
}) {
  if (maxExtent < minExtent) return minExtent;
  final extent = ImagePreviewSlider.itemExtent;
  final raw = forward ? (index - 1) * extent : (index + 2) * extent - viewport;
  return raw.clamp(minExtent, maxExtent);
}

class _PreviewThumb extends StatelessWidget {
  const _PreviewThumb({required this.index, required this.reader});

  final int index;
  final ReaderNotifier reader;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => reader.jumpToPage(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ImagePreviewSlider.gap / 2,
        ),
        child: Selector<ReaderNotifier, bool>(
          selector: (_, notifier) => notifier.currentPage == index,
          builder: (context, selected, child) {
            return DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                border: selected
                    ? Border.all(color: CupertinoColors.white)
                    : null,
              ),
              child: child,
            );
          },
          child: _PreviewBody(index: index, reader: reader),
        ),
      ),
    );
  }
}

class _PreviewBody extends StatelessWidget {
  const _PreviewBody({required this.index, required this.reader});

  final int index;
  final ReaderNotifier reader;

  @override
  Widget build(BuildContext context) {
    final info = reader.imageLoadNotifier.readerInfo;
    return ListenableBuilder(
      listenable: info,
      builder: (context, _) {
        final item = info.itemAt(index);
        if (item == null) {
          return Center(
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                color: CupertinoColors.white,
                fontSize: 12,
              ),
            ),
          );
        }
        return PreviewImage(
          repository: info.previewRepository,
          model: item.previewImage,
          enableHero: false,
        );
      },
    );
  }
}
