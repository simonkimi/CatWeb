import 'runtime_contracts.dart';
import 'site_definition.dart';
import 'variable_values.dart';

/// 将 endpoint 请求规则和变量解析为结构化 HTTP 请求。
///
/// 模板写在 `${ }` 中。`${name!}` 必填；`${name}` 和 `${name??}` 为空时使用空串；
/// `${name??abc}` 为空时使用 `abc`；`${prefix?name}` 和 `${?name}` 为空时丢掉所在的
/// query、header 或 body 字段，在 URL 和纯文本中只移除该模板。非空时连同前缀输出。
/// 无前缀且整个字段只有一个模板时保留原始类型，嵌进普通字符串时转换为字符串。
/// `${parent:xxx}` 从单独传入的父 JSON 对象中按点号读取属性。变量名和属性名忽略大小写。
final class RequestResolver {
  const RequestResolver();

  /// 与 [SiteCompiler] 共用的合法模板。`??` 必须写在 `?` 前面。
  static final RegExp templatePattern = RegExp(
    r'\$\{(?:((?:(?:default|extra|parent|js|auto):)?[a-zA-Z_][\w.-]*)(?:(!)|\?\?([^}]*))?|([^{}]*)\?((?:(?:default|extra|parent|js|auto):)?[a-zA-Z_][\w.-]*))\}',
    caseSensitive: false,
  );

  /// Search can be referenced in URL, query, headers, any body, or a page script.
  static bool supportsSearch(EndpointRule endpoint) {
    bool usesSearch(Object? value) => switch (value) {
      String text =>
        templatePattern
            .allMatches(text)
            .any(
              (match) => [
                'search',
                'default:search',
                'auto:search',
              ].contains((match.group(1) ?? match.group(5))?.toLowerCase()),
            ),
      Map values => values.values.any(usesSearch),
      Iterable values => values.any(usesSearch),
      _ => false,
    };
    if (endpoint.config case ListEndpointConfig(autocomplete: final id?)
        when id.isNotEmpty) {
      return true;
    }
    return switch (endpoint.source) {
      FetchEndpointSource(:final main, :final additional) =>
        [main.request, ...additional.values.map((rule) => rule.request)].any(
          (request) =>
              usesSearch(request.url) ||
              usesSearch(request.query) ||
              usesSearch(request.headers) ||
              switch (request.body) {
                NoRequestBodyRule() => false,
                JsonRequestBodyRule(:final value) => usesSearch(value),
                FormRequestBodyRule(:final fields) => usesSearch(fields),
                TextRequestBodyRule(:final value) => usesSearch(value),
              },
        ),
      ParentEndpointSource() || DirectImageEndpointSource() => false,
      ScriptEndpointSource(:final source) => RegExp(
        r"""\$var\s*\.\s*(?:get|has)\s*\(\s*['"]search['"]\s*,\s*['"](?:default|auto)['"]""",
        caseSensitive: false,
      ).hasMatch(source),
    };
  }

  /// 替换展示文案中的模板，空的可选模板只移除自身。
  String resolveText(
    String input,
    Map<String, Object?> variables, {
    Map<String, Object?> parent = const {},
    Map<String, Object?> environment = const {},
  }) {
    return _resolveText(
      input,
      _TemplateVariables(variables, parent, environment),
      location: _TemplateLocation.textBody,
    );
  }

  /// 解析一次请求。
  ///
  /// [overrideUri] 用于 continuation URL；[cacheDirective] 用于刷新时覆盖默认缓存策略。
  ResolvedRequest resolve({
    required Uri baseUri,
    required String endpointId,
    required String source,
    required RequestRule request,
    required EndpointCachePolicy cachePolicy,
    required Map<String, Object?> variables,
    Map<String, Object?> parent = const {},
    Map<String, Object?> environment = const {},
    Map<String, String> mirrors = const {},
    Uri? overrideUri,
    CacheDirective cacheDirective = CacheDirective.normal,
    ProcessorRequestContext? processorContext,
  }) {
    final templateVariables = _TemplateVariables(
      variables,
      parent,
      environment,
    );
    final input =
        overrideUri ??
        Uri.parse(
          _resolveText(
            request.url,
            templateVariables,
            location: _TemplateLocation.url,
          ),
        );
    final group = input.hasAuthority || input.hasScheme
        ? null
        : request.mirrorGroup?.toLowerCase();
    final base = group == null
        ? baseUri
        : Uri.parse(
            mirrors[group] ?? (throw SiteRuntimeException('未知镜像组 $group')),
          );
    final resolvedUrl = base.resolveUri(input);
    final query = <String, List<String>>{
      for (final entry in resolvedUrl.queryParametersAll.entries)
        entry.key: List<String>.of(entry.value),
    };
    for (final entry in request.query.entries) {
      final value = _resolveValue(entry.value, templateVariables);
      if (value == null || identical(value, _omitted)) {
        query.remove(entry.key);
      } else if (value is Iterable<Object?>) {
        query[entry.key] = value.map((item) => item.toString()).toList();
      } else {
        query[entry.key] = [value.toString()];
      }
    }

    final headers = <String, String>{};
    for (final entry in request.headers.entries) {
      final value = _resolveValue(entry.value, templateVariables);
      if (value != null && !identical(value, _omitted)) {
        headers[entry.key] = value.toString();
      }
    }

    final encodedQuery = _encodeQuery(query);
    return ResolvedRequest(
      mirrorGroup: group,
      method: request.method,
      // Uri.replace(query: null) 会保留旧 query，传空串又会保留 `?`。
      uri: Uri(
        scheme: resolvedUrl.scheme,
        userInfo: resolvedUrl.userInfo,
        host: resolvedUrl.host,
        port: resolvedUrl.hasPort ? resolvedUrl.port : null,
        path: resolvedUrl.path,
        query: encodedQuery,
        fragment: resolvedUrl.hasFragment ? resolvedUrl.fragment : null,
      ),
      headers: headers,
      body: _resolveBody(request.body, templateVariables),
      cachePolicy: cachePolicy,
      cacheDirective: cacheDirective,
      canRetryAutomatically: request.canRetryAutomatically,
      processorContext: processorContext,
      endpointId: endpointId,
      source: source,
    );
  }

  /// 空字符串也要保留 `=`。`Uri.queryParameters` 会把 `key=` 编成 `key`。
  static String? _encodeQuery(Map<String, List<String>> query) {
    if (query.isEmpty) return null;
    final buffer = StringBuffer();
    var first = true;
    for (final entry in query.entries) {
      final key = Uri.encodeQueryComponent(entry.key);
      for (final value in entry.value) {
        if (!first) buffer.write('&');
        first = false;
        buffer
          ..write(key)
          ..write('=')
          ..write(Uri.encodeQueryComponent(value));
      }
    }
    final encoded = buffer.toString();
    return encoded.isEmpty ? null : encoded;
  }

  ResolvedRequestBody _resolveBody(
    RequestBodyRule body,
    _TemplateVariables variables,
  ) {
    return switch (body) {
      NoRequestBodyRule() => const ResolvedRequestBody.none(),
      JsonRequestBodyRule(:final value) => ResolvedRequestBody.json(
        _resolveValue(value, variables, location: _TemplateLocation.textBody),
      ),
      FormRequestBodyRule(:final fields) => ResolvedRequestBody.form(
        _resolveFields(fields, variables),
      ),
      TextRequestBodyRule(:final value) => ResolvedRequestBody.text(
        _resolveText(value, variables, location: _TemplateLocation.textBody),
      ),
    };
  }

  Map<String, Object?> _resolveFields(
    Map<String, Object?> fields,
    _TemplateVariables variables,
  ) {
    final resolved = <String, Object?>{};
    for (final entry in fields.entries) {
      final value = _resolveValue(entry.value, variables);
      if (identical(value, _omitted)) continue;
      resolved[entry.key] = value;
    }
    return resolved;
  }

  Object? _resolveValue(
    Object? value,
    _TemplateVariables variables, {
    _TemplateLocation location = _TemplateLocation.field,
  }) {
    return switch (value) {
      String string => _resolveTemplateValue(
        string,
        variables,
        location: location,
      ),
      List<Object?> list => [
        for (final item in list)
          if (_resolveValue(item, variables) case final resolved
              when !identical(resolved, _omitted))
            resolved,
      ],
      Map<Object?, Object?> map => _resolveFields(
        map.map((key, item) => MapEntry(key.toString(), item)),
        variables,
      ),
      _ => value,
    };
  }

  Object? _resolveTemplateValue(
    String input,
    _TemplateVariables variables, {
    required _TemplateLocation location,
  }) {
    final matches = templatePattern.allMatches(input).toList(growable: false);
    if (matches.isEmpty) return input;

    final placeholders = [
      for (final match in matches) _Placeholder.fromMatch(match),
    ];
    final resolved = [
      for (final placeholder in placeholders)
        _readPlaceholder(placeholder, variables),
    ];
    if (resolved.any((value) => identical(value, _omitted))) {
      if (location == _TemplateLocation.field) return _omitted;
      for (var index = 0; index < resolved.length; index++) {
        if (identical(resolved[index], _omitted)) resolved[index] = '';
      }
    }
    if (matches.length == 1 && matches.single.group(0) == input) {
      return resolved.single;
    }

    final buffer = StringBuffer();
    var start = 0;
    for (var index = 0; index < matches.length; index++) {
      buffer
        ..write(input.substring(start, matches[index].start))
        ..write(resolved[index]);
      start = matches[index].end;
    }
    buffer.write(input.substring(start));
    return buffer.toString();
  }

  String _resolveText(
    String input,
    _TemplateVariables variables, {
    required _TemplateLocation location,
  }) {
    final resolved = _resolveTemplateValue(
      input,
      variables,
      location: location,
    );
    return resolved.toString();
  }

  Object? _readPlaceholder(
    _Placeholder placeholder,
    _TemplateVariables variables,
  ) {
    final value = variables.read(placeholder.name);
    final empty = value == null || (value is String && value.isEmpty);
    return switch (placeholder.mode) {
      _TemplateMode.required when value == null => throw SiteRuntimeException(
        'Missing request variable: ${placeholder.name}',
      ),
      _TemplateMode.required => value,
      _TemplateMode.omit when empty => _omitted,
      _TemplateMode.omit when placeholder.prefix.isNotEmpty =>
        '${placeholder.prefix}$value',
      _TemplateMode.omit => value,
      _TemplateMode.fallback when empty => placeholder.fallback,
      _TemplateMode.fallback => value,
    };
  }
}

enum _TemplateLocation { url, textBody, field }

enum _TemplateMode { required, fallback, omit }

final class _Placeholder {
  const _Placeholder(
    this.name,
    this.mode, {
    this.fallback = '',
    this.prefix = '',
  });

  factory _Placeholder.fromMatch(RegExpMatch match) {
    if (match.group(5) case final name?) {
      return _Placeholder(name, _TemplateMode.omit, prefix: match.group(4)!);
    }
    final name = match.group(1)!;
    if (match.group(2) != null) {
      return _Placeholder(name, _TemplateMode.required);
    }
    final fallback = match.group(3);
    if (fallback != null) {
      return _Placeholder(name, _TemplateMode.fallback, fallback: fallback);
    }
    return _Placeholder(name, _TemplateMode.fallback);
  }

  final String name;
  final _TemplateMode mode;
  final String fallback;
  final String prefix;
}

/// 父对象独立于标量环境变量；键名忽略大小写，同名键以后写入的值为准。
final class _TemplateVariables {
  const _TemplateVariables(this.values, this.parent, this.environment);

  final Map<String, Object?> values;
  final Map<String, Object?> parent;
  final Map<String, Object?> environment;

  Object? read(String name) => readVariable(
    name,
    defaults: values,
    parent: parent,
    environment: environment,
  ).value;
}

/// `?` 模板为空时的内部标记。调用方据此丢掉整项，不能写进最终请求。
const _omitted = Object();
