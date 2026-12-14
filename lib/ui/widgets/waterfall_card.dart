import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/ui/theme/colors.dart';
import 'package:catweb/ui/widgets/badge.dart';
import 'package:catweb/ui/widgets/image_loader.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class WaterfallCard extends StatelessWidget {
  const WaterfallCard({
    super.key,
    this.defaultAspectRatio,
    required this.model,
    required this.repository,
    required this.onTap,
  });

  final ListParserResultItem model;
  final ImageRepository repository;
  final double? defaultAspectRatio;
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
          ImageCover(
            enableHero: false,
            model: model.previewImage,
            repository: repository,
            defaultAspectRatio: defaultAspectRatio,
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
}
