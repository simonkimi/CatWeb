import 'dart:typed_data';

import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/ui/theme/colors.dart';
import 'package:catweb/ui/widgets/badge.dart';
import 'package:catweb/ui/widgets/dark_image.dart';
import 'package:catweb/ui/widgets/image_loader.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:extended_image/extended_image.dart';

class WaterfallCard extends StatelessWidget {
  const WaterfallCard({
    super.key,
    required this.model,
    required this.repository,
    required this.onTap,
  });

  final ListParserResultItem model;
  final ImageRepository repository;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = model.title?.display();
    final badges = model.badges?.where((badge) => badge.text != null).toList();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: _coverAspectRatio(model.previewImage),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: _buildCover(),
            ),
          ),
          if (title != null && title.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: FixColor.title.resolveFrom(context),
                fontSize: 13,
                height: 1.2,
              ),
            ),
          ],
          if (badges != null && badges.isNotEmpty) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 2,
              runSpacing: 2,
              children: [
                for (final badge in badges)
                  SlimBadge(
                    color: parseColorString(badge.color),
                    text: badge.text!.display(),
                    fontSize: 11,
                    contentScale: null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 1,
                    ),
                    borderRadius: 5,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCover() {
    final image = model.previewImage;
    if (image == null || image.url?.trim().isNotEmpty != true) {
      return const ColoredBox(
        color: CupertinoColors.systemGrey5,
        child: Center(
          child: Icon(CupertinoIcons.photo, color: CupertinoColors.systemGrey),
        ),
      );
    }
    return ImageLoader(
      repository: repository,
      model: image,
      imageWidgetBuilder: (context, child) => SizedBox.expand(child: child),
      imageBuilder: (context, bytes) => _coverImage(image, bytes),
    );
  }
}

const _fallbackAspectRatio = 3 / 4;

double _coverAspectRatio(ImageResult? image) {
  final width = image?.width;
  final height = image?.height;
  if (width == null || height == null || width <= 0 || height <= 0) {
    return _fallbackAspectRatio;
  }
  return width / height;
}

Widget _coverImage(ImageResult image, Uint8List bytes) {
  final width = image.width;
  final height = image.height;
  if (width == null || height == null || width <= 0 || height <= 0) {
    return DarkWidget(child: Image.memory(bytes, fit: BoxFit.cover));
  }
  final cropped = image.x != null || image.y != null;
  return DarkWidget(
    child: ExtendedImage(
      image: MemoryImage(bytes),
      fit: BoxFit.cover,
      loadStateChanged: (state) {
        if (state.extendedImageLoadState != LoadState.completed) return null;
        return FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: ExtendedRawImage(
            image: state.extendedImageInfo?.image,
            width: width,
            height: height,
            fit: BoxFit.fill,
            sourceRect: cropped
                ? Rect.fromLTWH(image.x ?? 0, image.y ?? 0, width, height)
                : null,
            scale: cropped ? 0.2 : 1,
          ),
        );
      },
    ),
  );
}
