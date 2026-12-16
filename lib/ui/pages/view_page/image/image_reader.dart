import 'dart:async';
import 'dart:ui';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/app.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/reader/chapter_controller.dart';
import 'package:catweb/data/reader/reader_session.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/ui/pages/setting_page/setting_subpage/display_setting.dart';
import 'package:catweb/ui/theme/colors.dart';
import 'package:catweb/ui/widgets/cupertino_app_bar.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:provider/provider.dart';

import '../../offline/cache_button.dart';
import '../page_actions.dart';
import 'controller/image_read_notifier.dart';
import 'controller/reader_load_notifier.dart';
import 'image_preview_slider.dart';
import 'image_preview_grid.dart';
import 'image_slider.dart';
import 'image_viewer.dart';
import 'image_zoom.dart';
import 'strip_reader.dart';

enum ReaderMode { preview, view }

class ImageReader extends HookWidget {
  const ImageReader({
    super.key,
    required this.session,
    this.bookTitle,
    this.previewOnly = false,
    this.initialMode = ReaderMode.view,
  });
  final bool previewOnly;
  final ReaderMode initialMode;
  final String? bookTitle;
  final ReaderSession session;

  @override
  Widget build(BuildContext context) {
    useEffect(
      () =>
          () => unawaited(session.dispose()),
      [session],
    );
    final mode = useState(initialMode);
    useStream(session.chapters?.changes);
    final settingService = context.read<SettingService>();
    final offlineSettings = useValueNotifier(SiteSettings.empty);
    final siteSettings = session.offline
        ? offlineSettings
        : context.read<SiteService>().siteSettings;
    final hideToolbarAniController = useAnimationController(
      duration: const Duration(milliseconds: 200),
      initialValue: initialMode == ReaderMode.preview ? 0 : 1,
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
        Provider(create: (_) => ActionMemory()),
        ListenableProvider<ValueNotifier<SiteSettings>>.value(
          value: siteSettings,
        ),
        ChangeNotifierProvider(
          create: (_) => ReaderLoaderNotifier(
            session: session,
            settingService: settingService,
            siteSettings: siteSettings,
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => ReaderNotifier(
            previewing: mode.value == ReaderMode.preview,
            imageLoadNotifier: context.read<ReaderLoaderNotifier>(),
            settingService: settingService,
            siteSettings: siteSettings,
          ),
        ),
      ],
      builder: (context, _) => _buildScaffold(
        context,
        mode,
        hideToolbarAni,
        hideTabBarAni,
        onHideToolbar,
      ),
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    ValueNotifier<ReaderMode> mode,
    Animation<Offset> hideToolbarAni,
    Animation<Offset> hideTabBarAni,
    VoidCallback onHideToolbar,
  ) {
    final preview = mode.value == ReaderMode.preview;
    final reader = context.read<ReaderNotifier>();
    void view(int index) {
      if (index < 0 || index >= reader.count) return;
      final item = reader.imageLoadNotifier.source.itemAt(index);
      final error = previewOnly
          ? '详情端点未配置阅读链接'
          : item == null
          ? '该图片尚未加载'
          : item.target.error;
      if (error != null) {
        BotToast.showText(text: error);
        return;
      }
      reader.resumeReading(index);
      mode.value = ReaderMode.view;
    }

    return CupertinoPageScaffold(
      navigationBar: OffsetCupertinoAppBar(
        offset: hideToolbarAni,
        child: CupertinoNavigationBar(
          backgroundColor: FixColor.navigationBarBackground.darkColor,
          leading: const CupertinoBackLeading(color: CupertinoColors.white),
          middle: const _ReaderChapterTitle(),
          trailing: previewOnly
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(38, 38),
                      onPressed: () {
                        if (preview) {
                          view(reader.currentPage);
                        } else {
                          reader.previewing = true;
                          mode.value = ReaderMode.preview;
                        }
                      },
                      child: Icon(
                        preview
                            ? CupertinoIcons.photo
                            : CupertinoIcons.square_grid_2x2,
                        semanticLabel: preview ? '查看图片' : '预览图片',
                        color: CupertinoColors.white,
                      ),
                    ),
                    if (!preview && !session.offline)
                      _ImageReaderTrailing(bookTitle),
                  ],
                ),
        ),
      ),
      backgroundColor: CupertinoColors.darkBackgroundGray,
      child: preview
          ? SafeArea(child: ImagePreviewGrid(onSelect: view))
          : Stack(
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

class _ImageReaderImage extends StatelessWidget {
  const _ImageReaderImage({required this.onImageCenterTap});

  final VoidCallback onImageCenterTap;

  @override
  Widget build(BuildContext context) {
    final readController = context.watch<ReaderNotifier>();
    final readerDirectory = readController.readerDirectory;

    return switch (readerDirectory) {
      ReaderDirection.ttb => SizedBox.expand(
        child: StripReader(
          reader: readController,
          onTapUp: (details) => _onImageTap(context, details),
        ),
      ),
      ReaderDirection.ttbPaged => PhotoViewGestureDetectorScope(
        axis: Axis.vertical,
        child: PageView.builder(
          key: ObjectKey(readController.pageController),
          scrollDirection: Axis.vertical,
          controller: readController.pageController,
          onPageChanged: readController.onPageIndexChanged,
          itemCount: readController.count,
          itemBuilder: (context, index) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => _onImageTap(context, details),
            child: ImageViewer(index: index, pagedVertical: true),
          ),
        ),
      ),
      ReaderDirection.ltr || ReaderDirection.rtl => PhotoViewGallery.builder(
        key: ObjectKey(readController.pageController),
        reverse: readerDirectory == ReaderDirection.rtl,
        pageController: readController.pageController,
        onPageChanged: readController.onPageIndexChanged,
        itemCount: readController.displayPageCount,
        builder: (context, index) {
          final images = readController.layout.imageIndicesOf(
            index,
            readController.count,
          );
          return images.length == 1
              ? _buildSinglePageImage(context, images.first)
              : _buildDoublePageImage(context, images);
        },
      ),
    };
  }

  PhotoViewGalleryPageOptions _buildSinglePageImage(
    BuildContext context,
    int readIndex,
  ) {
    final controller = context.read<ReaderNotifier>();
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
    List<int> images,
  ) {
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
              for (final index in images)
                Expanded(child: ImageViewer(index: index)),
            ],
          ),
        ),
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
