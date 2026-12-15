import 'dart:convert';
import 'dart:typed_data';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart'
    show parserUsesLightTheme;
import 'package:catweb/data/site_runtime/site_variable_store.dart';
import 'package:catweb/src/rust/api/dictionary.dart' as dictionary;
import 'package:catweb/src/rust/api/parser.dart' as native;
import 'package:catweb/src/rust/models/runtime.dart' as model;
import 'package:dio/dio.dart';

import 'mirror_router.dart';
import 'processor_request_metadata.dart';

typedef WithProcessorDictionary = Future<model.RequestProcessorOutput> Function(
  Future<model.RequestProcessorOutput> Function(dictionary.Dictionary?) action,
);

/// Runs Boa on FRB workers, keeping each attempt's request snapshot isolated.
final class SiteNetworkProcessorRuntime {
  const SiteNetworkProcessorRuntime({
    required this.options,
    this.variables,
    this.mirrors,
    this.isDark = parserUsesLightTheme,
    this.readCookies,
    this.allowedDomain = '',
    this.withDictionary,
    this.lifetime,
  });
  final SiteOptions options;
  final MirrorRouter? mirrors;
  final SiteVariableStore? variables;
  final bool Function() isDark;
  final Future<List<ParserFetchCookie>> Function()? readCookies;
  final String allowedDomain;
  final WithProcessorDictionary? withDictionary;
  final CancellationScope? lifetime;

  void check(RequestOptions request) {
    lifetime?.throwIfCancelled();
    if (request.cancelToken?.isCancelled ?? false) {
      throw CancellationException('Request cancelled');
    }
  }

  Future<model.ProcessorRequest> request(RequestOptions request) async {
    check(request);
    final target =
        request.extra[processorTargetKey] as ProcessorTarget? ??
        ProcessorTarget.document;
    final source = snapshot(request, target);
    if (!options.requestProcessor.applies(target) ||
        request.extra[processorRedirectKey] == true) {
      return source;
    }
    final cancellation = CancellationScope.linked([?lifetime]);
    request.cancelToken?.whenCancel.then((_) => cancellation.cancel());
    try {
      final operation =
          request.extra[processorRequestContextKey] as ProcessorRequestContext?;
      final store = operation == null ? await variables?.snapshot() : null;
      final runtime =
          operation?.runtime ??
          ParserRuntimeContext(
            global: store?.global ?? const {},
            scope: store?.scope ?? const {},
            dark: isDark(),
          );
      if (options.requestProcessor.script.contains(r'$mirror')) {
        await mirrors?.waitAll(cancellation);
      }
      final selected = request.extra[mirrorSnapshotKey] as Map<String, String>?;
      final snapshot = {...?mirrors?.snapshot(), ...?selected};
      final cookies = await readCookies?.call() ?? const <ParserFetchCookie>[];
      check(request);
      Future<model.RequestProcessorOutput> execute(
        dictionary.Dictionary? dictionary,
      ) => native.runRequestProcessor(
        source: options.requestProcessor.script,
        request: source,
        runtime: toNativeRuntime(runtime.withMirrors(snapshot)),
        dictionary: dictionary,
        fetch: model.ParserFetchContext(
          pageUrl: source.url,
          allowedDomain: allowedDomain,
          cookies: [
            for (final c in cookies)
              model.ParserCookie(
                name: c.name,
                value: c.value,
                domain: c.domain,
                path: c.path,
                secure: c.secure,
                hostOnly: c.hostOnly,
                expired: c.expired,
              ),
          ],
        ),
      );
      final output = await (withDictionary?.call(execute) ?? execute(null));
      check(request);
      final patch = fromNativeEnvironment(output.environment);
      if (operation != null) {
        await operation.commit(patch);
      } else {
        await variables?.commit(patch, cancellation);
      }
      check(request);
      return output.request;
    } finally {
      cancellation.unlink();
    }
  }

  Future<model.ProcessorResponse> response(
    RequestOptions request,
    model.ProcessorResponse response,
  ) async {
    check(request);
    final snapshot =
        request.extra[processorSnapshotKey] as model.ProcessorRequest;
    final output = await native.runResponseProcessor(
      source: options.responseProcessor.script,
      request: snapshot,
      response: response,
    );
    check(request);
    return output;
  }

  static model.ProcessorRequest snapshot(
    RequestOptions request,
    ProcessorTarget target,
  ) {
    final headers = {
      for (final entry in request.headers.entries)
        if (entry.value != null)
          entry.key.toLowerCase(): entry.value is Iterable
              ? (entry.value as Iterable).join(', ')
              : entry.value.toString(),
    };
    final data = request.data;
    final String type;
    final List<int> body;
    if (data == null) {
      type = 'none';
      body = const [];
    } else if (data is Uint8List || data is List<int>) {
      type = 'bytes';
      body = (data as List<int>);
    } else if (data is String) {
      type = request.contentType?.contains('x-www-form-urlencoded') == true
          ? 'form'
          : 'text';
      body = utf8.encode(data);
    } else if (data is Map &&
        request.contentType?.contains('x-www-form-urlencoded') == true) {
      type = 'form';
      body = utf8.encode(
        Transformer.urlEncodeMap(
          data.cast<String, dynamic>(),
          request.listFormat,
        ),
      );
    } else {
      type = 'json';
      body = utf8.encode(jsonEncode(data));
    }
    return model.ProcessorRequest(
      url: request.uri.toString(),
      method: request.method.toUpperCase(),
      headers: headers,
      body: Uint8List.fromList(body),
      bodyType: type,
      target: target.name,
      endpointId: request.extra[processorEndpointKey] as String?,
      source: request.extra[processorSourceKey] as String?,
      imageVariant: request.extra[processorVariantKey] as String?,
      contextJson: jsonEncode(request.extra[processorContextKey] ?? const {}),
      attempt: request.extra[processorAttemptKey] as int? ?? 1,
    );
  }
}
