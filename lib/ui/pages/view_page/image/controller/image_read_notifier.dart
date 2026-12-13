import 'dart:async';
import 'dart:math' as math;

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:catweb/ui/pages/view_page/image/controller/reader_load_notifier.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:photo_view/photo_view.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class ReaderNotifier extends ChangeNotifier {
  final ReaderLoaderNotifier imageLoadNotifier;

  ReaderNotifier({
    required this.imageLoadNotifier,
    required this.settingService,
    required this.siteSettings,
  }) {
    final requested = imageLoadNotifier.readerInfo.startReadIndex ?? 0;
    final count = imageLoadNotifier.readerInfo.itemCount;
    currentPage = count > 0 ? requested.clamp(0, count - 1) : 0;
    currentPage = _getRealIndex(_getDisplayIndex(currentPage));
    pageController = PageController(initialPage: _getDisplayIndex(currentPage));
    listPositionsListener.itemPositions.addListener(_syncCurrentPageFromList);
    imageLoadNotifier.readerInfo.addListener(notifyListeners);
    scheduleMicrotask(
      () => imageLoadNotifier.onIndexChanged(currentPage, true),
    );
  }

  int currentPage = 0;
  bool _disposed = false;

  final ItemScrollController listController = ItemScrollController();
  final ItemPositionsListener listPositionsListener =
      ItemPositionsListener.create();
  late final PageController pageController;
  final SettingService settingService;
  final ValueListenable<SiteSettings> siteSettings;
  final PhotoViewController photoViewController = PhotoViewController();

  int _isForwardDirection = 0;

  void jumpToPage(int index) {
    final displayIndex = _getDisplayIndex(index);
    if (pageController.hasClients) {
      pageController.jumpToPage(displayIndex);
    }
    if (listController.isAttached) {
      listController.jumpTo(index: index);
    }
  }

  void _syncCurrentPageFromList() {
    if (!listController.isAttached) return;
    final positions = listPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;
    final index = positions.first.index;
    if (index != currentPage) {
      onPageIndexChanged(index);
    }
  }

  void onPageIndexChanged(int index) {
    final realIndex = _getRealIndex(index);
    if (realIndex >= imageLoadNotifier.readerInfo.itemCount) {
      return;
    }

    if ((realIndex - currentPage).abs() == 1) {
      // 跳页不作为翻页
      if (realIndex > currentPage) {
        _isForwardDirection = math.max(2, _isForwardDirection + 1);
      } else {
        _isForwardDirection = math.min(-3, _isForwardDirection - 1);
      }
    }
    currentPage = realIndex;
    imageLoadNotifier.onIndexChanged(realIndex, isForwardDirection);
    notifyListeners();
  }

  void toNextPage() {
    final displayIndex = _getDisplayIndex(currentPage);

    if (displayIndex < displayPageCount - 1) {
      jumpToPage(_getRealIndex(displayIndex + 1));
    }
  }

  void toPreviousPage() {
    final displayIndex = _getDisplayIndex(currentPage);
    if (displayIndex - 1 >= 0) {
      jumpToPage(_getRealIndex(displayIndex - 1));
      return;
    }
    unawaited(_openPreviousChapter());
  }

  Future<void> openChapter(int index) async {
    final page = await imageLoadNotifier.readerInfo.openChapter(index);
    if (_disposed) return;
    await imageLoadNotifier.discardAll();
    if (_disposed) return;
    currentPage = page;
    notifyListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed) return;
      jumpToPage(currentPage);
      unawaited(imageLoadNotifier.onIndexChanged(currentPage, true));
    });
  }

  Future<void> _openPreviousChapter() async {
    final inserted = await imageLoadNotifier.readerInfo.loadBeforeStart();
    if (inserted <= 0 || _disposed) return;
    await imageLoadNotifier.discardAll();
    if (_disposed) return;
    currentPage = inserted - 1;
    notifyListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed) return;
      jumpToPage(currentPage);
      unawaited(imageLoadNotifier.onIndexChanged(currentPage, false));
    });
  }

  bool isSingleWidget(int index) {
    switch (displayType) {
      case ReaderDisplayType.double: // 普通双面多出一面
        return imageLoadNotifier.readerInfo.itemCount.isOdd &&
            index == displayPageCount - 1;
      case ReaderDisplayType.doubleCover: // 封面双面的封面和多出的一面
        return index == 0 ||
            (imageLoadNotifier.readerInfo.itemCount.isEven &&
                index == displayPageCount - 1);
      case ReaderDisplayType.single: // 单面
        return true;
    }
  }

  int _getRealIndex(int index) {
    if (readerDirectory == ReaderDirection.ttb) {
      return index;
    }
    if (displayType == ReaderDisplayType.single) {
      return index;
    } else if (displayType == ReaderDisplayType.double) {
      return index * 2;
    } else if (displayType == ReaderDisplayType.doubleCover) {
      return math.max((index - 1) * 2 + 1, 0);
    }
    return 0;
  }

  int _getDisplayIndex(int index) {
    if (readerDirectory == ReaderDirection.ttb) {
      return index;
    }
    switch (displayType) {
      case ReaderDisplayType.double:
        return index ~/ 2;
      case ReaderDisplayType.doubleCover:
        return (index + 1) ~/ 2;
      case ReaderDisplayType.single:
        return index;
    }
  }

  int get displayPageCount {
    if (readerDirectory == ReaderDirection.ttb) {
      return imageLoadNotifier.readerInfo.itemCount;
    }
    switch (displayType) {
      case ReaderDisplayType.double:
        return (imageLoadNotifier.readerInfo.itemCount / 2).ceil();
      case ReaderDisplayType.doubleCover:
        return 1 + (imageLoadNotifier.readerInfo.itemCount / 2).floor();
      case ReaderDisplayType.single:
        return imageLoadNotifier.readerInfo.itemCount;
    }
  }

  ReaderDirection get readerDirectory =>
      siteSettings.value.direction(settingService);

  ReaderDisplayType get displayType => settingService.displayType.value;

  bool get isForwardDirection => _isForwardDirection >= 0;

  @override
  void dispose() {
    _disposed = true;
    imageLoadNotifier.readerInfo.removeListener(notifyListeners);
    listPositionsListener.itemPositions.removeListener(
      _syncCurrentPageFromList,
    );
    super.dispose();
    pageController.dispose();
    photoViewController.dispose();
  }
}
