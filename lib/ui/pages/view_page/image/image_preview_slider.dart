import 'dart:async';
import 'dart:math' as math;

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/ui/pages/view_page/image/controller/image_read_notifier.dart';
import 'package:catweb/ui/widgets/preview_image.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import 'controller/reader_load_notifier.dart';

class ImagePreviewSlider extends StatefulWidget {
  const ImagePreviewSlider({super.key});

  static const barHeight = 50.0;
  static const gap = 2.0;

  /// 必须是整数。百万级 itemCount 乘上 32.9 这类小数后，总长度不再是 itemExtent 的整数倍，
  /// 固定长度列表会在调试模式里断言失败。
  static const itemExtent = 33.0;

  @override
  State<ImagePreviewSlider> createState() => _ImagePreviewSliderState();
}

class _ImagePreviewSliderState extends State<ImagePreviewSlider> {
  late final ScrollController _scrollController;
  late final ReaderNotifier _reader;
  int? _windowStart;
  int? _windowEnd;
  int _loadGeneration = 0;
  int? _revealed;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_loadVisible);
    _reader = context.read<ReaderNotifier>()..addListener(_revealCurrent);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _revealCurrent();
      _loadVisible();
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
    // 分页状态变化也会通知监听器，不能把正在浏览缩略图的用户拉回去。
    if (_revealed == _reader.currentPage) return;
    _revealed = _reader.currentPage;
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
      _windowStart = null;
      _windowEnd = null;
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
    final info = _reader.imageLoadNotifier.source;
    final start = math.max(
      0,
      (position.pixels / ImagePreviewSlider.itemExtent).floor(),
    );
    final end = math.min(
      info.snapshot.length,
      ((position.pixels + position.viewportDimension) /
              ImagePreviewSlider.itemExtent)
          .ceil(),
    );
    if (start == _windowStart && end == _windowEnd) return;
    _windowStart = start;
    _windowEnd = end;
    final current = _reader.currentPage;
    final generation = ++_loadGeneration;
    // 等滚动布局完成后再触发可能同步发布快照的分页请求。
    scheduleMicrotask(() => _loadWindow(generation, start, end, current));
  }

  /// 当前下标先取回，再向后、再向前。同一页的后续下标会立刻返回，所以实际按页串行。
  Future<void> _loadWindow(
    int generation,
    int start,
    int end,
    int current,
  ) async {
    final info = _reader.imageLoadNotifier.source;
    for (final index in _windowOrder(start, end, current)) {
      if (!mounted ||
          generation != _loadGeneration ||
          info.snapshot.failure != null) {
        return;
      }
      await info.ensureIndex(index);
    }
  }

  Iterable<int> _windowOrder(int start, int end, int current) sync* {
    if (current >= start && current < end) {
      for (var index = current; index < end; index++) {
        yield index;
      }
      for (var index = current - 1; index >= start; index--) {
        yield index;
      }
      return;
    }
    for (var index = start; index < end; index++) {
      yield index;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingService = context.read<SettingService>();
    final siteSettings = context.read<SiteService>().siteSettings;
    final info = _reader.imageLoadNotifier.source;

    return SizedBox(
      height: ImagePreviewSlider.barHeight,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          settingService.readerDirectory,
          siteSettings,
          _reader,
        ]),
        builder: (context, _) {
          final direction = siteSettings.value.direction(settingService);
          return ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              reverse: direction == ReaderDirection.rtl,
              itemExtent: ImagePreviewSlider.itemExtent,
              itemCount: info.snapshot.length,
              itemBuilder: (context, index) =>
                  _PreviewThumb(index: index, reader: _reader),
            ),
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
    final info = reader.imageLoadNotifier.source;
    return ListenableBuilder(
      listenable: reader,
      builder: (context, _) {
        final item = info.itemAt(index);
        // 直连站点缩略图就是原图，避免预览条绕过条漫加载窗口。
        if (item == null ||
            (reader.layout.continuous &&
                item.target is DirectImageTarget &&
                !context.select(
                  (ReaderLoaderNotifier loader) => loader.inStripWindow(index),
                ))) {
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
          repository: reader.imageLoadNotifier.session.repository,
          model: item.preview,
          variant: item.target is DirectImageTarget
              ? ImageResourceVariant.reader
              : ImageResourceVariant.preview,
          errorBuilder: (_, _, _) => const Center(
            child: Icon(
              CupertinoIcons.photo,
              size: 16,
              color: CupertinoColors.systemGrey,
            ),
          ),
          enableHero: false,
        );
      },
    );
  }
}
