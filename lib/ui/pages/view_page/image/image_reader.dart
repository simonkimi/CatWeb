import 'dart:async';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/reader/reader_session.dart';
import 'package:catweb/ui/theme/colors.dart';
import 'package:catweb/ui/widgets/cupertino_app_bar.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:provider/provider.dart';

import '../page_actions.dart';
import 'controller/image_read_notifier.dart';
import 'controller/reader_load_notifier.dart';
import 'layout/reader_layout_view.dart';
import 'preview/image_preview_grid.dart';
import 'toolbar/reader_bottom_bar.dart';
import 'toolbar/reader_top_bar.dart';

enum ReaderMode { preview, view }

class ImageReader extends HookWidget {
  const ImageReader({
    super.key,
    required this.session,
    this.bookTitle,
    this.onProgress,
    this.previewOnly = false,
    this.initialMode = ReaderMode.view,
  });
  final void Function(int, int?, int?, String?, String?)? onProgress;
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
      builder: (context, _) => HookBuilder(
        builder: (context) {
          final reader = context.read<ReaderNotifier>();
          useEffect(() {
            final save = onProgress;
            if (save == null) return null;
            final chapters = session.chapters;
            final chapter = chapters?.currentChapterIndex;
            final id = chapter == null
                ? null
                : chapters!.outline.state.itemAt(chapter)?.idCode;
            final name = chapters?.currentTitle;
            Timer? timer;
            int? page, total;
            void flush() {
              timer?.cancel();
              if (timer != null && page != null) {
                save(page!, total, chapter, id, name);
              }
              timer = null;
            }

            void changed() {
              if (reader.previewing ||
                  reader.count == 0 ||
                  reader.imageLoadNotifier.source.itemAt(reader.currentPage) ==
                      null) {
                return;
              }
              if (page == reader.currentPage &&
                  total == reader.snapshot.totalCount) {
                return;
              }
              page = reader.currentPage;
              total = reader.snapshot.totalCount;
              timer?.cancel();
              timer = Timer(const Duration(milliseconds: 300), flush);
            }

            reader.addListener(changed);
            changed();
            final lifecycle = AppLifecycleListener(
              onInactive: flush,
              onPause: flush,
            );
            return () {
              reader.removeListener(changed);
              lifecycle.dispose();
              flush();
            };
          }, [reader]);
          return _buildScaffold(
            context,
            mode,
            hideToolbarAni,
            hideTabBarAni,
            onHideToolbar,
          );
        },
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
          middle: const ReaderChapterTitle(),
          trailing: previewOnly
              ? null
              : ReaderTopBarActions(
                  preview: preview,
                  offline: session.offline,
                  bookTitle: bookTitle,
                  onToggle: () {
                    if (preview) {
                      view(reader.currentPage);
                    } else {
                      reader.previewing = true;
                      mode.value = ReaderMode.preview;
                    }
                  },
                ),
        ),
      ),
      backgroundColor: CupertinoColors.darkBackgroundGray,
      child: preview
          ? SafeArea(child: ImagePreviewGrid(onSelect: view))
          : Stack(
              children: [
                ReaderLayoutView(onImageCenterTap: onHideToolbar),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SlideTransition(
                    position: hideTabBarAni,
                    child: ReaderBottomBar(offset: hideTabBarAni),
                  ),
                ),
              ],
            ),
    );
  }
}
