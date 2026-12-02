import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:catweb/data/constant.dart';

class LoadMoreFooter extends StatelessWidget {
  const LoadMoreFooter({
    super.key,
    this.hasToolBar = false,
    this.errorMessage,
    this.onRetry,
    this.showStatus = true,
  });

  static const bodyHeight = 96.0;

  static double extent({required bool hasToolBar}) =>
      bodyHeight + (hasToolBar ? kBottomBarHeight : 0);

  final bool hasToolBar;
  final String? errorMessage;
  final VoidCallback? onRetry;

  /// 列表末尾已经画出加载和失败时，页脚不再重复显示。
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    return CustomFooter(
      height: extent(hasToolBar: hasToolBar),
      builder: (BuildContext context, LoadStatus? state) {
        switch (state) {
          case null:
          case LoadStatus.canLoading:
          case LoadStatus.idle:
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.arrow_down,
                  size: 18,
                  color: CupertinoColors.label.resolveFrom(context),
                ),
                const SizedBox(width: 10),
                Text(
                  '不要停下来啊!',
                  style: TextStyle(
                    fontSize: 15,
                    color: CupertinoColors.label.resolveFrom(context),
                  ),
                ),
              ],
            );
          case LoadStatus.loading:
            return showStatus
                ? const LoadMoreProgress()
                : const SizedBox.shrink();
          case LoadStatus.noMore:
            return SizedBox(
              height: kBottomBarHeight,
              child: Center(
                child: Text(
                  '真的一点也没有了...',
                  style: TextStyle(
                    fontSize: 15,
                    color: CupertinoColors.label.resolveFrom(context),
                  ),
                ),
              ),
            );
          case LoadStatus.failed:
            return showStatus
                ? LoadMoreFailure(message: errorMessage, onRetry: onRetry)
                : const SizedBox.shrink();
        }
      },
    );
  }
}

class LoadMoreFailure extends StatelessWidget {
  const LoadMoreFailure({super.key, this.message, this.onRetry});

  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final text = message?.trim();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            (text == null || text.isEmpty) ? '加载失败' : text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            minimumSize: Size.zero,
            onPressed: onRetry,
            child: const Text('重试', style: TextStyle(fontSize: 15)),
          ),
        ],
      ),
    );
  }
}

class LoadMoreProgress extends StatelessWidget {
  const LoadMoreProgress({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CupertinoActivityIndicator(),
          const SizedBox(width: 10),
          Text(
            '努力加载中...',
            style: TextStyle(
              fontSize: 15,
              color: CupertinoColors.label.resolveFrom(context),
            ),
          ),
        ],
      ),
    );
  }
}
