import 'dart:async';
import 'dart:typed_data';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/load_failure.dart';
import 'package:catweb/data/loading/resource_loader.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/site_runtime/json_values.dart';
import 'package:catweb/data/site_runtime/mirror_rules.dart';
import 'package:catweb/data/site_runtime/processor_fingerprint.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/network/runtime/image_transformer.dart';
import 'package:catweb/network/runtime/mirror_router.dart';
import 'package:catweb/network/runtime/processor_request_metadata.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

/// 图片资源的业务用途；用途会参与缓存键计算。
enum ImageResourceVariant { preview, reader }

/// 与 Flutter 图片组件无关的图片请求描述。
final class ImageResourceDescriptor {
  const ImageResourceDescriptor({
    required this.uri,
    this.mirrorTemplate,
    required this.cacheIdentity,
    this.transformerId,
    this.processingContext = const {},
  });

  /// 画质可能共用规则缓存键，阅读图同时按实际地址去重。
  factory ImageResourceDescriptor.fromImage(
    ImageResult image,
    ImageResourceVariant variant,
  ) => ImageResourceDescriptor.fromUrl(
    image.url ?? '',
    transformerId: image.transformerId,
    processingContext: image.processingContext,
    cacheKey: variant == ImageResourceVariant.reader
        ? '${image.cacheKey ?? image.url}:${image.url}'
        : image.cacheKey,
  );

  /// 从字符串 URL 创建描述；未指定 [cacheKey] 时使用 URL 作为缓存身份。
  factory ImageResourceDescriptor.fromUrl(
    String url, {
    String? cacheKey,
    String? transformerId,
    Map<String, Object?> processingContext = const {},
  }) {
    if (url.isEmpty) throw StateError('Image URL is empty');
    final mirror = mirrorStart.hasMatch(url);
    return ImageResourceDescriptor(
      uri: mirror ? null : Uri.parse(url),
      mirrorTemplate: mirror ? url : null,
      transformerId: transformerId,
      cacheIdentity: cacheKey ?? url,
      processingContext: freezeJsonMap(
        processingContext,
        path: r'$.processingContext',
      ),
    );
  }

  final String? transformerId;
  final Map<String, Object?> processingContext;
  final Uri? uri;
  final String? mirrorTemplate;
  final String cacheIdentity;
}

/// 图片资源的稳定去重键。
///
/// [siteId]、[cacheIdentity] 和 [variant] 决定相等性，使同一站点内的预览图与
/// 阅读图可以共享各自稳定的任务和磁盘缓存。
final class ImageResourceKey {
  const ImageResourceKey({
    required this.siteId,
    required this.uri,
    this.mirrorTemplate,
    required this.cacheIdentity,
    required this.variant,
    this.transformerId,
    this.processingContext = const {},
    this.processorIdentity = '',
  });

  final String siteId;
  final Uri? uri;
  final String? mirrorTemplate;
  final String cacheIdentity;
  final ImageResourceVariant variant;
  final String? transformerId;
  final Map<String, Object?> processingContext;
  final String processorIdentity;
  String get processingIdentity => processorFingerprint(processingContext);

  @override
  bool operator ==(Object other) =>
      other is ImageResourceKey &&
      other.siteId == siteId &&
      other.cacheIdentity == cacheIdentity &&
      other.variant == variant &&
      other.transformerId == transformerId &&
      other.processingIdentity == processingIdentity &&
      other.processorIdentity == processorIdentity;

  @override
  int get hashCode => Object.hash(
    siteId,
    cacheIdentity,
    variant,
    transformerId,
    processingIdentity,
    processorIdentity,
  );
}

/// 统一管理预览图与阅读图字节加载的仓库。
///
/// 仓库只返回字节资源 handle，Flutter codec 和 widget 生命周期由 UI 适配层负责。
final class ImageRepository {
  ImageRepository({
    required this.siteId,
    required Dio dio,
    required CacheOptions cacheOptions,
    required int maxConcurrency,
    MirrorRouter? mirrors,
    List<ImageTransformerRule> transformers = const [],
    this.processorIdentity = '',
    this.authenticationIdentity,
    LoadFailureMapper failureMapper = const DefaultLoadFailureMapper(),
  }) {
    final source = DioImageResourceSource(
      mirrors: mirrors,
      dio: dio,
      cacheOptions: cacheOptions,
      transformers: {
        for (final rule in transformers) rule.id: ImageTransformer(rule),
      },
    );
    _source = source;
    _loader = ResourceLoader<ImageResourceKey, Uint8List>(
      source: source,
      maxConcurrency: maxConcurrency,
      retention: ResourceRetention.whileReferenced,
      failureMapper: failureMapper,
    );
  }

  final String siteId;
  final String processorIdentity;
  final String Function()? authenticationIdentity;
  ImageRepository.local(
    this.siteId,
    ResourceSource<ImageResourceKey, Uint8List> source,
  ) : processorIdentity = '',
      authenticationIdentity = null,
      _source = null {
    _loader = ResourceLoader(
      source: source,
      maxConcurrency: 3,
      retention: ResourceRetention.whileReferenced,
    );
  }

  late final DioImageResourceSource? _source;
  late final ResourceLoader<ImageResourceKey, Uint8List> _loader;

  // 同一条预览数据滚出屏幕后再创建组件，仍沿用首次排版的比例。
  final _previewRatios = Expando<({double? cached})>();
  final _decodedRatios = <ImageResourceKey, double>{};

  double aspectRatioFor(
    ImageResult? image,
    double? fallback, {
    ImageResourceVariant variant = ImageResourceVariant.preview,
  }) {
    final defaultRatio = fallback ?? 3 / 4;
    if (image == null) return defaultRatio;
    final declared = image.declaredAspectRatio;
    if (declared != null) return declared;
    if (image.url?.trim().isNotEmpty != true) return defaultRatio;
    double? cached() =>
        _decodedRatios[_keyFor(
          ImageResourceDescriptor.fromImage(image, variant),
          variant,
        )];
    if (variant == ImageResourceVariant.reader) return cached() ?? defaultRatio;
    final snapshot = _previewRatios[image] ??= (cached: cached());
    return snapshot.cached ?? defaultRatio;
  }

  void rememberAspectRatio(
    ImageResult image,
    ImageResourceVariant variant,
    double ratio,
  ) {
    if (!ratio.isFinite || ratio <= 0) return;
    final key = _keyFor(
      ImageResourceDescriptor.fromImage(image, variant),
      variant,
    );
    _decodedRatios.remove(key);
    _decodedRatios[key] = ratio;
    if (_decodedRatios.length > 1000) {
      _decodedRatios.remove(_decodedRatios.keys.first);
    }
  }

  /// 只查询内存中已完成的图片，不调度磁盘或网络请求。
  bool isLoaded(ImageResourceDescriptor image, ImageResourceVariant variant) =>
      _loader.stateOf(_keyFor(image, variant)) is ResourceSuccess<Uint8List>;

  /// 获取图片资源；返回的 handle 必须由调用方释放。
  ResourceHandle<ImageResourceKey, Uint8List> acquire(
    ImageResourceDescriptor image, {
    ImageResourceVariant variant = ImageResourceVariant.preview,
    int priority = 0,
  }) {
    return _loader.acquire(_keyFor(image, variant), priority: priority);
  }

  /// Bypass the disk cache on the next load and refresh any active consumers.
  void refresh(
    ImageResourceDescriptor image, {
    ImageResourceVariant variant = ImageResourceVariant.preview,
  }) {
    final key = _keyFor(image, variant);
    _source?.refresh(key);
    _loader.refresh(key);
  }

  ImageResourceKey _keyFor(
    ImageResourceDescriptor image,
    ImageResourceVariant variant,
  ) => ImageResourceKey(
    siteId: siteId,
    uri: image.uri,
    mirrorTemplate: image.mirrorTemplate,
    cacheIdentity: image.transformerId == null
        ? image.cacheIdentity
        : processorFingerprint([
            image.cacheIdentity,
            image.mirrorTemplate ?? image.uri.toString(),
            _source?.transformers[image.transformerId]?.fingerprint,
          ]),
    variant: variant,
    transformerId: image.transformerId,
    processingContext: image.processingContext,
    processorIdentity:
        '$processorIdentity:${authenticationIdentity?.call() ?? ''}',
  );

  /// 取消全部图片任务并释放调度器。
  Future<void> dispose() => _loader.dispose();
}

/// 使用 Dio 和磁盘缓存实现的图片资源源。
final class DioImageResourceSource
    implements ResourceSource<ImageResourceKey, Uint8List> {
  final MirrorRouter? mirrors;
  DioImageResourceSource({
    this.mirrors,
    required this.dio,
    required this.cacheOptions,
    this.transformers = const {},
  });

  final Map<String, ImageTransformer> transformers;

  final Dio dio;
  final CacheOptions cacheOptions;
  final Set<ImageResourceKey> _refreshKeys = {};

  void refresh(ImageResourceKey key) => _refreshKeys.add(key);

  @override
  Future<ResourceLoadResult<Uint8List>> load(
    ImageResourceKey key,
    CancellationScope cancellation,
    void Function(ResourceProgress progress) onProgress,
  ) async {
    cancellation.throwIfCancelled();
    final cancelToken = CancelToken();
    unawaited(
      cancellation.whenCancelled.then((reason) {
        if (!cancelToken.isCancelled) cancelToken.cancel(reason);
      }),
    );
    try {
      final id = key.transformerId;
      final transformer = transformers[id];
      if (id != null && transformer == null) {
        throw StateError('Unknown image transformer: $id');
      }
      final refresh = _refreshKeys.remove(key);
      final template = key.mirrorTemplate;
      String? group;
      String path = '';
      if (template != null) {
        final match = mirrorToken.matchAsPrefix(template);
        if (match == null || mirrors == null) {
          throw const FormatException('图片镜像地址无效');
        }
        path = template.substring(match.end);
        if (!isMirrorPath(path) || mirrorStart.hasMatch(path)) {
          throw const FormatException('图片镜像地址无效');
        }
        group = match[1]!;
      }
      final tried = <String>{};
      for (var attempt = 1; ; attempt++) {
        cancellation.throwIfCancelled();
        final route = group == null
            ? null
            : await mirrors!.choose(group, tried, cancellation);
        final url = route == null
            ? key.uri!.toString()
            : Uri.parse(route.origin + path).toString();
        final prefix = route == null ? '' : '${route.origin}:';
        try {
          final response = await dio.get<Uint8List>(
            url,
            cancelToken: cancelToken,
            onReceiveProgress: (loaded, total) {
              onProgress(
                ResourceProgress(
                  loaded: loaded,
                  total: total > 0 ? total : null,
                ),
              );
            },
            options: Options(
              responseType: ResponseType.bytes,
              extra: {
                ...cacheOptions
                    .copyWith(
                      policy: refresh
                          ? CachePolicy.refreshForceCache
                          : CachePolicy.forceCache,
                      keyBuilder: ({headers, required url, body}) =>
                          '$prefix${key.siteId}:${key.variant.name}:${key.cacheIdentity}:${key.processorIdentity}:${key.processingIdentity}',
                    )
                    .toExtra(),
                if (transformer != null)
                  imageTransformKey: ImageTransformRequest(
                    transformer,
                    url,
                    key.variant.name,
                    key.processingContext,
                  ),
                if (route != null) mirrorSnapshotKey: {route.id: route.origin},
                processorAttemptKey: attempt,
                processorTargetKey: ProcessorTarget.image,
                processorContextKey: key.processingContext,
                processorVariantKey: key.variant.name,
              },
            ),
          );
          cancellation.throwIfCancelled();
          final bytes = response.data;
          if (bytes == null || bytes.isEmpty) {
            throw StateError('Image response is empty: $url');
          }
          if (route != null &&
              response.extra[extraFromNetworkKey] != false &&
              response.realUri.origin == route.origin) {
            mirrors!.report(route, success: true);
          }
          return ResourceLoadResult(
            bytes,
            fromCache: response.extra[extraFromNetworkKey] == false,
          );
        } on DioException catch (error) {
          if (route == null ||
              cancellation.isCancelled ||
              !mirrorNetworkFailure(error) ||
              error.requestOptions.method != 'GET' ||
              error.requestOptions.uri.origin != route.origin) {
            rethrow;
          }
          mirrors!.report(route, success: false);
          if (attempt >= 3) rethrow;
        }
      }
    } on DioException catch (error) {
      if (cancellation.isCancelled || error.type == DioExceptionType.cancel) {
        throw CancellationException(cancellation.reason);
      }
      // Preserve transform diagnostics and allow manual retry through the
      // resource loader, without treating this as a transport retry.
      if (error.error case final ImageTransformException failure) throw failure;
      rethrow;
    }
  }
}

extension ImageDimensions on ImageResult {
  double? get declaredAspectRatio {
    final w = width;
    final h = height;
    if (w == null || h == null || w <= 0 || h <= 0) return null;
    final ratio = w / h;
    return ratio.isFinite && ratio > 0 ? ratio : null;
  }
}
