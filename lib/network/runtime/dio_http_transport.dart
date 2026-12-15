import 'dart:async';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/load_failure.dart';
import 'package:catweb/data/site_runtime/active_request_hosts.dart';
import 'package:catweb/data/site_runtime/mirror_rules.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/foundation.dart';

import 'image_transformer.dart';
import 'mirror_router.dart';
import 'processor_request_metadata.dart';

/// 传输层可分类、可判断重试能力的异常。
final class TransportException implements Exception {
  const TransportException({
    required this.message,
    required this.retryable,
    this.statusCode,
    this.cause,
  });

  final String message;
  final bool retryable;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => message;
}

/// 使用 Dio 实现的结构化 HTTP 传输层。
///
/// 仅对允许重试的幂等请求处理连接错误、超时、HTTP 429 和 5xx；取消会直接向上传播，
/// 不会被转换成网络失败。
final class DioHttpTransport implements HttpTransport {
  const DioHttpTransport({
    required this.dio,
    required this.cacheOptions,
    this.retryPolicy = const TransportRetryPolicy(),
    this.allowedHosts,
    this.mirrors,
  });

  final Dio dio;
  final MirrorRouter? mirrors;
  final CacheOptions cacheOptions;
  final TransportRetryPolicy retryPolicy;

  /// 安全模式下允许的主动请求主机。为空时不限制，图片请求不经过这里。
  final Set<String>? allowedHosts;

  @override
  Future<RawResponse> send(
    ResolvedRequest request,
    CancellationScope cancellation,
  ) async {
    final watch = Stopwatch()..start();
    var attempts = 0;
    var uri = request.uri;
    final tried = <String>{};
    final router = mirrors;
    final id = request.mirrorGroup;
    if (router != null && router.hasGroups) {
      await router.wait(headerGroups(request.headers.values), cancellation);
    }
    try {
      for (var attempt = 1; ; attempt++) {
        attempts = attempt;
        try {
          final route = id == null
              ? null
              : await router?.choose(id, tried, cancellation);
          if (route != null) {
            final origin = Uri.parse(route.origin);
            uri = request.uri.replace(
              scheme: origin.scheme,
              host: origin.host,
              port: origin.port,
            );
          }
          final response = await _sendOnce(
            uri,
            request,
            cancellation,
            attempt,
            route,
          );
          _logNetwork(
            uri,
            request.method,
            watch.elapsedMilliseconds,
            attempts: attempts,
            bytes: response.body.length,
            statusCode: response.statusCode,
          );
          return response;
        } on TransportException catch (error) {
          if (!error.retryable || attempt >= retryPolicy.maxAttempts) {
            _logNetwork(
              uri,
              request.method,
              watch.elapsedMilliseconds,
              attempts: attempts,
              statusCode: error.statusCode,
              error: error.message,
            );
            rethrow;
          }
          await _waitBeforeRetry(attempt, cancellation);
        }
      }
    } catch (error) {
      if (error is! TransportException) {
        _logNetwork(
          uri,
          request.method,
          watch.elapsedMilliseconds,
          attempts: attempts,
          error: error.toString(),
        );
      }
      rethrow;
    }
  }

  void _logNetwork(
    Uri uri,
    RequestMethod requestMethod,
    int elapsedMs, {
    required int attempts,
    int? bytes,
    int? statusCode,
    String? error,
  }) {
    if (!kDebugMode) return;
    final method = requestMethod.name.toUpperCase();
    final retry = attempts > 1 ? ' attempts=$attempts' : '';
    final status = statusCode == null ? '' : ' $statusCode';
    if (error != null) {
      debugPrint(
        '[load] network ${elapsedMs}ms $method $uri$status failed$retry',
      );
      return;
    }
    debugPrint(
      '[load] network ${elapsedMs}ms $method $uri$status ${bytes ?? 0}B$retry',
    );
  }

  Future<RawResponse> _sendOnce(
    Uri uri,
    ResolvedRequest request,
    CancellationScope cancellation,
    int attempt,
    MirrorRoute? route,
  ) async {
    cancellation.throwIfCancelled();
    final cancelToken = CancelToken();
    unawaited(
      cancellation.whenCancelled.then((reason) {
        if (!cancelToken.isCancelled) cancelToken.cancel(reason);
      }),
    );

    var data = switch (request.body) {
      NoResolvedRequestBody() => null,
      JsonResolvedRequestBody(:final value) => value,
      FormResolvedRequestBody(:final fields) => fields,
      TextResolvedRequestBody(:final value) => value,
    };
    var contentType = switch (request.body) {
      NoResolvedRequestBody() => null,
      JsonResolvedRequestBody() => Headers.jsonContentType,
      FormResolvedRequestBody() => Headers.formUrlEncodedContentType,
      TextResolvedRequestBody() => Headers.textPlainContentType,
    };
    var method = request.method.name.toUpperCase();
    final selected = mirrors?.snapshot(route) ?? const <String, String>{};
    final restrict = allowedHosts != null;
    Map<String, dynamic> headers = request.headers.map(
      (k, v) => MapEntry(k, expandMirrors(v, selected)),
    );

    try {
      for (var redirect = 0; ; redirect++) {
        if (restrict) ensureActiveRequestHost(uri, allowedHosts!);
        final response = await dio.request<List<int>>(
          uri.toString(),
          data: data,
          options: Options(
            method: method,
            headers: headers,
            contentType: contentType,
            responseType: ResponseType.bytes,
            validateStatus: (_) => true,
            followRedirects: restrict ? false : null,
            extra: {
              ..._cacheOptions(request).toExtra(),
              if (route != null) mirrorSnapshotKey: {route.id: route.origin},
              processorAttemptKey: attempt,
              processorEndpointKey: request.endpointId,
              processorSourceKey: request.source,
              if (request.processorContext != null)
                processorRequestContextKey: request.processorContext,
            },
          ),
          cancelToken: cancelToken,
        );
        cancellation.throwIfCancelled();
        final statusCode = response.statusCode ?? 0;
        if (restrict &&
            _followRedirect(response.requestOptions.method, statusCode)) {
          if (redirect >= 10) {
            throw TransportException(
              message: 'Too many redirects for $uri',
              retryable: false,
            );
          }
          final location = response.headers.value('location');
          if (location == null || location.trim().isEmpty) {
            throw TransportException(
              message: 'Redirect without location for $uri',
              statusCode: statusCode,
              retryable: false,
            );
          }
          final actual = response.requestOptions;
          final nextUri = response.realUri.resolve(location);
          final sameOrigin = actual.uri.origin == nextUri.origin;
          method = actual.method;
          data = actual.data;
          headers = sameOrigin
              ? Map<String, dynamic>.from(actual.headers)
              : <String, dynamic>{};
          uri = nextUri;
          if (statusCode == 303) {
            method = 'GET';
            data = null;
            contentType = null;
            headers.removeWhere(
              (k, _) => const {
                'content-type',
                'content-length',
                'content-encoding',
              }.contains(k.toLowerCase()),
            );
          }
          continue;
        }
        if (route != null &&
            response.extra[extraFromNetworkKey] != false &&
            response.realUri.origin == route.origin) {
          if (statusCode >= 200 && statusCode < 300) {
            mirrors!.report(route, success: true);
          } else if (mirrorFailureCodes.contains(statusCode) &&
              _canRetry(request, response.requestOptions)) {
            mirrors!.report(route, success: false);
          }
        }
        if (statusCode < 200 || statusCode >= 300) {
          throw TransportException(
            message: 'HTTP $statusCode for $uri',
            statusCode: statusCode,
            retryable:
                _canRetry(request, response.requestOptions) &&
                (route != null
                    ? response.realUri.origin == route.origin &&
                          mirrorFailureCodes.contains(statusCode)
                    : (statusCode == 429 || statusCode >= 500)),
          );
        }
        return RawResponse(
          statusCode: statusCode,
          body: Uint8List.fromList(response.data ?? const []),
          headers: response.headers.map,
        );
      }
    } on DioException catch (error) {
      if (cancellation.isCancelled || error.type == DioExceptionType.cancel) {
        throw CancellationException(cancellation.reason);
      }
      final retryable =
          _canRetry(request, error.requestOptions) &&
          (route == null
              ? _isRetryable(error)
              : error.requestOptions.uri.origin == route.origin &&
                    mirrorNetworkFailure(error));
      if (route != null && retryable) {
        mirrors!.report(route, success: false);
      }
      throw TransportException(
        message: error.message ?? 'Network request failed',
        retryable: retryable,
        statusCode: error.response?.statusCode,
        cause: error,
      );
    }
  }

  bool _canRetry(ResolvedRequest request, RequestOptions actual) =>
      request.canRetryAutomatically &&
      const {
        'GET',
        'HEAD',
        'PUT',
        'DELETE',
        'OPTIONS',
      }.contains(actual.method.toUpperCase());

  Future<void> _waitBeforeRetry(
    int failedAttempt,
    CancellationScope cancellation,
  ) async {
    cancellation.throwIfCancelled();
    await Future.any<void>([
      Future<void>.delayed(retryPolicy.delayFor(failedAttempt)),
      cancellation.whenCancelled.then<void>((reason) {
        throw CancellationException(reason);
      }),
    ]);
    cancellation.throwIfCancelled();
  }

  CacheOptions _cacheOptions(ResolvedRequest request) {
    final policy = switch ((request.cachePolicy, request.cacheDirective)) {
      (EndpointCachePolicy.noCache, _) => CachePolicy.noCache,
      (_, CacheDirective.refresh) => CachePolicy.refreshForceCache,
      (EndpointCachePolicy.cacheFirst, _) => CachePolicy.forceCache,
      (EndpointCachePolicy.networkFirst, _) => CachePolicy.request,
    };
    return cacheOptions.copyWith(policy: policy);
  }

  bool _followRedirect(String method, int statusCode) {
    const redirectCodes = {301, 302, 303, 307, 308};
    if (!redirectCodes.contains(statusCode)) return false;
    if (statusCode == 303) return true;
    return method == 'GET' || method == 'HEAD';
  }

  bool _isRetryable(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout ||
      DioExceptionType.connectionError ||
      DioExceptionType.unknown => true,
      DioExceptionType.badResponse =>
        error.response?.statusCode == 429 ||
            (error.response?.statusCode ?? 0) >= 500,
      DioExceptionType.cancel || DioExceptionType.badCertificate => false,
    };
  }
}

/// 自动重试次数和退避间隔策略。
final class TransportRetryPolicy {
  const TransportRetryPolicy({
    this.maxAttempts = 3,
    this.baseDelay = const Duration(milliseconds: 250),
  }) : assert(maxAttempts > 0);

  final int maxAttempts;
  final Duration baseDelay;

  /// 返回第 [failedAttempt] 次失败后的等待时间。
  Duration delayFor(int failedAttempt) =>
      Duration(microseconds: baseDelay.inMicroseconds * failedAttempt);
}

/// 将站点运行时及 Dio 异常映射为统一加载失败。
final class SiteRuntimeFailureMapper implements LoadFailureMapper {
  const SiteRuntimeFailureMapper();

  @override
  LoadFailure map(Object error, StackTrace stackTrace) {
    return switch (error) {
      CancellationException() => LoadFailure(
        kind: LoadFailureKind.cancelled,
        error: error,
        stackTrace: stackTrace,
        retryable: false,
      ),
      TransportException(:final statusCode, :final retryable) => LoadFailure(
        kind: statusCode == null
            ? LoadFailureKind.network
            : LoadFailureKind.http,
        error: error,
        stackTrace: stackTrace,
        retryable: retryable,
      ),
      ImageTransformException() => LoadFailure(
        kind: LoadFailureKind.parsing,
        error: error,
        stackTrace: stackTrace,
        retryable: true,
      ),
      ParserUnavailableException() => LoadFailure(
        kind: LoadFailureKind.parsing,
        error: error,
        stackTrace: stackTrace,
        retryable: false,
      ),
      ParserException() => LoadFailure(
        kind: LoadFailureKind.parsing,
        error: error,
        stackTrace: stackTrace,
        retryable: false,
      ),
      PersistenceException() => LoadFailure(
        kind: LoadFailureKind.persistence,
        error: error,
        stackTrace: stackTrace,
        retryable: true,
      ),
      DioException(:final response) => LoadFailure(
        kind: response?.statusCode == null
            ? LoadFailureKind.network
            : LoadFailureKind.http,
        error: error,
        stackTrace: stackTrace,
        retryable: _isRetryableDioFailure(error),
      ),
      SiteCompileException() || SiteRuntimeException() => LoadFailure(
        kind: LoadFailureKind.configuration,
        error: error,
        stackTrace: stackTrace,
        retryable: false,
      ),
      _ => LoadFailure(
        kind: LoadFailureKind.unknown,
        error: error,
        stackTrace: stackTrace,
        retryable: true,
      ),
    };
  }
}

bool _isRetryableDioFailure(DioException error) {
  final statusCode = error.response?.statusCode;
  if (statusCode != null) return statusCode == 429 || statusCode >= 500;
  return switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout ||
    DioExceptionType.connectionError ||
    DioExceptionType.unknown => true,
    DioExceptionType.badResponse ||
    DioExceptionType.cancel ||
    DioExceptionType.badCertificate => false,
  };
}
