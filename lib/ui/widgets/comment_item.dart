import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/ui/widgets/image_loader.dart' show ImageLoader;
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/ui/theme/colors.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_linkify/flutter_linkify.dart';

class CommentItem extends StatelessWidget {
  const CommentItem({super.key, required this.model, this.repository});
  final ImageRepository? repository;

  final CommentResult model;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: FixColor.groupedColor.resolveFrom(context),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (model.username != null ||
              model.score != null ||
              (repository != null &&
                  model.avatar?.url?.trim().isNotEmpty == true)) ...[
            Row(
              children: [
                if (repository != null &&
                    model.avatar?.url?.trim().isNotEmpty == true) ...[
                  ClipOval(
                    child: SizedBox.square(
                      dimension: 32,
                      child: ImageLoader(
                        repository: repository!,
                        model: model.avatar!,
                        enableHero: false,
                        loadingBuilder: (_, _) => const SizedBox.shrink(),
                        errorBuilder: (_, _, _) =>
                            const Icon(CupertinoIcons.person_circle),
                        imageBuilder: (_, bytes) => Image.memory(
                          bytes,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(CupertinoIcons.person_circle),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      if (model.username != null)
                        Text(
                          model.username!.display(),
                          style: const TextStyle(
                            color: CupertinoColors.activeBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      if (model.score != null)
                        Text(
                          model.score!.display(),
                          style: TextStyle(
                            fontSize: 12,
                            color: CupertinoColors.secondaryLabel.resolveFrom(
                              context,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
          ],
          if (model.content != null)
            Linkify(
              text: model.content!.display(),
              options: const LinkifyOptions(looseUrl: true),
              style: TextStyle(
                fontSize: 15,
                color: FixColor.title.resolveFrom(context),
              ),
              onOpen: (value) {},
            ),
          const SizedBox(height: 5),
          if (model.time != null)
            Text(
              model.time!.display(),
              style: TextStyle(
                fontSize: 12,
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ),
            ),
        ],
      ),
    );
  }
}
