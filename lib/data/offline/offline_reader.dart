import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../controller/settings.dart';
import '../database/database.dart';
import '../loading/cancellation.dart';
import '../loading/resource_loader.dart';
import '../media/image_repository.dart';
import '../models/ffi/result/base.dart';
import '../models/ffi/result/result.dart';
import '../reader/reader_layout.dart';
import '../reader/reader_session.dart';
import '../reader/reader_source.dart';

/// Offline URLs are opaque page indices. No site executor or HTTP client exists.
final class OfflineReaderSource
    implements ReaderSource, ResourceSource<ImageResourceKey, Uint8List> {
  OfflineReaderSource(this.directory, this.pages);
  final String directory;
  final List<OfflinePage> pages;

  StreamSubscription<OfflinePage>? _updates;

  ReaderSession session(OfflineTask task, Stream<OfflinePage> updates) {
    final repository = ImageRepository.local(task.id, this);
    if (task.completed < pages.length) {
      _updates = updates.where((page) => page.taskId == task.id).listen((page) {
        pages[page.position] = page;
        final model = itemAt(page.position)!.preview!;
        const variant = ImageResourceVariant.reader;
        repository.refresh(
          ImageResourceDescriptor.fromImage(model, variant),
          variant: variant,
        );
      });
    }
    return ReaderSession.offline(
      initialSource: this,
      repository: repository,
      title: task.title,
      layout: ReaderLayout(
        ReaderDirection.values.byName(task.direction),
        ReaderDisplayType.values.byName(task.displayMode),
      ),
    );
  }

  @override
  ReaderSnapshot get snapshot => (
    totalCount: pages.length,
    length: pages.length,
    loadedCount: pages.length,
    hasNext: false,
    indexed: true,
    loading: false,
    failure: null,
  );
  @override
  Stream<ReaderSnapshot> get states => const Stream.empty();
  @override
  ReaderItem? itemAt(int index) {
    if (index < 0 || index >= pages.length) return null;
    final image = ImageResult.fromJson(jsonDecode(pages[index].geometry))
        .copyWith(url: 'offline:$index');
    return ReaderItem(
      (this, index),
      image,
      DirectImageTarget(
        ImageReaderResult(image: image, envs: const [], errors: const []),
      ),
    );
  }

  @override
  Future<ResourceLoadResult<Uint8List>> load(
    ImageResourceKey key,
    CancellationScope cancellation,
    void Function(ResourceProgress) onProgress,
  ) async {
    cancellation.throwIfCancelled();
    final page = pages[int.parse(key.uri!.path)];
    try {
      final bytes = await File(p.join(directory, page.path)).readAsBytes();
      if (page.size != null && bytes.length != page.size) {
        throw const FileSystemException();
      }
      cancellation.throwIfCancelled();
      return ResourceLoadResult(bytes, fromCache: true);
    } on FileSystemException {
      throw const FileSystemException('此图片尚未缓存或文件缺失');
    }
  }

  @override
  Future<void> ensureIndex(int index) async {}
  @override
  Future<void> loadNext() async {}
  @override
  Future<void> retry() async {}
  @override
  Future<void> dispose() async {
    await _updates?.cancel();
  }
}
