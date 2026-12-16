import 'package:catweb/data/controller/settings.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import '../controller/image_read_notifier.dart';
import 'paged_image_cache.dart';
import 'paged_reader.dart';
import 'strip_reader.dart';

class ReaderLayoutView extends StatelessWidget {
  const ReaderLayoutView({super.key, required this.onImageCenterTap});

  final VoidCallback onImageCenterTap;

  @override
  Widget build(BuildContext context) {
    final readController = context.watch<ReaderNotifier>();
    final readerDirectory = readController.readerDirectory;

    return readerDirectory == ReaderDirection.ttb
        ? SizedBox.expand(
            child: StripReader(
              reader: readController,
              onTapUp: (details) => _onImageTap(context, details),
            ),
          )
        : PagedImageCache(
            child: PagedReader(
              onTapUp: (details) => _onImageTap(context, details),
            ),
          );
  }

  void _onImageTap(BuildContext context, TapUpDetails details) {
    final controller = context.read<ReaderNotifier>();
    final size = MediaQuery.sizeOf(context);
    final point = details.globalPosition;
    final x = point.dx / size.width;
    final y = point.dy / size.height;
    final vertical = controller.layout.vertical;
    if ((x - .5).abs() < 1 / 6 && (!vertical || (y - .5).abs() < 1 / 6)) {
      onImageCenterTap();
      return;
    }
    final toNext = vertical
        ? y >= .5
        : controller.readerDirectory == ReaderDirection.rtl
        ? x < .5
        : x >= .5;
    if (toNext) {
      controller.toNextPage();
    } else {
      controller.toPreviousPage();
    }
  }
}
