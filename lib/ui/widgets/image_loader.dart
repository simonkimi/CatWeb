import 'dart:async';
import 'dart:typed_data';

import 'package:catweb/data/loading/resource_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/ui/widgets/dark_image.dart';
import 'package:catweb/utils/debug.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:extended_image/extended_image.dart';
import 'package:material_ui/material_ui.dart';

typedef ImageWidgetBuilder = Widget Function(
  BuildContext context,
  Uint8List imgData,
);
typedef LoadingWidgetBuilder = Widget Function(
  BuildContext context,
  double? progress,
);
typedef ErrorBuilder = Widget Function(
  BuildContext context,
  Object? err,
  VoidCallback reload,
);
typedef WidgetBuilder = Widget Function(BuildContext context, Widget child);

class ImageLoader extends StatefulWidget {
  const ImageLoader({
    super.key,
    required this.repository,
    required this.model,
    this.imageBuilder,
    this.errorBuilder,
    this.hasSize = false,
    this.loadingBuilder,
    this.imageWidgetBuilder,
    this.innerImageBuilder,
    this.enableHero = true,
    this.variant = ImageResourceVariant.preview,
  });

  final ImageRepository repository;
  final ImageResult model;
  final ImageWidgetBuilder? imageBuilder;
  final ErrorBuilder? errorBuilder;
  final bool hasSize;
  final bool enableHero;
  final ImageResourceVariant variant;
  final LoadingWidgetBuilder? loadingBuilder;
  final WidgetBuilder? imageWidgetBuilder;
  final WidgetBuilder? innerImageBuilder;

  @override
  State<ImageLoader> createState() => _ImageLoaderState();
}

class _ImageLoaderState extends State<ImageLoader> {
  late ResourceHandle<ImageResourceKey, Uint8List> _handle;
  StreamSubscription<ResourceSnapshot<Uint8List>>? _subscription;
  late ResourceSnapshot<Uint8List> _state;

  ErrorBuilder get errorBuilder => widget.errorBuilder ?? _defaultErrorBuilder;
  LoadingWidgetBuilder get loadingBuilder =>
      widget.loadingBuilder ?? _defaultLoadingBuilder;
  ImageWidgetBuilder get imageBuilder =>
      widget.imageBuilder ?? _defaultImageBuilder;
  WidgetBuilder get imageWidgetBuilder =>
      widget.imageWidgetBuilder ?? _defaultWidgetBuilder;
  WidgetBuilder get innerImageBuilder =>
      widget.innerImageBuilder ?? _defaultWidgetBuilder;

  ImageResourceDescriptor get _descriptor =>
      ImageResourceDescriptor.fromImage(widget.model, widget.variant);

  @override
  void initState() {
    super.initState();
    _acquire();
  }

  @override
  void didUpdateWidget(ImageLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository ||
        oldWidget.model.url != widget.model.url ||
        oldWidget.model.transformerId != widget.model.transformerId ||
        oldWidget.model.cacheKey != widget.model.cacheKey ||
        oldWidget.model.processingContext != widget.model.processingContext ||
        oldWidget.variant != widget.variant) {
      final oldHandle = _handle;
      final oldSubscription = _subscription;
      _subscription = null;
      _acquire();
      unawaited(_release(oldHandle, oldSubscription));
    }
  }

  void _acquire() {
    _handle = widget.repository.acquire(_descriptor, variant: widget.variant);
    _state = _handle.state;
    _subscription = _handle.states.listen((state) {
      if (mounted) setState(() => _state = state);
    });
  }

  @override
  Widget build(BuildContext context) {
    return switch (_state) {
      ResourceIdle<Uint8List>() => loadingBuilder(context, null),
      ResourceLoading<Uint8List>(:final progress) => loadingBuilder(
        context,
        progress?.fraction,
      ),
      ResourceFailure<Uint8List>(:final failure) => errorBuilder(
        context,
        failure.error,
        _handle.retry,
      ),
      ResourceSuccess<Uint8List>(:final value) => imageWidgetBuilder(
        context,
        imageBuilder(context, value),
      ),
    };
  }

  Future<void> _release(
    ResourceHandle<ImageResourceKey, Uint8List> handle,
    StreamSubscription<ResourceSnapshot<Uint8List>>? subscription,
  ) async {
    await subscription?.cancel();
    await handle.release();
  }

  @override
  void dispose() {
    unawaited(_release(_handle, _subscription));
    _subscription = null;
    super.dispose();
  }

  Widget _defaultImageBuilder(BuildContext context, Uint8List imgData) {
    late Widget child;
    final model = widget.model;
    if (model.width != null && model.height != null) {
      child = ExtendedImage(
        width: model.width,
        height: model.height,
        image: MemoryImage(imgData),
        loadStateChanged: (state) {
          if (state.extendedImageLoadState != LoadState.completed) return null;
          final cropped = model.x != null || model.y != null;
          final image = ExtendedRawImage(
            image: state.extendedImageInfo?.image,
            width: model.width,
            height: model.height,
            fit: BoxFit.fill,
            sourceRect: cropped
                ? Rect.fromLTWH(
                    model.x ?? 0,
                    model.y ?? 0,
                    model.width!,
                    model.height!,
                  )
                : null,
            scale: cropped ? 0.2 : 1,
          );
          return AspectRatio(
            aspectRatio: model.width! / model.height!,
            child: FittedBox(
              fit: BoxFit.contain,
              child: innerImageBuilder(context, image),
            ),
          );
        },
      );
    } else {
      child = Center(child: innerImageBuilder(context, Image.memory(imgData)));
    }

    final displayed = DarkWidget(child: child);
    return widget.enableHero
        ? Hero(
            tag: widget.model.cacheKey ?? widget.model.url!,
            child: displayed,
          )
        : displayed;
  }
}

Widget _defaultWidgetBuilder(BuildContext context, Widget widget) => widget;

Widget _defaultErrorBuilder(
  BuildContext context,
  Object? err,
  VoidCallback reload,
) {
  if (err is DioException) {
    logger.e('图片网络错误: ${err.requestOptions.path}');
  } else {
    logger.e('图片加载错误', err);
  }
  return GestureDetector(
    onTap: reload,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.info),
        Padding(
          padding: const EdgeInsets.only(right: 5, left: 5, top: 5),
          child: Text(err?.toString() ?? '', maxLines: 5),
        ),
      ],
    ),
  );
}

Widget _defaultLoadingBuilder(BuildContext context, double? progress) {
  return const Center(
    child: SizedBox(width: 24, height: 24, child: CupertinoActivityIndicator()),
  );
}

/// 预览图的占位、失败和完成状态共用外框。
class ImageCover extends StatelessWidget {
  const ImageCover({
    super.key,
    required this.repository,
    required this.model,
    this.defaultAspectRatio,
    this.enableHero = true,
  });

  final ImageRepository repository;
  final ImageResult? model;
  final double? defaultAspectRatio;
  final bool enableHero;

  @override
  Widget build(BuildContext context) {
    final image = model;
    return AspectRatio(
      aspectRatio: repository.aspectRatioFor(image, defaultAspectRatio),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: image == null || image.url?.trim().isNotEmpty != true
            ? const ColoredBox(
                color: CupertinoColors.systemGrey5,
                child: Center(
                  child: Icon(
                    CupertinoIcons.photo,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
              )
            : ImageLoader(
                repository: repository,
                model: image,
                errorBuilder: (_, error, retry) => GestureDetector(
                  onTap: retry,
                  behavior: HitTestBehavior.opaque,
                  child: const Center(child: Icon(CupertinoIcons.refresh)),
                ),
                imageWidgetBuilder: (_, child) => enableHero
                    ? Hero(tag: image.cacheKey ?? image.url!, child: child)
                    : child,
                imageBuilder: (_, bytes) => FittedImage(
                  repository: repository,
                  model: image,
                  bytes: bytes,
                ),
              ),
      ),
    );
  }
}

/// 封面填满已有外框，纵向阅读图在解码后按原比例撑开。
class FittedImage extends StatelessWidget {
  const FittedImage({
    super.key,
    required this.repository,
    required this.model,
    required this.bytes,
    this.readerFrame,
    this.readerImage,
  });
  final ImageRepository repository;
  final ImageResult model;
  final Uint8List bytes;
  final Widget Function(Widget)? readerFrame;
  final Widget Function(double ratio, Widget child)? readerImage;

  @override
  Widget build(BuildContext context) {
    final reader = readerFrame != null;
    final fit = reader ? BoxFit.contain : BoxFit.cover;
    return DarkWidget(
      child: ExtendedImage(
        image: MemoryImage(bytes),
        fit: fit,
        loadStateChanged: (state) {
          final image = state.extendedImageInfo?.image;
          if (state.extendedImageLoadState == LoadState.loading) {
            return readerFrame?.call(const CupertinoActivityIndicator());
          }
          if (image == null) {
            return readerFrame?.call(
              CupertinoButton(
                onPressed: state.reLoadImage,
                child: const Text('解码失败，点击重试'),
              ),
            );
          }
          final declared = model.declaredAspectRatio;
          final cropped =
              declared != null && (model.x != null || model.y != null);
          final ratio = cropped ? declared : image.width / image.height;
          if (declared == null) {
            repository.rememberAspectRatio(
              model,
              reader
                  ? ImageResourceVariant.reader
                  : ImageResourceVariant.preview,
              ratio,
            );
          }
          final child = FittedBox(
            fit: fit,
            clipBehavior: Clip.hardEdge,
            child: ExtendedRawImage(
              image: image,
              width: cropped ? model.width : image.width.toDouble(),
              height: cropped ? model.height : image.height.toDouble(),
              // 先填满单张裁剪区域，再由外层按比例缩放，避免沿用整张雪碧图的比例。
              fit: cropped ? BoxFit.fill : null,
              sourceRect: cropped
                  ? Rect.fromLTWH(
                      model.x ?? 0,
                      model.y ?? 0,
                      model.width!,
                      model.height!,
                    )
                  : null,
            ),
          );
          return readerImage?.call(ratio, child) ??
              (reader ? AspectRatio(aspectRatio: ratio, child: child) : child);
        },
      ),
    );
  }
}
