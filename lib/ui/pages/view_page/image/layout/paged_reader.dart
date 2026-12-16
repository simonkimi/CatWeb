import 'package:catweb/data/controller/settings.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:provider/provider.dart';

import '../image_viewer.dart';
import '../controller/image_read_notifier.dart';
import 'image_zoom.dart';

class PagedReader extends StatelessWidget {
  const PagedReader({super.key, required this.onTapUp});
  final GestureTapUpCallback onTapUp;
  @override
  Widget build(BuildContext context) {
    final readController = context.watch<ReaderNotifier>();
    final readerDirectory = readController.readerDirectory;

    return switch (readerDirectory) {
      ReaderDirection.ttb => throw StateError(
        'Continuous mode requires StripReader',
      ),
      ReaderDirection.ttbPaged => PhotoViewGestureDetectorScope(
        axis: Axis.vertical,
        child: PageView.builder(
          key: ObjectKey(readController.pageController),
          scrollDirection: Axis.vertical,
          controller: readController.pageController,
          onPageChanged: readController.onPageIndexChanged,
          itemCount: readController.count,
          itemBuilder: (context, index) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: onTapUp,
            child: ImageViewer(index: index, pagedVertical: true),
          ),
        ),
      ),
      ReaderDirection.ltr || ReaderDirection.rtl => PhotoViewGallery.builder(
        key: ObjectKey(readController.pageController),
        reverse: readerDirectory == ReaderDirection.rtl,
        pageController: readController.pageController,
        onPageChanged: readController.onPageIndexChanged,
        itemCount: readController.displayPageCount,
        builder: (context, index) {
          final images = readController.layout.imageIndicesOf(
            index,
            readController.count,
          );
          return images.length == 1
              ? _buildSinglePageImage(context, images.first)
              : _buildDoublePageImage(context, images);
        },
      ),
    };
  }

  PhotoViewGalleryPageOptions _buildSinglePageImage(
    BuildContext context,
    int readIndex,
  ) {
    final controller = context.read<ReaderNotifier>();
    return PhotoViewGalleryPageOptions.customChild(
      minScale: 1.0,
      maxScale: 5.0,
      controller: controller.photoViewController,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        onTapUp: onTapUp,
        child: ImageViewer(
          index: readIndex,
          imageWrapBuilder: (context, child) {
            return ZoomWidget(
              controller: controller.photoViewController,
              canZoom: true,
              child: child,
            );
          },
        ),
      ),
    );
  }

  PhotoViewGalleryPageOptions _buildDoublePageImage(
    BuildContext context,
    List<int> images,
  ) {
    final notifier = context.read<ReaderNotifier>();

    return PhotoViewGalleryPageOptions.customChild(
      minScale: 1.0,
      maxScale: 5.0,
      controller: notifier.photoViewController,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        onTapUp: onTapUp,
        child: ZoomWidget(
          controller: notifier.photoViewController,
          canZoom: true,
          child: Row(
            children: [
              for (final index in images)
                Expanded(child: ImageViewer(index: index)),
            ],
          ),
        ),
      ),
    );
  }
}
