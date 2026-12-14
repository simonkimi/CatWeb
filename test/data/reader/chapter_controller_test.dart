import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/gallery_models.dart';
import 'package:catweb/data/reader/chapter_controller.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:flutter_test/flutter_test.dart';

import 'static_source.dart';

const endpoint = EndpointRule(
  id: 'test',
  name: 'reader',
  source: EndpointSource.script(source: 'return {};'),
  config: EndpointConfig.reader(),
);

GalleryGroupModel group(String title) => GalleryGroupModel(
  DetailGroupItem(
    target: title,
    title: StringResult(rawValue: title),
  ),
);

class _Outline extends StaticSource<GalleryEntry> {
  _Outline() : super([group('a'), group('b')]);
  @override
  Future<PageChunk<GalleryEntry>> load(
    PageRequest request,
    CancellationScope cancellation,
  ) async {
    if (request is InitialPageRequest) {
      return PageChunk(
        startIndex: 0,
        items: items,
        isLast: false,
        nextCursor: const PageCursor.number(1),
      );
    }
    return PageChunk(startIndex: 2, items: [group('c')], isLast: true);
  }
}

void main() {
  test('仅加载当前章，翻页不跨章；切章按需加载目录，失败保留旧章，重复点击只执行一次', () async {
    final outline = PagedLoader(source: _Outline());
    await outline.loadInitial();
    final loaded = <String>[];
    var empty = true;
    final controller = ChapterController(outline, (group) {
      final id = group.idCode!;
      loaded.add(id);
      final items = <GalleryItemModel>[
        if (id != 'c' || !empty)
          GalleryItemModel(DetailPreviewItem(target: '${id}1')),
        if (id == 'a') GalleryItemModel(const DetailPreviewItem(target: 'a2')),
      ];
      return PagedReaderSource(
        PagedLoader(source: StaticSource(items)),
        endpoint,
        RequestContext(),
      );
    });
    addTearDown(controller.dispose);
    await controller.openChapter(1);
    final old = controller.source;
    expect(controller.currentTitle, 'b');
    expect(old.snapshot.length, 1);
    await old.ensureIndex(1);
    expect(loaded, ['b']);
    expect(controller.hasNext, isTrue);
    await expectLater(
      controller.nextChapter(),
      throwsA(isA<SiteRuntimeException>()),
    );
    expect(controller.source, same(old));
    expect(controller.currentTitle, 'b');
    expect(controller.chapters.map((e) => e.title), ['a', 'b', 'c']);
    empty = false;
    await Future.wait([controller.nextChapter(), controller.nextChapter()]);
    expect(loaded, ['b', 'c', 'c']);
    expect(controller.hasNext, isFalse);
    expect(controller.source.itemAt(0)!.key, isNot(old.itemAt(0)!.key));
    await controller.previousChapter();
    expect(controller.currentChapterIndex, 1);
    await controller.openChapter(0);
    expect(controller.hasPrevious, isFalse);
    expect(controller.source.snapshot.length, 2);
  });
}
