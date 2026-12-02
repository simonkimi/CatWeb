import 'package:catweb/ui/widgets/cupertino_app_bar.dart';
import 'package:catweb/ui/widgets/preview_image.dart';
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
                SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 150,
                    childAspectRatio: 0.65,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    return GestureDetector(
                      onTap: () => onOpenPage(indices[index]),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Column(
                          children: [
                            Expanded(
                              child: PreviewImage(
                                repository: notifier.imageRepository,
                                model: successiveItems[index].previewImage,
                                imageWidgetBuilder: (context, child) {
                                  return FittedBox(
                                    fit: BoxFit.contain,
                                    child: child,
                                  );
                                },
                                innerImageBuilder: (context, child) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(5),
                                    child: child,
                                  );
                                },
                              ),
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
                  }, childCount: successiveItems.length),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
