import '../loading/load_failure.dart';
import '../loading/paged_loader.dart';
import '../models/ffi/result/base.dart';
import '../models/ffi/result/result.dart';
import '../models/image_with_preview.dart';
import '../site_runtime/runtime_contracts.dart';
import '../site_runtime/site_definition.dart';

sealed class ReaderTarget {
  const ReaderTarget();

  factory ReaderTarget.fromItem(
    ImageWithPreviewModel item,
    EndpointRule endpoint,
    RequestContext context,
  ) {
    if (endpoint.source is DirectImageEndpointSource) {
      return DirectImageTarget(
        ImageReaderResult(
          image: item.previewImage,
          envs: const [],
          errors: const [],
        ),
      );
    }
    return EndpointTarget(
      endpoint,
      (item.requestContext ?? context).forItem(item.idCode, item.parentData),
    );
  }

  String? get error;
}

final class DirectImageTarget extends ReaderTarget {
  const DirectImageTarget(this.images);
  final ImageReaderResult images;

  @override
  String? get error =>
      images.image?.url?.trim().isNotEmpty == true ? null : '当前条目没有可用图片地址';
}

final class EndpointTarget extends ReaderTarget {
  const EndpointTarget(this.endpoint, this.context);
  final EndpointRule endpoint;
  final RequestContext context;

  @override
  String? get error {
    if (endpoint.source is ParentEndpointSource) return null;
    if (context.variables['idcode']?.toString().trim().isNotEmpty == true ||
        context.parent.isNotEmpty) {
      return null;
    }
    return '图片未配置阅读目标';
  }
}

final class ReaderItem {
  const ReaderItem(this.key, this.preview, this.target);
  // 一个 source 仅属于一个会话和一章，按实例区分相同下标。
  final (ReaderSource, int) key;
  final ImageResult? preview;
  final ReaderTarget target;
}

typedef ReaderSnapshot = ({
  int? totalCount,
  int length,
  int loadedCount,
  bool hasNext,
  bool indexed,
  bool loading,
  LoadFailure? failure,
});

abstract interface class ReaderSource {
  ReaderSnapshot get snapshot;
  Stream<ReaderSnapshot> get states;
  ReaderItem? itemAt(int index);
  Future<void> ensureIndex(int index);
  Future<void> loadNext();
  Future<void> retry();
  Future<void> dispose();
}

final class PagedReaderSource implements ReaderSource {
  PagedReaderSource(this.loader, this.endpoint, this.context);
  final PagedLoader<ImageWithPreviewModel> loader;
  final EndpointRule endpoint;
  final RequestContext context;

  @override
  ReaderSnapshot get snapshot {
    final state = loader.state;
    final indexed = loader.source.capabilities is IndexedPaginationCapabilities;
    return (
      totalCount:
          state.totalCount ?? (!state.hasNext ? state.visibleLength : null),
      length: indexed ? state.visibleLength : state.loadedCount,
      loadedCount: state.loadedCount,
      hasNext: state.hasNext,
      indexed: indexed,
      loading: state.isLoading,
      failure: state.failure,
    );
  }

  @override
  Stream<ReaderSnapshot> get states => loader.states.map((_) => snapshot);

  @override
  ReaderItem? itemAt(int index) {
    final item = loader.state.itemAt(index);
    if (item == null) return null;
    final target = ReaderTarget.fromItem(item, endpoint, context);
    return ReaderItem((this, index), item.previewImage, target);
  }

  @override
  Future<void> ensureIndex(int index) => loader.ensureIndex(index);
  @override
  Future<void> retry() => loader.retry();
  @override
  Future<void> loadNext() => loader.loadNext();
  @override
  Future<void> dispose() => loader.dispose();
}
