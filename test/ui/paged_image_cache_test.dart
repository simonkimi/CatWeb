import 'dart:typed_data';

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/resource_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/reader/reader_layout.dart';
import 'package:catweb/data/reader/reader_session.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/ui/pages/view_page/image/controller/image_read_notifier.dart';
import 'package:catweb/ui/pages/view_page/image/image_reader.dart';
import 'package:catweb/ui/pages/view_page/image/image_viewer.dart';
import 'package:catweb/utils/void_image.dart';
import 'package:extended_image/extended_image.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Images implements ResourceSource<ImageResourceKey, Uint8List> {
  final bytes = List.generate(12, (_) => Uint8List.fromList(voidImageData));
  final requests = List.filled(12, 0);

  @override
  Future<ResourceLoadResult<Uint8List>> load(
    ImageResourceKey key,
    CancellationScope cancellation,
    void Function(ResourceProgress) onProgress,
  ) async {
    final index = int.parse(key.uri!.pathSegments.last);
    requests[index]++;
    // 重新读取磁盘时也会产生新的字节实例，不能靠测试数据复用命中解码缓存。
    bytes[index] = Uint8List.fromList(voidImageData);
    return ResourceLoadResult(bytes[index]);
  }
}

class _Pages implements ReaderSource {
  @override
  ReaderSnapshot get snapshot => (
    totalCount: 12,
    length: 12,
    loadedCount: 12,
    hasNext: false,
    indexed: true,
    loading: false,
    failure: null,
  );

  @override
  Stream<ReaderSnapshot> get states => const Stream.empty();

  @override
  ReaderItem? itemAt(int index) => index < 0 || index >= 12
      ? null
      : ReaderItem(
          (this, index),
          null,
          DirectImageTarget(
            ImageReaderResult(
              image: ImageResult(url: 'https://test/$index'),
              envs: const [],
              errors: const [],
            ),
          ),
        );

  @override
  Future<void> ensureIndex(int index) async {}
  @override
  Future<void> loadNext() async {}
  @override
  Future<void> retry() async {}
  @override
  Future<void> dispose() async {}
}

void main() {
  for (final layout in [
    const ReaderLayout(ReaderDirection.ltr, ReaderDisplayType.single),
    const ReaderLayout(ReaderDirection.rtl, ReaderDisplayType.single),
    const ReaderLayout(ReaderDirection.ttbPaged, ReaderDisplayType.single),
    const ReaderLayout(ReaderDirection.ltr, ReaderDisplayType.double),
    const ReaderLayout(ReaderDirection.ltr, ReaderDisplayType.doubleCover),
  ]) {
    testWidgets('${layout.direction}/${layout.type} 相邻页预解码，往返点击首帧有图且退出释放', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final settings = SettingService(await SharedPreferences.getInstance());
      settings.preloadCount.value = 6;
      addTearDown(settings.dispose);
      final images = _Images();
      final session = ReaderSession.offline(
        initialSource: _Pages(),
        repository: ImageRepository.local('test', images),
        layout: layout,
        title: 'test',
      );
      final cache = PaintingBinding.instance.imageCache;
      final previousLimit = cache.maximumSizeBytes;
      // 模拟大图无法进入全局缓存，仍需由相邻页持有解码帧。
      cache.maximumSizeBytes = 1;
      addTearDown(() => cache.maximumSizeBytes = previousLimit);
      await tester.pumpWidget(
        Provider.value(
          value: settings,
          child: CupertinoApp(home: ImageReader(session: session)),
        ),
      );
      await tester.pump();
      final next = layout.imageIndicesOf(1, 12);
      final first = layout.imageIndicesOf(0, 12);
      for (var attempt = 0; attempt < 100; attempt++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
        if ([...first, ...next].every((index) {
          final status = cache.statusForKey(MemoryImage(images.bytes[index]));
          return status.live && !status.pending;
        })) {
          break;
        }
      }
      for (final index in next) {
        final status = cache.statusForKey(MemoryImage(images.bytes[index]));
        expect(status.live, isTrue);
        expect(status.pending, isFalse);
        expect(
          find.byWidgetPredicate((w) => w is ImageViewer && w.index == index),
          findsNothing,
        );
      }
      // 文件预加载窗口内的更远页面不占用解码内存。
      expect(cache.statusForKey(MemoryImage(images.bytes[6])).live, isFalse);

      final context = tester.element(find.byType(ImageViewer).first);
      final reader = context.read<ReaderNotifier>();
      void expectFrames(List<int> indices) {
        for (final index in indices) {
          final viewer = find.byWidgetPredicate(
            (w) => w is ImageViewer && w.index == index,
          );
          final frames = tester.widgetList<Widget>(
            find.descendant(
              of: viewer,
              matching: find.byWidgetPredicate(
                (w) => w is RawImage || w is ExtendedRawImage,
              ),
            ),
          );
          expect(frames, isNotEmpty);
          for (final frame in frames) {
            expect(switch (frame) {
              RawImage(:final image) || ExtendedRawImage(:final image) => image,
              _ => null,
            }, isNotNull);
          }
        }
      }

      for (final preload in [6, 0]) {
        settings.preloadCount.value = preload;
        await tester.pump();
        for (var turn = 0; turn < 8; turn++) {
          final forward = turn.isEven;
          final indices = forward ? next : first;
          await tester.tapAt(switch (layout.direction) {
            ReaderDirection.rtl => Offset(forward ? 20 : 780, 300),
            ReaderDirection.ttbPaged => Offset(400, forward ? 550 : 100),
            _ => Offset(forward ? 780 : 20, 300),
          });
          // 图片支持双击缩放，单击要等双击识别窗口结束才会触发翻页。
          await tester.pump(const Duration(milliseconds: 350));
          expect(reader.currentPage, indices.first);
          expectFrames(indices);
          for (final index in [...first, ...next]) {
            expect(images.requests[index], 1, reason: '已读相邻页不应重新读取文件');
            expect(
              cache.statusForKey(MemoryImage(images.bytes[index])).live,
              isTrue,
              reason: '往返切图期间，两页的解码帧都应保持活动',
            );
          }
        }
      }
      reader.jumpToPage(8);
      await tester.pump();
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      for (final index in [...first, ...next]) {
        expect(
          cache.statusForKey(MemoryImage(images.bytes[index])).live,
          isFalse,
          reason: '远跳后释放相邻范围外的解码帧',
        );
        expect(
          session.repository.isLoaded(
            ImageResourceDescriptor.fromImage(
              ImageResult(url: 'https://test/$index'),
              ImageResourceVariant.reader,
            ),
            ImageResourceVariant.reader,
          ),
          isFalse,
          reason: '远跳后释放相邻范围外的文件引用',
        );
      }
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      for (final bytes in images.bytes) {
        expect(cache.statusForKey(MemoryImage(bytes)).live, isFalse);
      }
    });
  }
}
