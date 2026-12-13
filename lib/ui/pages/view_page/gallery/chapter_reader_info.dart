import 'dart:async';

import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/gallery_models.dart';
import 'package:catweb/ui/pages/view_page/image/controller/reader_load_notifier.dart';
import 'package:flutter/foundation.dart';

/// 只阅读打开的那一章。本章内部仍按页加载，不会自动接上相邻章节。
final class ChapterReaderInfo extends ChangeNotifier
    implements ReaderInfo<GalleryItemModel> {
  ChapterReaderInfo({
    required this.outline,
    required this.initialGroupIndex,
    required this.loaderFor,
  });

  final ReaderInfo<GalleryItemModel> outline;
  final int initialGroupIndex;
  final PagedLoader<GalleryItemModel> Function(GalleryItemModel group)
  loaderFor;

  final List<_ChapterWindow> _windows = [];
  List<GalleryItemModel> _items = const [];
  Future<void> _tail = Future<void>.value();
  bool _failed = false;
  bool _disposed = false;

  Future<void> ensureInitial() {
    return _run(() async {
      if (_windows.isNotEmpty) return;
      await _appendGroup(initialGroupIndex);
    });
  }

  @override
  GalleryItemModel? itemAt(int index) =>
      index >= 0 && index < _items.length ? _items[index] : null;

  @override
  int get itemCount => _items.length;

  @override
  int get loadedCount => _items.length;

  @override
  bool get hasNext {
    if (_failed) return false;
    if (_windows.isEmpty) {
      return outline.itemAt(initialGroupIndex) != null || outline.hasNext;
    }
    final last = _windows.last;
    return last.loader.state.hasNext && last.loader.state.failure == null;
  }

  @override
  bool get hasFailure => _failed;

  @override
  Future<void> loadIndexModel(int index) {
    return _run(() async {
      if (index < _items.length) return;
      var guard = 0;
      while (_items.length <= index && !_failed && guard < 8) {
        guard++;
        final beforeItems = _items.length;
        final beforeChapters = _windows.length;
        final loaded = await _loadForward();
        if (!loaded) break;
        if (_items.length == beforeItems && _windows.length == beforeChapters) {
          break;
        }
      }
    });
  }

  @override
  Future<int> loadBeforeStart() async => 0;

  @override
  String? chapterTitleAt(int index) {
    var cursor = 0;
    for (final window in _windows) {
      final count = window.loader.state.loadedCount;
      if (index < cursor + count) {
        return _label(outline.itemAt(window.groupIndex), window.groupIndex);
      }
      cursor += count;
    }
    return null;
  }

  @override
  List<ReaderChapter> get chapters => [
    for (var index = 0; index < outline.loadedCount; index++)
      ReaderChapter(
        index: index,
        title: _label(outline.itemAt(index), index),
      ),
  ];

  @override
  Future<int> openChapter(int index) {
    return _run(() async {
      if (outline.itemAt(index) == null && outline.hasNext) {
        await outline.loadIndexModel(index);
      }
      if (outline.itemAt(index) == null) return 0;
      for (final window in _windows) {
        await window.loader.dispose();
      }
      _windows.clear();
      _items = const [];
      _failed = false;
      await _appendGroup(index);
      return 0;
    });
  }

  @override
  int? get startReadIndex => 0;

  @override
  ImageRepository get previewRepository => outline.previewRepository;

  Future<bool> _loadForward() async {
    if (_windows.isEmpty) return _appendGroup(initialGroupIndex);
    final last = _windows.last;
    if (last.loader.state.failure != null) {
      _failed = true;
      return false;
    }
    if (!last.loader.state.hasNext) return false;
    final before = last.loader.state.loadedCount;
    await last.loader.loadNext();
    if (last.loader.state.failure != null) _failed = true;
    _rebuild();
    return last.loader.state.loadedCount > before;
  }

  Future<bool> _appendGroup(int groupIndex) async {
    if (outline.itemAt(groupIndex) == null && outline.hasNext) {
      await outline.loadIndexModel(groupIndex);
    }
    final group = outline.itemAt(groupIndex);
    if (group == null) return false;
    if (_windows.any((window) => window.groupIndex == groupIndex)) {
      return false;
    }
    final loader = loaderFor(group);
    await loader.loadInitial();
    if (loader.state.failure != null) _failed = true;
    _windows.add(_ChapterWindow(groupIndex, loader));
    _rebuild();
    return true;
  }

  void _rebuild() {
    _items = [
      for (final window in _windows)
        for (final index in (window.loader.state.items.keys.toList()..sort()))
          window.loader.state.items[index]!,
    ];
  }

  String _label(GalleryItemModel? group, int index) {
    final title = group?.title?.trim();
    if (title != null && title.isNotEmpty) return title;
    return '第${index + 1}章';
  }

  Future<T> _run<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then((_) {}, onError: (_, _) {});
    return result.whenComplete(() {
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    for (final window in _windows) {
      unawaited(window.loader.dispose());
    }
    super.dispose();
  }
}

final class _ChapterWindow {
  _ChapterWindow(this.groupIndex, this.loader);

  final int groupIndex;
  final PagedLoader<GalleryItemModel> loader;
}
