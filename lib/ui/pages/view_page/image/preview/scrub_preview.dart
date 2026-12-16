import 'dart:async';

import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/ui/widgets/preview_image.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:provider/provider.dart';

import '../controller/image_read_notifier.dart';

class ScrubPreview extends HookWidget {
  const ScrubPreview({super.key, required this.index, required this.caption});
  final int index;
  final String caption;
  @override
  Widget build(BuildContext context) {
    final loader = context.watch<ReaderNotifier>().imageLoadNotifier;
    final source = loader.source;
    final repository = loader.session.repository;
    final ready = useState(false);
    useEffect(() {
      final timer = Timer(const Duration(milliseconds: 120), () {
        ready.value = true;
        if (source.snapshot.indexed &&
            source.snapshot.failure == null &&
            source.itemAt(index) == null) {
          unawaited(source.ensureIndex(index));
        }
      });
      return timer.cancel;
    }, [source, index]);
    final item = source.itemAt(index);
    final image = item?.preview;
    final direct = item?.target is DirectImageTarget;
    final variant = direct
        ? ImageResourceVariant.reader
        : ImageResourceVariant.preview;
    final show =
        image != null &&
        image.url?.trim().isNotEmpty == true &&
        (repository.isLoaded(
              ImageResourceDescriptor.fromImage(image, variant),
              variant,
            ) ||
            (ready.value && (!direct || loader.session.offline)));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xE6232326),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x44FFFFFF)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            Expanded(
              child: show
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: PreviewImage(
                        repository: repository,
                        model: image,
                        variant: variant,
                        enableHero: false,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    )
                  : const Center(
                      child: Icon(
                        CupertinoIcons.photo,
                        color: CupertinoColors.systemGrey,
                        size: 22,
                      ),
                    ),
            ),
            SizedBox(
              height: 24,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  caption,
                  style: const TextStyle(
                    fontSize: 12,
                    color: CupertinoColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
