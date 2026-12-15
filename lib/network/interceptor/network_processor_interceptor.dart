import 'dart:convert';
import 'dart:typed_data';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/site_runtime/active_request_hosts.dart';
import 'package:catweb/data/site_runtime/processor_fingerprint.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/network/runtime/image_transformer.dart';
import 'package:catweb/network/runtime/mirror_router.dart';
import 'package:catweb/network/runtime/network_processor_runtime.dart';
import 'package:catweb/network/runtime/processor_request_metadata.dart';
import 'package:catweb/src/rust/models/runtime.dart' as model;
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

/// Stores validated, processed bytes in the cache after the script succeeds.
final class NetworkProcessorInterceptor extends Interceptor {
  NetworkProcessorInterceptor({
    required this.dio,
    required this.options,
    required this.cacheOptions,
    required this.siteId,
    this.defaultTarget = ProcessorTarget.document,
  }) : runtime = SiteNetworkProcessorRuntime(options: options),
       fingerprint = processorConfigurationFingerprint(options);

  static const _marker = 'x-catweb-processed-v1';
  static const _redirectCodes = {301, 302, 303, 307, 308};
  static const _maxRedirects = 10;

  final Dio dio;
  final SiteOptions options;
  final CacheOptions cacheOptions;
  final String siteId;
  final ProcessorTarget defaultTarget;
  final String fingerprint;
  SiteNetworkProcessorRuntime runtime;

  bool _applies(ProcessorTarget target) =>
      options.requestProcessor.applies(target) ||
      options.responseProcessor.applies(target);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final request = options;
    try {
      runtime.check(request);
      request.extra.putIfAbsent(processorTargetKey, () => defaultTarget);
      final target = request.extra[processorTargetKey] as ProcessorTarget;
      final checkMirrorRedirects =
          target == ProcessorTarget.image &&
          request.extra.containsKey(mirrorSnapshotKey) &&
          runtime.allowedDomain.isNotEmpty;
      if (!_applies(target) &&
          request.extra[imageTransformKey] == null &&
          !checkMirrorRedirects) {
        handler.next(request);
        return;
      }
      _restoreRedirectHeaders(request);
      final snapshot = await runtime.request(request);
      runtime.check(request);
      _applyRequest(request, snapshot);
      _checkHost(request.uri);
      request.extra[processorSnapshotKey] = snapshot;
      if (_applies(target) || request.extra[imageTransformKey] != null) {
        _configureCache(request, snapshot, target);
      }
      handler.next(request);
    } catch (error, stack) {
      handler.reject(_error(request, 'request', error, stack));
    }
  }

  void _restoreRedirectHeaders(RequestOptions request) {
    final headers = request.extra[processorRedirectHeadersKey];
    if (headers is! Map<String, dynamic>) return;
    final cookie = request.headers['cookie'];
    request.headers = Map<String, dynamic>.from(headers);
    if (!request.headers.containsKey('cookie') && cookie != null) {
      request.headers['cookie'] = cookie;
    }
  }

  void _applyRequest(RequestOptions request, model.ProcessorRequest snapshot) {
    request.path = snapshot.url;
    request.baseUrl = '';
    request.queryParameters.clear();
    request.method = snapshot.method;
    request.headers = Map<String, dynamic>.from(snapshot.headers);
    request.data = snapshot.bodyType == 'none' ? null : snapshot.body;
    request.headers.remove(Headers.contentLengthHeader);
    request.responseType = ResponseType.bytes;
    // Processors preserve their request context through every checked redirect.
    request.followRedirects = false;
    final validate = request.validateStatus;
    request.validateStatus = (status) =>
        _redirectCodes.contains(status) || validate(status);
  }

  void _checkHost(Uri uri) {
    if (runtime.allowedDomain.isNotEmpty) {
      ensureActiveRequestHost(uri, runtime.allowedDomain.split('\n').toSet());
    }
  }

  void _configureCache(
    RequestOptions request,
    model.ProcessorRequest snapshot,
    ProcessorTarget target,
  ) {
    final inherited = request.extra[extraKey] as CacheOptions? ?? cacheOptions;
    final transform =
        request.extra[imageTransformKey] as ImageTransformRequest?;
    final identity = processorFingerprint({
      if (transform != null)
        'image': [
          transform.transformer.fingerprint,
          transform.url,
          transform.context,
          inherited.keyBuilder(url: request.uri),
        ],
      'site': siteId,
      'config': fingerprint,
      'endpointId': snapshot.endpointId,
      'source': snapshot.source,
      'url': snapshot.url,
      'method': snapshot.method,
      'body': snapshot.body,
      'headers': snapshot.headers,
      'context': snapshot.contextJson,
      'target': snapshot.target,
      'variant': snapshot.imageVariant,
    });
    final policy =
        options.requestProcessor.applies(target) &&
            !options.requestProcessor.cacheable
        ? CachePolicy.noCache
        : inherited.policy;
    request.extra.addAll(
      inherited
          .copyWith(
            policy: policy,
            keyBuilder: ({headers, required url, body}) => identity,
          )
          .toExtra(),
    );
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    final request = response.requestOptions;
    try {
      runtime.check(request);
      final target =
          request.extra[processorTargetKey] as ProcessorTarget? ??
          defaultTarget;
      final transform =
          request.extra[imageTransformKey] as ImageTransformRequest?;
      if (request.extra[processorSnapshotKey] != null &&
          _redirectCodes.contains(response.statusCode)) {
        handler.resolve(await _followRedirect(response));
        return;
      }
      final process = options.responseProcessor.applies(target);
      if (!process && transform == null) {
        handler.next(response);
        return;
      }
      final marker = transform == null
          ? fingerprint
          : '$fingerprint:${transform.transformer.fingerprint}';
      // Cache hits already contain final content and must not be decrypted twice.
      if (response.extra[extraFromNetworkKey] == false) {
        if (response.headers.value(_marker) != marker) {
          throw StateError('responseProcessor: incompatible cached content');
        }
        handler.next(response);
        return;
      }
      final status = response.statusCode ?? 0;
      if (status >= 200 && status < 300) {
        if (process) await _processResponse(response, status);
        if (transform != null) {
          final png = await transform.apply(
            response.data as List<int>,
            () => runtime.check(request),
            actualUrl: request.extra.containsKey(mirrorSnapshotKey)
                ? response.realUri.toString()
                : null,
          );
          runtime.check(request);
          if (png != null) {
            response.data = png;
            response.headers.set('content-type', 'image/png');
            for (final header in [
              'content-length',
              'content-encoding',
              'content-md5',
            ]) {
              response.headers.removeAll(header);
            }
          }
        }
        response.headers.set(_marker, marker);
        // Original validators cannot validate processed cache entries.
        response.headers.removeAll('etag');
        response.headers.removeAll('last-modified');
      }
      handler.next(response);
    } catch (error, stack) {
      handler.reject(_error(request, 'response', error, stack));
    }
  }

  Future<Response> _followRedirect(Response response) async {
    final request = response.requestOptions;
    final location = response.headers.value('location');
    final redirects = request.extra[processorRedirectCountKey] as int? ?? 0;
    if (location == null || redirects >= _maxRedirects) {
      throw StateError('redirect location missing or limit exceeded');
    }
    final uri = response.realUri.resolve(location);
    if (!const {'http', 'https'}.contains(uri.scheme) ||
        uri.userInfo.isNotEmpty) {
      throw StateError('invalid redirect URL');
    }
    _checkHost(uri);
    final sameOrigin = request.uri.origin == uri.origin;
    final snapshot =
        request.extra[processorSnapshotKey] as model.ProcessorRequest;
    final headers = sameOrigin
        ? Map<String, dynamic>.from(request.headers)
        : <String, dynamic>{};
    var method = request.method;
    Object? body = request.data;
    if (response.statusCode == 303 ||
        ((response.statusCode == 301 || response.statusCode == 302) &&
            method == 'POST')) {
      method = 'GET';
      body = null;
      headers.removeWhere(
        (key, _) => const {
          'content-type',
          'content-length',
          'content-encoding',
        }.contains(key.toLowerCase()),
      );
    }
    final next = request.copyWith(
      path: uri.toString(),
      baseUrl: '',
      queryParameters: {},
      method: method,
      headers: headers,
      extra: {
        ...request.extra,
        processorRedirectCountKey: redirects + 1,
        processorRedirectKey: true,
        processorContextKey: jsonDecode(snapshot.contextJson),
        processorRedirectHeadersKey: sameOrigin ? headers : null,
      },
    );
    next.data = body;
    final result = await dio.fetch<dynamic>(next);
    runtime.check(request);
    return result;
  }

  Future<void> _processResponse(Response response, int status) async {
    final request = response.requestOptions;
    final output = await runtime.response(
      request,
      model.ProcessorResponse(
        url: response.realUri.toString(),
        status: status,
        headers: {
          for (final entry in response.headers.map.entries)
            if (entry.key.toLowerCase() != _marker)
              entry.key.toLowerCase(): entry.value.join(','),
        },
        body: Uint8List.fromList((response.data as List<int>?) ?? const []),
      ),
    );
    runtime.check(request);
    response.data = output.body;
    response.headers = Headers.fromMap({
      for (final entry in output.headers.entries) entry.key: [entry.value],
    });
  }

  DioException _error(
    RequestOptions request,
    String stage,
    Object error,
    StackTrace stack,
  ) {
    // Processing failures cannot be replaced with a stale cache fallback.
    final cache = request.extra[extraKey] as CacheOptions?;
    if (cache != null) {
      request.extra.addAll(
        cache
            .copyWith(
              hitCacheOnNetworkFailure: false,
              hitCacheOnErrorCodes: const [],
            )
            .toExtra(),
      );
    }
    return DioException(
      requestOptions: request,
      error: error,
      stackTrace: stack,
      type:
          error is CancellationException ||
              request.cancelToken?.isCancelled == true
          ? DioExceptionType.cancel
          : DioExceptionType.badResponse,
      message: '${stage}Processor: processing failed ($error)',
    );
  }
}
