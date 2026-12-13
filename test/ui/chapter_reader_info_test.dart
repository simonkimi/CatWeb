import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/gallery_models.dart';
import 'package:catweb/ui/pages/view_page/gallery/chapter_reader_info.dart';
import 'package:catweb/ui/pages/view_page/image/controller/reader_load_notifier.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reader stays inside the opened chapter', () async {
    final chapters = {
      'a': ['a1', 'a2'],
      'b': ['b1'],
      'c': ['c1', 'c2'],
    };
    final outline = _Outline([
      _item('a', '第一话'),
      _item('b', '第二话'),
      _item('c', '第三话'),
    ]);
    final info = ChapterReaderInfo(
      outline: outline,
      initialGroupIndex: 1,
      loaderFor: (group) => PagedLoader(
        source: _StaticSource([
          for (final id in chapters[group.idCode]!) _item(id, null),
        ]),
      ),
    );
    await info.ensureInitial();
    expect(info.itemAt(0)?.idCode, 'b1');
    expect(info.itemCount, 1);
    expect(info.hasNext, isFalse);
    expect(info.chapterTitleAt(0), '第二话');

    await info.loadIndexModel(1);
    expect(info.itemCount, 1);
    expect(info.itemAt(0)?.idCode, 'b1');
    expect(await info.loadBeforeStart(), 0);
    expect(info.itemAt(0)?.idCode, 'b1');
    expect(info.chapters.map((chapter) => chapter.title), [
      '第一话',
      '第二话',
      '第三话',
    ]);

    expect(await info.openChapter(2), 0);
    expect(info.itemCount, 2);
    expect(info.itemAt(0)?.idCode, 'c1');
    expect(info.itemAt(1)?.idCode, 'c2');
    expect(info.hasNext, isFalse);
    info.dispose();
  });
}

GalleryItemModel _item(String id, String? title) =>
    GalleryItemModel(DetailPreviewItem(target: id), null, title);

final class _Outline extends ChangeNotifier
    implements ReaderInfo<GalleryItemModel> {
  _Outline(this.items);

  final List<GalleryItemModel> items;

  @override
  GalleryItemModel? itemAt(int index) =>
      index >= 0 && index < items.length ? items[index] : null;

  @override
  int get itemCount => items.length;

  @override
  int get loadedCount => items.length;

  @override
  bool get hasNext => false;

  @override
  bool get hasFailure => false;

  @override
  Future<void> loadIndexModel(int index) async {}

  @override
  Future<int> loadBeforeStart() async => 0;

  @override
  String? chapterTitleAt(int index) => null;

  @override
  List<ReaderChapter> get chapters => const [];

  @override
  Future<int> openChapter(int index) async => 0;

  @override
  int? get startReadIndex => 0;

  @override
  ImageRepository get previewRepository => throw UnimplementedError();
}

final class _StaticSource implements PageSource<GalleryItemModel> {
  _StaticSource(this.items);

  final List<GalleryItemModel> items;

  @override
  PaginationCapabilities get capabilities =>
      const PaginationCapabilities.sequential();

  @override
  int? pageForItem(int itemIndex) => null;

  @override
  bool get canResetToPage => false;

  @override
  void preparePageReset() {}

  @override
  Future<PageChunk<GalleryItemModel>> load(
    PageRequest request,
    CancellationScope cancellation,
  ) async {
    return PageChunk(startIndex: 0, items: items, isLast: true);
  }
}
