import 'dart:async';

import '../loading/paged_loader.dart';
import '../models/gallery_models.dart';
import '../site_runtime/runtime_contracts.dart';
import 'reader_source.dart';

typedef ReaderChapter = ({int index, String title});

/// 目录和当前章独立分页。候选章验证通过前始终保留旧章。
final class ChapterController {
  ChapterController(this.outline, this.createSource);

  final PagedLoader<GalleryEntry> outline;
  final PagedReaderSource Function(GalleryGroupModel) createSource;
  final _changes = StreamController<void>.broadcast();
  Stream<void> get changes => _changes.stream;
  bool _disposed = false;
  bool _busy = false;
  int _index = -1;
  ReaderSource? _active;
  ReaderSource? _pending;

  ReaderSource get source => _active!;
  int get currentChapterIndex => _index;
  bool get busy => _busy;
  bool get hasPrevious => _index > 0;
  bool get hasNext =>
      outline.state.itemAt(_index + 1) != null || outline.state.hasNext;
  int? get currentImageCount =>
      (outline.state.itemAt(_index) as GalleryGroupModel?)?.imageCount;
  String get currentTitle => _title(_index);
  String _title(int index) {
    final item = outline.state.itemAt(index) as GalleryGroupModel?;
    final value = item?.title?.trim();
    return value == null || value.isEmpty ? '第${index + 1}章' : value;
  }

  List<ReaderChapter> get chapters => [
    for (final entry in outline.state.orderedEntries)
      (index: entry.key, title: _title(entry.key)),
  ];

  Future<void> nextChapter() => openChapter(_index + 1);
  Future<void> previousChapter() => openChapter(_index - 1);

  Future<void> openChapter(int index) async {
    if (_busy || _disposed || index == _index || index < 0) return;
    _busy = true;
    _changes.add(null);
    try {
      if (outline.state.itemAt(index) == null) {
        if (outline.state.failure != null) await outline.retry();
        if (_disposed) return;
        if (outline.state.failure == null) await outline.ensureIndex(index);
      }
      if (_disposed) return;
      final group = outline.state.itemAt(index);
      if (group is! GalleryGroupModel) {
        throw SiteRuntimeException(
          outline.state.failure?.displayMessage ?? '未找到章节',
        );
      }
      final next = createSource(group);
      _pending = next;
      await next.loader.loadInitial();
      if (_disposed) return;
      final first = next.itemAt(0);
      if (next.snapshot.failure != null || first == null) {
        throw SiteRuntimeException(
          next.snapshot.failure?.displayMessage ?? '章节内没有图片',
        );
      }
      if (first.target.error case final message?) {
        throw SiteRuntimeException(message);
      }
      final previous = _active;
      _active = next;
      _index = index;
      _pending = null;
      unawaited(previous?.dispose());
    } finally {
      final unused = _pending;
      _pending = null;
      unawaited(unused?.dispose());
      _busy = false;
      if (!_disposed) _changes.add(null);
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await Future.wait([
      outline.dispose(),
      _changes.close(),
      if (_pending != null) _pending!.dispose(),
      if (_active != null) _active!.dispose(),
    ]);
  }
}
