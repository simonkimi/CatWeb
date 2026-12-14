import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/loading/resource_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/ui/pages/view_page/image/controller/reader_load_notifier.dart';
import 'package:catweb/ui/widgets/cupertino_progress_bar.dart';
import 'package:catweb/ui/widgets/image_loader.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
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
    this.vertical = false,
    ChildWidgetBuilder? imageWrapBuilder,
  }) : imageWrapBuilder = imageWrapBuilder ?? _defaultChildBuilder;

  final int index;
  final bool vertical;
  final ChildWidgetBuilder imageWrapBuilder;

  @override
  Widget build(BuildContext context) {
    final loader = context.read<ReaderLoaderNotifier>();
    final state = context.select(
      (ReaderLoaderNotifier notifier) => notifier.stateAt(index),
    );
    final image = loader.imageAt(index);
    final source = loader.source;
    final repository = loader.session.repository;
    Widget placeholder(Widget child) {
      if (!vertical) return child;
      final target = image == null ? source.itemAt(index)?.target : null;
      final direct = target is DirectImageTarget ? target.images.image : null;
      final ratio = repository.aspectRatioFor(
        image ?? direct,
        source is PagedReaderSource ? source.endpoint.defaultAspectRatio : null,
        variant: ImageResourceVariant.reader,
      );
      return AspectRatio(
        aspectRatio: ratio,
        child: FittedBox(fit: BoxFit.scaleDown, child: child),
      );
    }

    final child = switch (state) {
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
        imageBuilder: vertical
            ? (_, bytes) => FittedImage(
                repository: repository,
                model: value,
                bytes: bytes,
                readerFrame: placeholder,
              )
            : null,
        model: value,
        variant: ImageResourceVariant.reader,
        enableHero: false,
        innerImageBuilder: imageWrapBuilder,
        loadingBuilder: (_, progress) => placeholder(_buildLoading(progress)),
        errorBuilder: (_, error, retry) =>
            placeholder(_buildError(error, retry)),
      ),
    };
    return ImageActions(
      index: index,
      loadImage: () => loader.loadImage(index, image: image),
      onRefresh: () => loader.refresh(index),
      onLoadLarger: loader.canLoadQuality(index, ImageQuality.larger)
          ? () => loader.loadQuality(index, ImageQuality.larger)
          : null,
      onLoadOriginal: loader.canLoadQuality(index, ImageQuality.original)
          ? () => loader.loadQuality(index, ImageQuality.original)
          : null,
      child: child,
    );
  }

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
