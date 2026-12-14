import '../loading/paged_loader.dart';
import '../media/image_repository.dart';
import '../models/image_with_preview.dart';
import '../site_runtime/runtime_contracts.dart';
import '../site_runtime/site_definition.dart';
import '../site_runtime/site_executor.dart';
import 'reader_source.dart';

/// 路由拥有分页窗口，站点拥有执行器和图片仓库。
final class ReaderSession {
  ReaderSession({
    required this.source,
    required this.initialIndex,
    required this.executor,
    required this.repository,
  });
  final ReaderSource source;
  final int initialIndex;
  final SiteExecutor executor;
  final ImageRepository repository;

  Future<void> dispose() => source.dispose();
}

final class ReaderSessionFactory {
  const ReaderSessionFactory(this.executor, this.repository);
  final SiteExecutor executor;
  final ImageRepository repository;

  ReaderSession open({
    required PagedLoader<ImageWithPreviewModel> parent,
    required EndpointRule endpoint,
    required RequestContext context,
    required int index,
  }) {
    if (parent.state.itemAt(index) == null) {
      throw const SiteRuntimeException('该图片尚未加载');
    }
    return ReaderSession(
      source: PagedReaderSource(parent.fork(), endpoint, context),
      initialIndex: index,
      executor: executor,
      repository: repository,
    );
  }
}
