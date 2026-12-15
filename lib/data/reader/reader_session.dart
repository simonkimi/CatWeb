import '../../network/runtime/dio_http_transport.dart';
import '../loading/paged_loader.dart';
import '../media/image_repository.dart';
import '../models/ffi/result/result.dart';
import '../models/gallery_models.dart';
import '../models/image_with_preview.dart';
import '../site_runtime/runtime_contracts.dart';
import '../site_runtime/site_definition.dart';
import '../site_runtime/site_executor.dart';
import '../site_runtime/site_page_source.dart';
import 'chapter_controller.dart';
import 'reader_layout.dart';
import 'reader_source.dart';

/// 路由拥有分页窗口，站点拥有执行器和图片仓库。
final class ReaderSession {
  ReaderSession({
    required ReaderSource initialSource,
    required this.initialIndex,
    required SiteExecutor this.executor,
    required this.repository,
  }) : savedLayout = null,
       title = null,
       _source = initialSource,
       chapters = null;
  ReaderSession._chapter(this.executor, this.repository, this.chapters)
    : savedLayout = null,
      title = null,
      _source = null,
      initialIndex = 0;

  final ChapterController? chapters;
  final ReaderSource? _source;
  ReaderSource get source => chapters?.source ?? _source!;
  final int initialIndex;
  final SiteExecutor? executor;
  final ReaderLayout? savedLayout;
  final String? title;
  bool get offline => savedLayout != null;

  ReaderSession.offline({
    required ReaderSource initialSource,
    required this.repository,
    required ReaderLayout layout,
    required this.title,
  }) : _source = initialSource,
       initialIndex = 0,
       chapters = null,
       executor = null,
       savedLayout = layout;
  final ImageRepository repository;

  Future<void> dispose() async {
    await (chapters?.dispose() ?? source.dispose());
    if (offline) await repository.dispose();
  }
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
    final item = parent.state.itemAt(index);
    if (item == null) {
      throw const SiteRuntimeException('该图片尚未加载');
    }
    if (ReaderTarget.fromItem(item, endpoint, context).error
        case final error?) {
      throw SiteRuntimeException(error);
    }
    return ReaderSession(
      initialSource: PagedReaderSource(parent.fork(), endpoint, context),
      initialIndex: index,
      executor: executor,
      repository: repository,
    );
  }

  Future<ReaderSession> openChapter({
    required PagedLoader<GalleryEntry> parent,
    required EndpointRule chapter,
    required RequestContext context,
    required int index,
  }) async {
    final readerId = (chapter.config as GalleryEndpointConfig).reader!;
    final reader = executor.site.endpoint(readerId);
    final controller = ChapterController(parent.fork(), (group) {
      final input = (group.requestContext ?? context).forItem(
        group.idCode,
        group.parentData,
      );
      final loader = PagedLoader<GalleryItemModel>(
        source: MappedSitePageSource<DetailParserResult, GalleryItemModel>(
          executor: executor,
          endpointId: chapter.id,
          context: input,
          itemsOf: (data, ctx) => GalleryPageModel(data, ctx).items,
        ),
        failureMapper: const SiteRuntimeFailureMapper(),
      );
      return PagedReaderSource(loader, reader, input);
    });
    try {
      await controller.openChapter(index);
      return ReaderSession._chapter(executor, repository, controller);
    } catch (_) {
      await controller.dispose();
      rethrow;
    }
  }
}
