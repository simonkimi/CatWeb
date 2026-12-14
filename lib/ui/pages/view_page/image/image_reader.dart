import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/app.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/reader/chapter_controller.dart';
import 'package:catweb/data/reader/reader_session.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/ui/pages/setting_page/setting_subpage/display_setting.dart';
import 'package:catweb/ui/theme/colors.dart';
import 'package:catweb/ui/widgets/cupertino_app_bar.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'controller/image_read_notifier.dart';
import 'controller/reader_load_notifier.dart';
import 'image_preview_slider.dart';
import 'image_slider.dart';
import 'image_viewer.dart';
import 'image_zoom.dart';

class ImageReader extends HookWidget {
  const ImageReader({super.key, required this.session});
  final ReaderSession session;

  @override
  Widget build(BuildContext context) {
    useEffect(
      () =>
          () => unawaited(session.dispose()),
      [session],
    );
    useStream(session.chapters?.changes);
    final settingService = context.read<SettingService>();
    final siteSettings = context.read<SiteService>().siteSettings;
    final hideToolbarAniController = useAnimationController(
      duration: const Duration(milliseconds: 200),
      initialValue: 1,
    );

    final hideToolbarAni = useMemoized(
      () => Tween(
        begin: const Offset(0, 0),
        end: const Offset(0, -1),
      ).animate(hideToolbarAniController),
    );

    final hideTabBarAni = useMemoized(
      () => Tween(
        begin: const Offset(0, 0),
        end: const Offset(0, 1),
      ).animate(hideToolbarAniController),
    );

    void onHideToolbar() {
      if (hideToolbarAniController.isAnimating) return;
      if (hideToolbarAniController.status == AnimationStatus.completed) {
        hideToolbarAniController.reverse();
      } else {
        hideToolbarAniController.forward();
      }
    }

    return MultiProvider(
      key: ObjectKey(session.source),
      providers: [
        ChangeNotifierProvider(
          create: (_) => ReaderLoaderNotifier(
            session: session,
            settingService: settingService,
            siteSettings: siteSettings,
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => ReaderNotifier(
            imageLoadNotifier: context.read<ReaderLoaderNotifier>(),
            settingService: settingService,
            siteSettings: siteSettings,
          ),
        ),
      ],
      builder: (context, _) =>
          _buildScaffold(context, hideToolbarAni, hideTabBarAni, onHideToolbar),
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    Animation<Offset> hideToolbarAni,
    Animation<Offset> hideTabBarAni,
    VoidCallback onHideToolbar,
  ) {
    return CupertinoPageScaffold(
      navigationBar: OffsetCupertinoAppBar(
        offset: hideToolbarAni,
        child: CupertinoNavigationBar(
          backgroundColor: FixColor.navigationBarBackground.darkColor,
          leading: const CupertinoBackLeading(color: CupertinoColors.white),
          middle: const _ReaderChapterTitle(),
          trailing: _ImageReaderTrailing(),
        ),
      ),
      backgroundColor: CupertinoColors.darkBackgroundGray,
      child: Stack(
        children: [
          _ImageReaderImage(onImageCenterTap: onHideToolbar),
          Align(
            alignment: Alignment.bottomCenter,
            child: SlideTransition(
              position: hideTabBarAni,
              child: _ImageReaderSlider(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderChapterTitle extends StatelessWidget {
  const _ReaderChapterTitle();

  @override
  Widget build(BuildContext context) {
    final reader = context.watch<ReaderNotifier>();
    final controller = reader.chapters;
    if (controller == null) return const SizedBox.shrink();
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
    await _switchChapter(() => controller.openChapter(selected));
  }
}

Future<void> _switchChapter(Future<void> Function() action) async {
  try {
    await action();
  } on SiteRuntimeException catch (error) {
    BotToast.showText(text: error.message);
  }
}

class _ChapterNavigation extends HookWidget {
  const _ChapterNavigation();

  @override
  Widget build(BuildContext context) {
    final reader = context.watch<ReaderNotifier>();
    final chapters = reader.chapters;
    useStream(chapters?.changes);
    if (chapters == null) return const SizedBox.shrink();
    final previous = reader.atStart && chapters.hasPrevious;
    final next = reader.atEnd && chapters.hasNext;
    return Row(
      children: [
        if (previous)
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            onPressed: chapters.busy
                ? null
                : () => _switchChapter(chapters.previousChapter),
            child: const Text('上一章'),
          ),
        const Spacer(),
        if (chapters.busy)
          const CupertinoActivityIndicator(color: CupertinoColors.white),
        const Spacer(),
        if (next)
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            onPressed: chapters.busy
                ? null
                : () => _switchChapter(chapters.nextChapter),
            child: const Text('下一章'),
          ),
      ],
    );
  }
}

class _ImageReaderTrailing extends HookWidget {
  const _ImageReaderTrailing();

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
        switch (readerDirectory) {
          ReaderDirection.ttb => const SizedBox(),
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

class _ImageReaderImage extends HookWidget {
  const _ImageReaderImage({required this.onImageCenterTap});

  final VoidCallback onImageCenterTap;

  @override
  Widget build(BuildContext context) {
    final readController = context.watch<ReaderNotifier>();
    final settingService = context.read<SettingService>();
    final overrides = useValueListenable(
      context.read<SiteService>().siteSettings,
    );
    final globalDirection = useValueListenable(settingService.readerDirectory);
    final readerDirectory = overrides.readerDirection ?? globalDirection;

    return switch (readerDirectory) {
      ReaderDirection.ttb => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        onTapUp: (detail) => _onImageTap(context, detail),
        child: ScrollablePositionedList.builder(
          itemScrollController: readController.listController,
          itemCount: readController.displayPageCount,
          itemPositionsListener: readController.listPositionsListener,
          initialScrollIndex: readController.currentPage,
          itemBuilder: (context, index) {
            return ImageViewer(index: index);
          },
        ),
      ),
      ReaderDirection.ltr || ReaderDirection.rtl => PhotoViewGallery.builder(
        reverse: readerDirectory == ReaderDirection.rtl,
        pageController: readController.pageController,
        onPageChanged: readController.onPageIndexChanged,
        itemCount: readController.displayPageCount,
        builder: (context, index) {
          return readController.isSingleWidget(index)
              ? _buildSinglePageImage(context, index)
              : _buildDoublePageImage(context, index);
        },
      ),
    };
  }

  PhotoViewGalleryPageOptions _buildSinglePageImage(
    BuildContext context,
    int index,
  ) {
    final controller = context.read<ReaderNotifier>();
    final settingService = context.read<SettingService>();

    final int readIndex = switch (settingService.displayType.value) {
      ReaderDisplayType.double => index * 2,
      ReaderDisplayType.doubleCover => max((index - 1) * 2 + 1, 0),
      ReaderDisplayType.single => index,
    };
    return PhotoViewGalleryPageOptions.customChild(
      minScale: 1.0,
      maxScale: 5.0,
      controller: controller.photoViewController,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        onTapUp: (detail) => _onImageTap(context, detail),
        child: ImageViewer(
          index: readIndex,
          imageWrapBuilder: (context, child) {
            return ZoomWidget(
              controller: controller.photoViewController,
              canZoom: true,
              child: child,
            );
          },
        ),
      ),
    );
  }

  PhotoViewGalleryPageOptions _buildDoublePageImage(
    BuildContext context,
    int index,
  ) {
    final settingService = context.read<SettingService>();
    final realIndex = switch (settingService.displayType.value) {
      ReaderDisplayType.double => index * 2,
      ReaderDisplayType.doubleCover => max((index - 1) * 2 + 1, 0),
      ReaderDisplayType.single => throw ArgumentError('displayType is single'),
    };

    final notifier = context.read<ReaderNotifier>();

    return PhotoViewGalleryPageOptions.customChild(
      minScale: 1.0,
      maxScale: 5.0,
      controller: notifier.photoViewController,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        onTapUp: (detail) => _onImageTap(context, detail),
        child: ZoomWidget(
          controller: notifier.photoViewController,
          canZoom: true,
          child: Row(
            children: [
              // TODO 空检查
              Expanded(child: ImageViewer(index: realIndex)),
              Expanded(child: ImageViewer(index: realIndex + 1)),
            ],
          ),
        ),
      ),
    );
  }

  void _onImageTap(BuildContext context, TapUpDetails details) {
    final controller = context.read<ReaderNotifier>();
    final screenSize = MediaQuery.of(context).size;

    final left = screenSize.width / 3;
    final right = left * 2;
    final tap = details.globalPosition.dx;

    if (left < tap && tap < right) {
      onImageCenterTap();
      return;
    }

    final onLeadingSide = tap < left;
    final toNext = switch (controller.readerDirectory) {
      ReaderDirection.rtl => onLeadingSide,
      ReaderDirection.ltr || ReaderDirection.ttb => !onLeadingSide,
    };
    if (toNext) {
      controller.toNextPage();
    } else {
      controller.toPreviousPage();
    }
  }
}

class _ImageReaderSlider extends StatelessWidget {
  const _ImageReaderSlider();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          color: FixColor.navigationBarBackground.darkColor,
          child: const Padding(
            padding: EdgeInsets.fromLTRB(5, 8, 5, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ChapterNavigation(),
                ImagePreviewSlider(),
                CupertinoImageSlider(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
