import 'request_resolver.dart';
import 'site_definition.dart';

/// 站点定义未通过启用前校验。
final class SiteCompileException implements Exception {
  SiteCompileException(Iterable<String> errors)
    : errors = List<String>.unmodifiable(errors);

  final List<String> errors;

  @override
  String toString() => 'Invalid site definition:\n${errors.join('\n')}';
}

/// 已完成引用解析和约束校验的站点定义。
///
/// endpoint 与 parser 通过 ID 索引，运行期不再扫描声明列表。
final class CompiledSite {
  CompiledSite({
    required this.definition,
    required Map<String, EndpointRule> endpoints,
    required Map<String, ParserRule> parsers,
  }) : endpoints = Map<String, EndpointRule>.unmodifiable(endpoints),
       parsers = Map<String, ParserRule>.unmodifiable(parsers),
       baseUri = Uri.parse(definition.baseUrl);

  final SiteDefinition definition;
  final Uri baseUri;
  final Map<String, EndpointRule> endpoints;
  final Map<String, ParserRule> parsers;

  /// 根据 ID 返回 endpoint；不存在时抛出 [StateError]。
  EndpointRule endpoint(String id) =>
      endpoints[id] ?? (throw StateError('Endpoint not found: $id'));

  /// 根据 ID 返回 parser；不存在时抛出 [StateError]。
  ParserRule parser(String id) =>
      parsers[id] ?? (throw StateError('Parser not found: $id'));
}

/// schema v4 站点规则编译器。
///
/// 编译在站点启用前一次性校验 schema 版本、ID、引用、模板、请求结构和分页配置。
/// schema v3 在解码前把平铺的 request、parserId、cachePolicy 收成 `source.fetch`。
final class SiteCompiler {
  const SiteCompiler();

  /// 从未经信任的 JSON object 解码并编译站点定义。
  CompiledSite compileJson(JsonMap json) {
    final migrated = _migrate(json);
    try {
      return compile(SiteDefinition.fromJson(migrated));
    } on SiteCompileException {
      rethrow;
    } on FormatException catch (error) {
      throw SiteCompileException([error.message]);
    } on ArgumentError catch (error) {
      throw SiteCompileException([
        error.message?.toString() ?? error.toString(),
      ]);
    } catch (error) {
      throw SiteCompileException(['Invalid schema value: $error']);
    }
  }

  /// 校验并编译已经构造的 [definition]。
  CompiledSite compile(SiteDefinition definition) {
    final errors = <String>[];
    if (definition.schemaVersion != SiteDefinition.currentSchemaVersion) {
      errors.add(
        'Unsupported schemaVersion ${definition.schemaVersion}; '
        'expected ${SiteDefinition.currentSchemaVersion}',
      );
    }
    if (definition.id.trim().isEmpty) errors.add('Site id is required');
    if (definition.name.trim().isEmpty) errors.add('Site name is required');
    final baseUri = Uri.tryParse(definition.baseUrl);
    if (baseUri == null ||
        !baseUri.hasScheme ||
        (baseUri.scheme != 'http' && baseUri.scheme != 'https')) {
      errors.add('baseUrl must be an absolute HTTP(S) URL');
    }

    final parsers = <String, ParserRule>{};
    for (final parser in definition.parsers) {
      if (parser.id.trim().isEmpty) {
        errors.add('Parser id is required');
      } else if (parsers.containsKey(parser.id)) {
        errors.add('Duplicate parser id: ${parser.id}');
      } else {
        parsers[parser.id] = parser;
      }
    }

    final endpoints = <String, EndpointRule>{};
    for (final endpoint in definition.endpoints) {
      if (endpoint.id.trim().isEmpty) {
        errors.add('Endpoint id is required');
      } else if (endpoints.containsKey(endpoint.id)) {
        errors.add('Duplicate endpoint id: ${endpoint.id}');
      } else {
        endpoints[endpoint.id] = endpoint;
      }
      switch (endpoint.source) {
        case FetchEndpointSource(:final request, :final parserId):
          if (request.url.trim().isEmpty) {
            errors.add('Endpoint ${endpoint.id} has an empty request URL');
          }
          _validateRequest(endpoint.id, request, errors);
          final parser = parsers[parserId];
          if (parser == null) {
            errors.add(
              'Endpoint ${endpoint.id} references missing parser $parserId',
            );
          } else if (parser.kind != endpoint.kind) {
            errors.add(
              'Endpoint ${endpoint.id} and parser ${parser.id} have '
              'different kinds',
            );
          }
        case ScriptEndpointSource(:final source):
          if (source.trim().isEmpty) {
            errors.add('Endpoint ${endpoint.id} has an empty script');
          }
      }
      _validatePagination(endpoint, errors);
    }

    for (final endpoint in definition.endpoints) {
      switch (endpoint.config) {
        case ListEndpointConfig(:final item, :final autocomplete):
          _requireLink(
            endpoint.id,
            endpoints,
            item,
            EndpointKind.gallery,
            'item link must target a gallery',
            errors,
          );
          _requireLink(
            endpoint.id,
            endpoints,
            autocomplete,
            EndpointKind.autocomplete,
            'autocomplete link must target autocomplete',
            errors,
          );
        case GalleryEndpointConfig(:final reader):
          _requireLink(
            endpoint.id,
            endpoints,
            reader,
            EndpointKind.reader,
            'reader link must target a reader',
            errors,
          );
        case ReaderEndpointConfig() || AutocompleteEndpointConfig():
          break;
      }
    }

    if (errors.isNotEmpty) throw SiteCompileException(errors);
    return CompiledSite(
      definition: definition,
      endpoints: endpoints,
      parsers: parsers,
    );
  }

  void _validatePagination(EndpointRule endpoint, List<String> errors) {
    switch (endpoint.pagination) {
      case NoPaginationRule():
        break;
      case PageNumberPaginationRule(
        :final variable,
        :final step,
        :final pageSize,
      ):
        if (variable.trim().isEmpty) {
          errors.add('Endpoint ${endpoint.id} page variable is required');
        }
        if (step <= 0) {
          errors.add('Endpoint ${endpoint.id} page step must be positive');
        }
        if (pageSize <= 0) {
          errors.add('Endpoint ${endpoint.id} pageSize must be positive');
        }
      case ContinuationPaginationRule(
        :final target,
        :final variable,
        :final responseField,
      ):
        if (endpoint.source is ScriptEndpointSource &&
            target == ContinuationTarget.url) {
          errors.add(
            'Endpoint ${endpoint.id} script source cannot rewrite the request URL',
          );
        }
        if (target == ContinuationTarget.variable &&
            (variable == null || variable.trim().isEmpty)) {
          errors.add(
            'Endpoint ${endpoint.id} continuation variable is required',
          );
        }
        if (responseField.trim().isEmpty) {
          errors.add(
            'Endpoint ${endpoint.id} continuation responseField is required',
          );
        }
    }
  }

  void _requireLink(
    String endpointId,
    Map<String, EndpointRule> endpoints,
    String? target,
    EndpointKind expected,
    String message,
    List<String> errors,
  ) {
    if (target == null) return;
    final linked = endpoints[target];
    if (linked == null) {
      errors.add('Endpoint $endpointId links to missing endpoint $target');
      return;
    }
    if (linked.kind != expected) {
      errors.add('Endpoint $endpointId $message');
    }
  }

  JsonMap _migrate(JsonMap json) {
    final schemaVersion = json['schemaVersion'];
    if (schemaVersion == SiteDefinition.currentSchemaVersion) return json;
    if (schemaVersion != 3) {
      throw SiteCompileException([
        'Unsupported schemaVersion $schemaVersion; '
            'expected ${SiteDefinition.currentSchemaVersion}',
      ]);
    }
    final endpoints = json['endpoints'];
    return {
      ...json,
      'schemaVersion': SiteDefinition.currentSchemaVersion,
      'endpoints': endpoints is List
          ? [for (final endpoint in endpoints) _migrateV3Endpoint(endpoint)]
          : endpoints,
    };
  }

  Object? _migrateV3Endpoint(Object? endpoint) {
    if (endpoint is! Map) return endpoint;
    final map = endpoint.map((key, value) => MapEntry(key.toString(), value));
    if (map.containsKey('source')) return map;
    return {
      for (final entry in map.entries)
        if (entry.key != 'request' &&
            entry.key != 'parserId' &&
            entry.key != 'cachePolicy')
          entry.key: entry.value,
      'source': {
        'type': 'fetch',
        'request': map['request'],
        'parserId': map['parserId'],
        if (map['cachePolicy'] != null) 'cachePolicy': map['cachePolicy'],
      },
    };
  }

  void _validateRequest(
    String endpointId,
    RequestRule request,
    List<String> errors,
  ) {
    if (_hasMalformedTemplate(request.url)) {
      errors.add('Endpoint $endpointId has an invalid URL template');
    }
    for (final entry in request.query.entries) {
      if (entry.key.trim().isEmpty) {
        errors.add('Endpoint $endpointId has an empty query key');
      }
      _validateTemplateValue(
        entry.value,
        'query.${entry.key}',
        endpointId,
        errors,
      );
      if (entry.value is Map<Object?, Object?>) {
        errors.add(
          'Endpoint $endpointId query.${entry.key} must be a scalar or list',
        );
      }
    }
    for (final entry in request.headers.entries) {
      if (entry.key.trim().isEmpty) {
        errors.add('Endpoint $endpointId has an empty header name');
      }
      _validateTemplateValue(
        entry.value,
        'headers.${entry.key}',
        endpointId,
        errors,
      );
      if (entry.value is List<Object?> ||
          entry.value is Map<Object?, Object?>) {
        errors.add(
          'Endpoint $endpointId headers.${entry.key} must be a scalar',
        );
      }
    }
    switch (request.body) {
      case NoRequestBodyRule():
        break;
      case JsonRequestBodyRule(:final value):
        _validateTemplateValue(value, 'body.value', endpointId, errors);
      case FormRequestBodyRule(:final fields):
        for (final entry in fields.entries) {
          _validateTemplateValue(
            entry.value,
            'body.fields.${entry.key}',
            endpointId,
            errors,
          );
          if (entry.value is List<Object?> ||
              entry.value is Map<Object?, Object?>) {
            errors.add(
              'Endpoint $endpointId form field ${entry.key} must be a scalar',
            );
          }
        }
      case TextRequestBodyRule(:final value):
        if (_hasMalformedTemplate(value)) {
          errors.add('Endpoint $endpointId has an invalid body template');
        }
    }
  }

  void _validateTemplateValue(
    Object? value,
    String path,
    String endpointId,
    List<String> errors,
  ) {
    switch (value) {
      case String value when _hasMalformedTemplate(value):
        errors.add('Endpoint $endpointId has an invalid $path template');
      case List<Object?> values:
        for (var index = 0; index < values.length; index++) {
          _validateTemplateValue(
            values[index],
            '$path[$index]',
            endpointId,
            errors,
          );
        }
      case Map<Object?, Object?> values:
        for (final entry in values.entries) {
          _validateTemplateValue(
            entry.value,
            '$path.${entry.key}',
            endpointId,
            errors,
          );
        }
    }
  }

  bool _hasMalformedTemplate(String input) {
    final withoutValidTemplates = input.replaceAll(
      RequestResolver.templatePattern,
      '',
    );
    return withoutValidTemplates.contains(r'${');
  }
}
