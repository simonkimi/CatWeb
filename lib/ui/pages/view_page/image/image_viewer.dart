import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/loading/resource_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/ui/pages/view_page/image/controller/reader_load_notifier.dart';
import 'package:catweb/ui/widgets/cupertino_progress_bar.dart';
import 'package:catweb/ui/widgets/image_loader.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';

import 'image_actions.dart';

typedef ChildWidgetBuilder = Widget Function(
  BuildContext context,
  Widget child,
);

Widget _defaultChildBuilder(BuildContext context, Widget child) => child;

class ImageViewer extends StatelessWidget {
  const ImageViewer({
    super.key,
    required this.index,
    this.strip = false,
    this.pagedVertical = false,
    ChildWidgetBuilder? imageWrapBuilder,
  }) : imageWrapBuilder = imageWrapBuilder ?? _defaultChildBuilder;

  final int index;
  final bool strip;
  final bool pagedVertical;
  final ChildWidgetBuilder imageWrapBuilder;

  @override
  Widget build(BuildContext context) {
    final loader = context.read<ReaderLoaderNotifier>();
    final state = context.select(
      (ReaderLoaderNotifier notifier) => strip && !notifier.inStripWindow(index)
          ? const ResourceSnapshot<ImageResult>.idle()
          : notifier.stateAt(index),
    );
    final image = loader.imageAt(index);
    final source = loader.source;
    final repository = loader.session.repository;
    Widget placeholder(Widget child) {
      if (!strip) return child;
      final target = image == null ? source.itemAt(index)?.target : null;
      final direct = target is DirectImageTarget ? target.images.image : null;
      final ratio =
          loader.ratios[index] ??
          repository.aspectRatioFor(
            image ?? direct,
            source is PagedReaderSource
                ? source.endpoint.defaultAspectRatio
                : null,
            variant: ImageResourceVariant.reader,
          );
      return AspectRatio(
        aspectRatio: ratio,
        child: FittedBox(fit: BoxFit.scaleDown, child: child),
      );
    }

    final child = switch (state) {
      ResourceIdle<ImageResult>() when strip => placeholder(_buildIndexText()),
      ResourceIdle<ImageResult>() ||
      ResourceLoading<ImageResult>() => placeholder(_buildLoading()),
      ResourceFailure<ImageResult>(:final failure) => placeholder(
        _buildError(failure.displayMessage, () => loader.retry(index)),
      ),
      ResourceSuccess<ImageResult>(:final value)
          when value.url?.trim().isNotEmpty != true =>
        placeholder(
          const Center(
            child: Text('暂无图片', style: TextStyle(color: CupertinoColors.white)),
          ),
        ),
      ResourceSuccess<ImageResult>(:final value) => ImageLoader(
        repository: repository,
        imageBuilder: strip || pagedVertical
            ? (_, bytes) => FittedImage(
                repository: repository,
                model: value,
                bytes: bytes,
                readerFrame: placeholder,
                readerImage: (ratio, child) {
                  if (loader.imageAt(index) == value) {
                    loader.ratios[index] = ratio;
                  }
                  if (!pagedVertical) {
                    return AspectRatio(aspectRatio: ratio, child: child);
                  }
                  return LayoutBuilder(
                    builder: (_, constraints) => _PagedImage(
                      viewport: constraints.biggest,
                      ratio: ratio,
                      child: child,
                    ),
                  );
                },
              )
            : null,
        model: value,
        variant: ImageResourceVariant.reader,
        enableHero: false,
        innerImageBuilder: imageWrapBuilder,
        loadingBuilder: (_, progress) => placeholder(_buildLoading(progress)),
        errorBuilder: (_, error, retry) => placeholder(
          loader.session.offline
              ? _offlineMissing(retry)
              : _buildError(error, retry),
        ),
      ),
    };
    return ImageActions(
      index: index,
      loadImage: () => loader.loadImage(index, image: image),
      onRefresh: loader.session.offline ? null : () => loader.refresh(index),
      onLoadLarger: loader.canLoadQuality(index, ImageQuality.larger)
          ? () => loader.loadQuality(index, ImageQuality.larger)
          : null,
      onLoadOriginal: loader.canLoadQuality(index, ImageQuality.original)
          ? () => loader.loadQuality(index, ImageQuality.original)
          : null,
      child: child,
    );
  }

  Widget _offlineMissing(VoidCallback retry) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIndexText(),
        const Text(
          '图片尚未缓存或文件缺失',
          style: TextStyle(color: CupertinoColors.white),
        ),
        CupertinoButton(onPressed: retry, child: const Text('重新读取')),
      ],
    ),
  );

  Widget _buildError(Object? error, VoidCallback retry) {
    return _buildCenterColumn([
      _buildIndexText(),
      const SizedBox(height: 24),
      Text(
        '图片加载失败：$error',
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: CupertinoColors.white),
      ),
      CupertinoButton(onPressed: retry, child: const Text('重试')),
    ]);
  }

  Widget _buildLoading([double? progress]) {
    return _buildCenterColumn([
      _buildIndexText(),
      const SizedBox(height: 50),
      if (progress == null)
        const CupertinoInfProgress()
      else
        CupertinoProgress(progress: progress),
    ]);
  }

  Widget _buildIndexText() {
    return Text(
      '${index + 1}',
      style: const TextStyle(
        color: CupertinoColors.white,
        fontSize: 60,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildCenterColumn(List<Widget> children) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: children,
    );
  }
}

class _PagedImage extends HookWidget {
  const _PagedImage({
    required this.viewport,
    required this.ratio,
    required this.child,
  });

  final Size viewport;
  final double ratio;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = Size(viewport.width, viewport.width / ratio);
    // PhotoView 用中心坐标判断翻页边界，长图的初始偏移对齐顶部。
    final top = (size.height - viewport.height).clamp(0.0, size.height) / 2;
    final controller = useMemoized(
      () => PhotoViewController(initialPosition: Offset(0, top)),
      [top],
    );
    useEffect(() => controller.dispose, [controller]);
    return PhotoView.customChild(
      key: ObjectKey(controller),
      controller: controller,
      // 让 PhotoView 的 originalSize 对应两倍适宽。
      childSize: size * 2,
      minScale: 0.5,
      initialScale: 0.5,
      maxScale: 2.5,
      strictScale: true,
      filterQuality: FilterQuality.none,
      scaleStateCycle: (current) => current == PhotoViewScaleState.initial
          ? PhotoViewScaleState.originalSize
          : PhotoViewScaleState.initial,
      child: child,
    );
  }
}
