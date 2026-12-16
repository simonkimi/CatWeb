import 'dart:async';
import 'dart:math' as math;

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/reader/chapter_controller.dart';
import 'package:catweb/data/reader/reader_layout.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:photo_view/photo_view.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../layout/reader_scroll_anchor.dart';
import 'reader_load_notifier.dart';

class ReaderNotifier extends ChangeNotifier {
  ReaderNotifier({
    required this.imageLoadNotifier,
    required this.settingService,
    required this.siteSettings,
    this.previewing = false,
  }) {
    currentPage = count == 0
        ? 0
        : imageLoadNotifier.session.initialIndex.clamp(0, count - 1);
    layout = _settingsLayout();
    if (layout.continuous) scrollAnchor.pinTarget();
    pageController = _controller();
    listPositionsListener.itemPositions.addListener(_syncCurrentPageFromList);
    _settings = Listenable.merge([
      settingService.readerDirectory,
      settingService.displayType,
      settingService.preloadCount,
      siteSettings,
    ])..addListener(_updateSettings);
    _pages = imageLoadNotifier.source.states.listen((_) => notifyListeners());
    scheduleMicrotask(reloadVisible);
  }

  final ReaderLoaderNotifier imageLoadNotifier;
  final SettingService settingService;
  final ValueListenable<SiteSettings> siteSettings;
  final ItemScrollController listController = ItemScrollController();
  final ItemPositionsListener listPositionsListener =
      ItemPositionsListener.create();
  late final scrollAnchor = ReaderScrollAnchor(
    listPositionsListener,
    keepFraction: true,
    // 仅图片重排时列表不会自动更新可见范围，需重新计算预加载窗口。
    onResize: () {
      if (!_disposed && layout.continuous) {
        notifyListeners();
      }
    },
  );
  final PhotoViewController photoViewController = PhotoViewController();
  late PageController pageController;
  late final Listenable _settings;
  late final StreamSubscription<ReaderSnapshot> _pages;

  bool previewing;

  void resumeReading(int index) {
    if (index < 0 || index >= count) return;
    previewing = false;
    _firstVisible = _lastVisible = null;
    scrollAnchor.pinTarget();
    isForwardDirection = index >= currentPage;
    currentPage = index;
    // 网格打开时翻页组件已卸载，按当前单双页布局重新定位。
    final old = pageController;
    pageController = _controller();
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    reloadVisible();
    notifyListeners();
  }

  late ReaderLayout layout;
  late int currentPage;
  int? _firstVisible;
  int? _lastVisible;
  bool isForwardDirection = true;
  bool _disposed = false;

  ChapterController? get chapters => imageLoadNotifier.session.chapters;
  ReaderSnapshot get snapshot => imageLoadNotifier.source.snapshot;
  int get count => snapshot.length;
  ReaderDirection get readerDirectory => layout.direction;
  int get displayPageCount => layout.displayPageCount(count);
  int get _displayIndex => layout.displayIndexOf(currentPage);
  bool get atStart => (_firstVisible ?? _displayIndex) == 0;
  bool get atEnd =>
      (snapshot.indexed || !snapshot.hasNext) &&
      (layout.continuous
          ? (_lastVisible ?? currentPage) == count - 1
          : _displayIndex == displayPageCount - 1);

  ReaderLayout _settingsLayout() =>
      imageLoadNotifier.session.savedLayout ??
      ReaderLayout(
        siteSettings.value.direction(settingService),
        settingService.displayType.value,
      );
  PageController _controller() =>
      PageController(initialPage: _displayIndex, keepPage: false);

  void _updateSettings() {
    final next = _settingsLayout();
    if (layout.type != next.type || layout.direction != next.direction) {
      layout = next;
      scrollAnchor.pinTarget();
      _firstVisible = _lastVisible = null;
      final old = pageController;
      pageController = _controller();
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    reloadVisible();
    notifyListeners();
  }

  void reloadVisible() {
    if (!_disposed && !previewing) {
      unawaited(
        imageLoadNotifier.onIndexChanged(
          _firstVisible ?? currentPage,
          isForwardDirection,
          lastVisible: _lastVisible,
        ),
      );
    }
  }

  void jumpToPage(int index) {
    if (index < 0 || index >= count) return;
    if (pageController.hasClients) {
      final page = layout.displayIndexOf(index);
      _select(index);
      pageController.jumpToPage(page);
    } else if (listController.isAttached) {
      scrollAnchor.pinTarget();
      _firstVisible = _lastVisible = null;
      _select(index);
      listController.jumpTo(index: index);
    }
  }

  void _syncCurrentPageFromList() {
    if (previewing || !layout.continuous || !listController.isAttached) {
      return;
    }
    final visible = listPositionsListener.itemPositions.value
        .where((p) => p.itemLeadingEdge < 1 && p.itemTrailingEdge > 0)
        .map((p) => p.index);
    if (visible.isEmpty) return;
    final first = visible.reduce(math.min);
    final last = visible.reduce(math.max);
    if (first == _firstVisible && last == _lastVisible) return;
    // 纵向末尾可能同时露出前一张，布局切换和跳页要保留指定图片。
    final keepAnchor = visible.contains(currentPage);
    _firstVisible = first;
    _lastVisible = last;
    _select(keepAnchor ? currentPage : first);
  }

  void _select(int index) {
    if (index != currentPage) isForwardDirection = index > currentPage;
    currentPage = index;
    reloadVisible();
    notifyListeners();
  }

  void onPageIndexChanged(int page) {
    if (previewing) return;
    final indices = layout.imageIndicesOf(page, count);
    if (indices.isEmpty || indices.contains(currentPage)) return;
    _select(indices.first);
  }

  void _move(int delta) {
    final indices = layout.imageIndicesOf(_displayIndex + delta, count);
    if (indices.isNotEmpty) jumpToPage(indices.first);
  }

  void toNextPage() => _move(1);
  void toPreviousPage() => _move(-1);

  @override
  void dispose() {
    _disposed = true;
    _settings.removeListener(_updateSettings);
    unawaited(_pages.cancel());
    listPositionsListener.itemPositions.removeListener(
      _syncCurrentPageFromList,
    );
    pageController.dispose();
    photoViewController.dispose();
    super.dispose();
  }
}
