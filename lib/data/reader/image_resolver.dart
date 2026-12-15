import '../loading/cancellation.dart';
import '../models/ffi/result/result.dart';
import '../site_runtime/runtime_contracts.dart';
import '../site_runtime/site_executor.dart';
import 'reader_source.dart';

final class ImageResolver {
  const ImageResolver(this.executor);
  final SiteExecutor executor;

  Future<ImageReaderResult> resolve(
    ReaderTarget target,
    CancellationScope cancellation, {
    bool refresh = false,
    void Function(RequestContext)? onContext,
  }) async {
    cancellation.throwIfCancelled();
    if (target.error case final error?) throw SiteRuntimeException(error);
    switch (target) {
      case DirectImageTarget(:final images):
        return images;
      case EndpointTarget(:final endpoint, :final context):
        final result = await executor.execute<ImageReaderResult>(
          SiteOperation(
            endpointId: endpoint.id,
            context: context,
            cacheDirective: refresh
                ? CacheDirective.refresh
                : CacheDirective.normal,
          ),
          cancellation,
        );
        onContext?.call(result.context);
        return result.data;
    }
  }
}
