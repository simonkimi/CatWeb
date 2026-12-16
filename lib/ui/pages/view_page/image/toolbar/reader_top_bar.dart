import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/app.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/reader/chapter_controller.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/setting_page/setting_subpage/display_setting.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:provider/provider.dart';

import '../../../offline/cache_button.dart';
import '../../page_actions.dart';
import '../controller/image_read_notifier.dart';
import '../controller/reader_load_notifier.dart';
import 'reader_info_sheet.dart';

class ReaderChapterTitle extends StatelessWidget {
  const ReaderChapterTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final reader = context.watch<ReaderNotifier>();
    final controller = reader.chapters;
    if (controller == null) {
      return Text(
        reader.imageLoadNotifier.session.title ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: CupertinoColors.white),
      );
    }
    final title = controller.currentTitle;
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      onPressed: controller.busy
          ? null
          : () => _showChapters(context, controller),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: CupertinoColors.white, fontSize: 16),
      ),
    );
  }

  Future<void> _showChapters(
    BuildContext context,
    ChapterController controller,
  ) async {
    final selected = await showCupertinoModalPopup<int>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('章节'),
        actions: [
          for (final chapter in controller.chapters)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(context).pop(chapter.index),
              child: Text(chapter.title),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
      ),
    );
    if (selected == null) return;
    await switchReaderChapter(() => controller.openChapter(selected));
  }
}

Future<void> switchReaderChapter(Future<void> Function() action) async {
  try {
    await action();
  } on SiteRuntimeException catch (error) {
    BotToast.showText(text: error.message);
  }
}

class ReaderTopBarActions extends StatelessWidget {
  const ReaderTopBarActions({
    super.key,
    required this.preview,
    required this.offline,
    required this.bookTitle,
    required this.onToggle,
  });
  final bool preview, offline;
  final String? bookTitle;
  final VoidCallback onToggle;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: const Size(38, 38),
        onPressed: onToggle,
        child: Icon(
          preview ? CupertinoIcons.photo : CupertinoIcons.square_grid_2x2,
          semanticLabel: preview ? '查看图片' : '预览图片',
          color: CupertinoColors.white,
        ),
      ),
      if (!preview && !offline) const ReaderInfoButton(),
      if (!preview && !offline) _ImageReaderTrailing(bookTitle),
    ],
  );
}

class _ReaderActions extends StatelessWidget {
  const _ReaderActions();

  @override
  Widget build(BuildContext context) {
    final loader = context.read<ReaderLoaderNotifier>();
    final source = loader.source;
    if (source is! PagedReaderSource ||
        source.endpoint.actionBindings.isEmpty) {
      return const SizedBox.shrink();
    }
    final website = context.read<SiteService>().currentSite;
    if (website == null ||
        website.session.executor != loader.session.executor) {
      return const SizedBox.shrink();
    }
    final index = context.select((ReaderNotifier n) => n.currentPage);
    final choice = context.select(
      (ReaderLoaderNotifier n) => n.qualityAt(index),
    );
    final item = source.loader.state.itemAt(index);
    if (choice == null || item == null) return const SizedBox.shrink();
    return PageActions(
      target: choice,
      website: website,
      endpoint: source.endpoint,
      requestContext:
          choice.context ??
          (item.requestContext ?? source.context).forItem(
            item.idCode,
            item.parentData,
          ),
      trigger: ActionTrigger.readerToolbar,
      index: index,
      page: choice.result.toJson,
      image: () => choice.image.toJson(),
      refresh: () => loader.refresh(index),
    );
  }
}

class _ImageReaderTrailing extends HookWidget {
  const _ImageReaderTrailing(this.bookTitle);
  final String? bookTitle;

  @override
  Widget build(BuildContext context) {
    final settingService = context.read<SettingService>();
    final overrides = useValueListenable(
      context.read<SiteService>().siteSettings,
    );
    final globalDirection = useValueListenable(settingService.readerDirectory);
    final readerDirectory = overrides.readerDirection ?? globalDirection;
    final displayType = useValueListenable(settingService.displayType);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _ReaderActions(),
        CacheButton(bookTitle: bookTitle),
        switch (readerDirectory) {
          ReaderDirection.ttb || ReaderDirection.ttbPaged => const SizedBox(),
          ReaderDirection.ltr || ReaderDirection.rtl => CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () {
              settingService.displayType.value = switch (displayType) {
                ReaderDisplayType.single => ReaderDisplayType.double,
                ReaderDisplayType.double => ReaderDisplayType.doubleCover,
                ReaderDisplayType.doubleCover => ReaderDisplayType.single,
              };
            },
            minimumSize: Size(0, 0),
            child: Icon(switch (displayType) {
              ReaderDisplayType.single => CupertinoIcons.square,
              ReaderDisplayType.double => CupertinoIcons.square_split_2x1,
              ReaderDisplayType.doubleCover =>
                CupertinoIcons.square_split_2x1_fill,
            }),
          ),
        },
        const SizedBox(width: 5),
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            context.to(const DisplaySettingPage(fromSetting: false));
          },
          minimumSize: Size(0, 0),
          child: const Icon(
            CupertinoIcons.settings,
            color: CupertinoColors.white,
          ),
        ),
      ],
    );
  }
}
