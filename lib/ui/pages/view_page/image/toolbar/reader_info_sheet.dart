import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/ui/theme/colors.dart';
import 'package:catweb/ui/theme/themes.dart';
import 'package:catweb/ui/widgets/badge.dart';
import 'package:catweb/ui/widgets/comment_item.dart';
import 'package:catweb/ui/widgets/modal_sheet.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import '../controller/image_read_notifier.dart';
import '../controller/reader_load_notifier.dart';

bool _hasText(StringResult? field) =>
    field?.display().trim().isNotEmpty == true;

class ReaderInfoButton extends StatelessWidget {
  const ReaderInfoButton({super.key});

  @override
  Widget build(BuildContext context) {
    final index = context.select((ReaderNotifier n) => n.currentPage);
    final result = context.select(
      (ReaderLoaderNotifier n) => n.qualityAt(index)?.result,
    );
    if (result == null) return const SizedBox.shrink();
    final info = _Info(result);
    if (info.isEmpty) return const SizedBox.shrink();
    final repository = context.read<ReaderLoaderNotifier>().session.repository;
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(38, 38),
      onPressed: () => showCupertinoModalSheet<void>(
        context: context,
        builder: (_) => _ReaderInfoSheet(info, repository),
      ),
      child: const Icon(
        CupertinoIcons.info_circle,
        semanticLabel: '图片信息',
        color: CupertinoColors.white,
      ),
    );
  }
}

class _Info {
  _Info(ImageReaderResult result) {
    final score = result.score;
    fields = {
      if (_hasText(result.rating)) '级别': result.rating!.display(),
      if (score != null)
        '评分': score.toString().replaceFirst(RegExp(r'\.0$'), ''),
      if (_hasText(result.source)) '来源': result.source!.display(),
      if (_hasText(result.uploadTime)) '上传时间': result.uploadTime!.display(),
    };
    badges = [
      for (final item in result.badges ?? const <TagResult>[])
        if (_hasText(item.text)) item,
    ];
    for (final tag in result.tags ?? const <TagResult>[]) {
      if (!_hasText(tag.text)) continue;
      final key = tag.category?.raw() ?? '';
      (groups[key.trim().isEmpty ? '' : key] ??= []).add(tag);
    }
    comments = [
      for (final c in result.comments ?? const <CommentResult>[])
        if ([c.username, c.score, c.content, c.time].any(_hasText) ||
            c.avatar?.url?.trim().isNotEmpty == true)
          c,
    ];
  }

  late final Map<String, String> fields;
  late final List<TagResult> badges;
  final groups = <String, List<TagResult>>{};
  late final List<CommentResult> comments;

  bool get isEmpty =>
      fields.isEmpty && badges.isEmpty && groups.isEmpty && comments.isEmpty;
}

class _ReaderInfoSheet extends StatelessWidget {
  const _ReaderInfoSheet(this.info, this.repository);

  final _Info info;
  final ImageRepository repository;

  Widget _heading(String title) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(
      title,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
    ),
  );

  Widget _chips(List<TagResult> items) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final item in items)
        SlimBadge(
          text: item.text!.display(),
          color: parseColorString(item.color),
          contentScale: null,
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final comments = info.comments;
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('图片信息'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('完成'),
        ),
      ),
      child: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          itemCount: comments.length + 1,
          itemBuilder: (context, index) {
            if (index > 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CommentItem(
                  model: comments[index - 1],
                  repository: repository,
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final field in info.fields.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          field.key,
                          style: const TextStyle(
                            color: CupertinoColors.secondaryLabel,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(field.value, textAlign: TextAlign.end),
                        ),
                      ],
                    ),
                  ),
                if (info.badges.isNotEmpty) ...[
                  _heading('徽章'),
                  _chips(info.badges),
                ],
                if (info.groups.isNotEmpty) ...[
                  _heading('标签'),
                  for (final (i, group) in info.groups.entries.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (group.key.isNotEmpty) ...[
                            Flexible(
                              fit: FlexFit.loose,
                              child: SlimBadge(
                                text: group.value.first.category!.display(),
                                color: cupertinoLightColors(
                                  context,
                                  i,
                                ).withValues(alpha: 0.5),
                                contentScale: null,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Expanded(flex: 2, child: _chips(group.value)),
                        ],
                      ),
                    ),
                ],
                if (comments.isNotEmpty) _heading('评论（${comments.length}）'),
              ],
            );
          },
        ),
      ),
    );
  }
}
