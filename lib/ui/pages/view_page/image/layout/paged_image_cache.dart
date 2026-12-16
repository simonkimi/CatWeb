import 'dart:typed_data';

import 'package:catweb/data/loading/resource_loader.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../controller/image_read_notifier.dart';
import '../controller/reader_load_notifier.dart';

/// 文件预加载之后，再提前解码相邻展示页，避免直接跳页时露出黑色背景。
class PagedImageCache extends StatelessWidget {
  const PagedImageCache({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reader = context.watch<ReaderNotifier>();
    final loader = context.watch<ReaderLoaderNotifier>();
    final page = reader.layout.displayIndexOf(reader.currentPage);
    return Stack(
      fit: StackFit.expand,
      children: [
        // Image 的活动监听会保留已解码帧，包括超过全局图片缓存大小的大图。
        // 只保留当前页和前后各一页，离开窗口后随组件一起释放。
        Offstage(
          child: SizedBox(
            width: 1,
            height: 1,
            child: Stack(
              children: [
                for (var p = page - 1; p <= page + 1; p++)
                  for (final index in reader.layout.imageIndicesOf(
                    p,
                    reader.count,
                  ))
                    if (loader.downloadAt(index) case final download?)
                      StreamBuilder<ResourceSnapshot<Uint8List>>(
                        key: ObjectKey(download),
                        stream: download.states,
                        initialData: download.state,
                        builder: (_, snapshot) => switch (snapshot.data) {
                          ResourceSuccess<Uint8List>(:final value) =>
                            Image.memory(
                              value,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                          _ => const SizedBox.shrink(),
                        },
                      ),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
