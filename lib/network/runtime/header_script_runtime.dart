import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_variable_store.dart';
import 'package:catweb/data/site_runtime/site_executor.dart'
    show parserUsesLightTheme;
import 'package:catweb/src/rust/api/dictionary.dart' as dictionary;
import 'package:catweb/src/rust/api/parser.dart' as native;
import 'package:catweb/src/rust/models/runtime.dart' as model;
import 'package:dio/dio.dart';

typedef HeaderScriptRunner = Future<Map<String, String>> Function(
  RequestOptions request,
);
typedef WithHeaderDictionary = Future<model.HeaderScriptOutput> Function(
  Future<model.HeaderScriptOutput> Function(dictionary.Dictionary? dictionary)
  action,
);

/// Bridges request-local variables and the shared site store to the Rust host.
final class SiteHeaderScriptRuntime {
  const SiteHeaderScriptRuntime({
    required this.options,
    this.variables,
    this.isDark = parserUsesLightTheme,
    this.readCookies,
    this.allowedDomain = '',
    this.withDictionary,
    this.lifetime,
  });

  final SiteOptions options;
  final SiteVariableStore? variables;
  final bool Function() isDark;
  final Future<List<ParserFetchCookie>> Function()? readCookies;
  final String allowedDomain;
  final WithHeaderDictionary? withDictionary;
  final CancellationScope? lifetime;

  Future<Map<String, String>> run(RequestOptions request) async {
    final cancellation = CancellationScope.linked([?lifetime]);
    try {
      if (request.cancelToken?.isCancelled ?? false) cancellation.cancel();
      request.cancelToken?.whenCancel.then((_) => cancellation.cancel());
      cancellation.throwIfCancelled();
      final operation =
          request.extra[headerRequestContextKey] as HeaderRequestContext?;
      final snapshot = operation == null ? await variables?.snapshot() : null;
      final runtime =
          operation?.runtime ??
          ParserRuntimeContext(
            global: snapshot?.global ?? const {},
            scope: snapshot?.scope ?? const {},
            dark: isDark(),
          );
      final cookies = await readCookies?.call() ?? const <ParserFetchCookie>[];
      cancellation.throwIfCancelled();
      Future<model.HeaderScriptOutput> execute(
        dictionary.Dictionary? dictionary,
      ) => native.runHeaderScript(
        source: options.headerScript,
        url: request.uri.toString(),
        runtime: toNativeRuntime(runtime),
        dictionary: dictionary,
        fetch: model.ParserFetchContext(
          pageUrl: request.uri.toString(),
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
      cancellation.throwIfCancelled();
      final patch = fromNativeEnvironment(output.environment);
      if (operation != null) {
        await operation.commit(patch);
      } else {
        await variables?.commit(patch, cancellation);
      }
      cancellation.throwIfCancelled();
      return output.headers;
    } finally {
      cancellation.unlink();
    }
  }
}
