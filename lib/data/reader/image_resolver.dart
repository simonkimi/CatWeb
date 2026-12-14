import '../loading/cancellation.dart';
import '../models/ffi/result/result.dart';
import '../site_runtime/runtime_contracts.dart';
import '../site_runtime/site_definition.dart';
import '../site_runtime/site_executor.dart';
import 'reader_source.dart';

final class ImageResolver {
  const ImageResolver(this.executor);
  final SiteExecutor executor;

  Future<ImageReaderResult> resolve(
    ReaderTarget target,
    CancellationScope cancellation, {
    bool refresh = false,
  }) async {
    cancellation.throwIfCancelled();
    switch (target) {
      case DirectImageTarget(:final images):
        return images;
      case EndpointTarget(:final endpoint, :final context):
        if (endpoint.source is! ParentEndpointSource &&
            (context.variables['idcode']?.toString().trim().isNotEmpty !=
                true) &&
            context.parent.isEmpty) {
          throw const SiteRuntimeException('图片未配置阅读目标');
        }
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
        return result.data;
    }
  }
}
