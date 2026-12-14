import 'dart:math' as math;

import 'package:catweb/ui/widgets/cupertino_app_bar.dart';
import 'package:catweb/ui/widgets/image_loader.dart';
import 'package:catweb/ui/widgets/load_more_footer.dart';
import 'package:catweb/ui/widgets/simple_sliver.dart';
import 'package:catweb/ui/theme/colors.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import 'viewer_gallery_notifier.dart';

class ViewerGalleryImages extends StatelessWidget {
  const ViewerGalleryImages({super.key, required this.onOpenPage});

  final Future<void> Function(int?) onOpenPage;

  @override
  Widget build(BuildContext context) {
    ViewerGalleryNotifier notifier = context.read();
    final failureMessage = context.select(
      (ViewerGalleryNotifier n) => n.pageSnapshot.failure?.displayMessage,
    );
    final successiveItems = context
        .select((ViewerGalleryNotifier n) => n.successiveItems)
        .toList();
    final indices = notifier.loadedPreviewIndices;

    Widget thumbnail(int index) {
      if (index >= successiveItems.length) return const SizedBox.shrink();
      return GestureDetector(
        onTap: () => onOpenPage(indices[index]),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            children: [
              ImageCover(
                repository: notifier.imageRepository,
                model: successiveItems[index].previewImage,
                defaultAspectRatio: notifier.endpoint.defaultAspectRatio,
              ),
              const SizedBox(height: 5),
              Text(
                (indices[index] + 1).toString(),
                style: TextStyle(
                  height: 1,
                  fontSize: 14,
                  color: FixColor.title.resolveFrom(context),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return CupertinoPageScaffold(
      child: CupertinoAppBar(
        leading: const CupertinoBackLeading(),
        child: CupertinoScrollbar(
          child: SmartRefresher(
            enablePullDown: false,
            enablePullUp: true,
            controller: notifier.refreshController,
            onLoading: notifier.loadNextPage,
            footer: LoadMoreFooter(
              errorMessage: failureMessage,
              onRetry: notifier.retryLoadMore,
            ),
            child: CustomScrollView(
              slivers: [
                SliverPullToRefresh(onRefresh: notifier.refresh),
                SliverLayoutBuilder(
                  builder: (context, constraints) {
                    // 同一行按最高的缩略图排版，横竖图混排时仍按页码从左到右阅读。
                    final columns = math.max(
                      1,
                      (constraints.crossAxisExtent / 150).ceil(),
                    );
                    return SliverList.builder(
                      itemCount: (successiveItems.length / columns).ceil(),
                      itemBuilder: (context, row) => Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var col = 0; col < columns; col++)
                            Expanded(child: thumbnail(row * columns + col)),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
