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
    required int initialIndex,
    required SiteExecutor this.executor,
    required this.repository,
  }) : _start = initialIndex,
       savedLayout = null,
       title = null,
       _source = initialSource,
       chapters = null;
  ReaderSession._chapter(
    this.executor,
    this.repository,
    this.chapters,
    this._start,
  ) : savedLayout = null,
      title = null,
      _source = null;

  final ChapterController? chapters;
  final ReaderSource? _source;
  ReaderSource get source => chapters?.source ?? _source!;
  final int _start;
  late final ReaderSource _firstSource = source;
  int get initialIndex => identical(source, _firstSource) ? _start : 0;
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
       _start = 0,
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
    int page = 0,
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
      final start = await ensureReadingPage(
        (controller.source as PagedReaderSource).loader,
        page,
      );
      return ReaderSession._chapter(executor, repository, controller, start);
    } catch (_) {
      await controller.dispose();
      rethrow;
    }
  }
}

Future<int> ensureReadingPage(
  PagedLoader<ImageWithPreviewModel> loader,
  int page,
) async {
  int target = page;
  while (true) {
    final state = loader.state;
    final count =
        state.totalCount ?? (!state.hasNext ? state.visibleLength : null);
    if (count == 0) throw const SiteRuntimeException('没有可阅读的图片');
    if (count != null && count > 0 && target >= count) target = count - 1;
    if (state.itemAt(target) != null) return target;
    if (state.failure != null) {
      throw SiteRuntimeException(state.failure!.displayMessage);
    }
    await loader.ensureIndex(target);
    final next = loader.state;
    if (next.failure != null) {
      throw SiteRuntimeException(next.failure!.displayMessage);
    }
    if (next.itemAt(target) == null &&
        next.loadedCount == state.loadedCount &&
        next.hasNext == state.hasNext &&
        next.totalCount == state.totalCount) {
      throw const SiteRuntimeException('无法加载阅读位置');
    }
  }
}
