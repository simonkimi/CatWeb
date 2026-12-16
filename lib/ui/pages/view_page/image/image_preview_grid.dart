import 'dart:math' as math;

import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/ui/widgets/preview_image.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import 'controller/image_read_notifier.dart';
import 'image_preview_slider.dart';

class ImagePreviewGrid extends StatefulWidget {
  const ImagePreviewGrid({super.key, required this.onSelect});
  final ValueChanged<int> onSelect;

  @override
  State<ImagePreviewGrid> createState() => _ImagePreviewGridState();
}

class _ImagePreviewGridState extends State<ImagePreviewGrid> {
  ScrollController? _scroll;
  int _columns = 0;
  double _extent = 1;
  (int, int)? _window;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted || !_scroll!.hasClients) return;
    final reader = context.read<ReaderNotifier>();
    final source = reader.imageLoadNotifier.source;
    final state = reader.snapshot;
    if (state.failure != null) {
      _window = null;
      return;
    }
    final position = _scroll!.position;
    final start = math.max(0, (position.pixels / _extent).floor() * _columns);
    final end = math.min(
      state.length,
      ((position.pixels + position.viewportDimension) / _extent).ceil() *
          _columns,
    );
    final range = (start, end);
    if (_window == range) return;
    _window = range;
    bool active() => mounted && _window == range && reader.previewing;
    await loadPreviewWindow(source, start, end, reader.currentPage, active);
    final latest = source.snapshot;
    if (active() &&
        end == latest.length &&
        latest.hasNext &&
        (!latest.indexed || latest.totalCount == null) &&
        !latest.loading &&
        latest.failure == null) {
      await source.loadNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reader = context.watch<ReaderNotifier>();
    final source = reader.imageLoadNotifier.source;
    final state = reader.snapshot;
    if (state.failure != null) _window = null;
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              _columns = math.max(1, (box.maxWidth / 150).ceil());
              _extent = (box.maxWidth / _columns * 4 / 3).ceilToDouble() + 28;
              final rows = (state.length / _columns).ceil();
              final center = (reader.currentPage ~/ _columns + .5) * _extent;
              _scroll ??=
                  ScrollController(
                    keepScrollOffset: false,
                    initialScrollOffset: (center - box.maxHeight / 2).clamp(
                      0.0,
                      math.max(0.0, rows * _extent - box.maxHeight),
                    ),
                  )..addListener(
                    () => WidgetsBinding.instance.addPostFrameCallback(
                      (_) => _load(),
                    ),
                  );
              WidgetsBinding.instance.addPostFrameCallback((_) => _load());
              if (state.length == 0 &&
                  !state.hasNext &&
                  !state.loading &&
                  state.failure == null) {
                return const Center(
                  child: Text(
                    '暂无图片',
                    style: TextStyle(color: CupertinoColors.white),
                  ),
                );
              }
              return GridView.builder(
                controller: _scroll,
                padding: EdgeInsets.zero,
                scrollCacheExtent: const ScrollCacheExtent.pixels(0),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _columns,
                  mainAxisExtent: _extent,
                ),
                itemCount: state.length,
                itemBuilder: (context, index) {
                  final item = source.itemAt(index);
                  final selected = index == reader.currentPage;
                  return Semantics(
                    selected: selected,
                    button: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => widget.onSelect(index),
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          border: Border.all(
                            width: 2,
                            color: selected
                                ? CupertinoColors.activeBlue
                                : CupertinoColors.transparent,
                          ),
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: PreviewImage(
                                repository:
                                    reader.imageLoadNotifier.session.repository,
                                model: item?.preview,
                                variant: item?.target is DirectImageTarget
                                    ? ImageResourceVariant.reader
                                    : ImageResourceVariant.preview,
                                enableHero: false,
                                errorBuilder: (_, _, _) => const Center(
                                  child: Icon(
                                    CupertinoIcons.photo,
                                    color: CupertinoColors.systemGrey,
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: CupertinoColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        if (state.failure != null)
          CupertinoButton(
            onPressed: source.retry,
            child: Text('${state.failure!.displayMessage} · 重试', maxLines: 2),
          )
        else if (state.loading)
          const CupertinoActivityIndicator(),
      ],
    );
  }
}
