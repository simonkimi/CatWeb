import 'active_request_hosts.dart';
import 'mirror_rules.dart';
import 'request_resolver.dart';
import 'rule_version.dart';
import 'selector_sources.dart';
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
       baseUri = Uri.parse(definition.meta.baseUrl);

  final SiteDefinition definition;
  final Uri baseUri;
  late final Set<String> trustedHosts = Set.unmodifiable(
    activeRequestHosts(
      baseUri: baseUri,
      extraDomains: [
        ...definition.options.activeDomains,
        for (final group in definition.options.mirrorGroups) ...group.origins,
      ],
    ),
  );
  late final Map<String, String> defaultMirrors = {
    for (final group in definition.options.mirrorGroups)
      group.id.toLowerCase(): group.origins.first,
  };
  late final Map<String, ActionRule> actions = Map.unmodifiable({
    for (final action in definition.actions) action.id: action,
  });
  final Map<String, EndpointRule> endpoints;
  final Map<String, ParserRule> parsers;

  /// 根据 ID 返回 endpoint；不存在时抛出 [StateError]。
  EndpointRule endpoint(String id) =>
      endpoints[id] ?? (throw StateError('Endpoint not found: $id'));

  /// 根据 ID 返回 parser；不存在时抛出 [StateError]。
  ParserRule parser(String id) =>
      parsers[id] ?? (throw StateError('Parser not found: $id'));
}

bool validActionVariable(String value) =>
    value.isEmpty ||
    RegExp(
      r'^(?:(?:js|extra|parent|default):)?[a-zA-Z_][\w.-]*$',
      caseSensitive: false,
    ).hasMatch(value);

/// 当前 schema 站点规则编译器。
///
/// 编译在站点启用前一次性校验 schema 版本、ID、引用、模板、请求结构和分页配置。
/// 仅接受当前 schema。
final class SiteCompiler {
  const SiteCompiler();

  /// 从未经信任的 JSON object 解码并编译站点定义。
  CompiledSite compileJson(JsonMap json) {
    try {
      if (json['schemaVersion'] != SiteDefinition.currentSchemaVersion) {
        throw SiteCompileException([
          'Unsupported schemaVersion ${json['schemaVersion']}; expected ${SiteDefinition.currentSchemaVersion}',
        ]);
      }
      if (json['options'] is Map &&
          (json['options'] as Map).containsKey('headerScript')) {
        throw SiteCompileException([
          'headerScript has been removed. Use requestProcessor.',
        ]);
      }
      return compile(SiteDefinition.fromJson(json));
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
    definition = compileMirrors(definition, errors);
    for (final entry in {
      'requestProcessor': definition.options.requestProcessor,
      'responseProcessor': definition.options.responseProcessor,
    }.entries) {
      if (entry.value.enabled &&
          (entry.value.script.trim().isEmpty || entry.value.targets.isEmpty)) {
        errors.add('${entry.key} requires a script and targets');
      }
    }

    if (definition.schemaVersion != SiteDefinition.currentSchemaVersion) {
      errors.add(
        'Unsupported schemaVersion ${definition.schemaVersion}; '
        'expected ${SiteDefinition.currentSchemaVersion}',
      );
    }
    final meta = definition.meta;
    if (RuleVersion.tryParse(meta.version) == null) {
      errors.add('版本号必须为 x.y.z 格式或留空');
    }
    if (meta.id.trim().isEmpty) errors.add('Site id is required');
    if (meta.name.trim().isEmpty) errors.add('Site name is required');
    final baseUri = Uri.tryParse(meta.baseUrl);
    if (baseUri == null ||
        !baseUri.hasScheme ||
        (baseUri.scheme != 'http' && baseUri.scheme != 'https')) {
      errors.add('baseUrl must be an absolute HTTP(S) URL');
    }
    final options = definition.options;
    if (options.cacheMode == SiteCacheMode.days && options.cacheDays < 1) {
      errors.add('cacheDays must be a positive integer when cacheMode is days');
    }
    for (final domain in options.activeDomains) {
      if (normalizeActiveDomain(domain) == null) {
        errors.add(
          'activeDomains entry must be a host or HTTP(S) URL: $domain',
        );
      }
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

    final transformerIds = <String>{};
    for (final rule in definition.imageTransformers) {
      if (rule.id.trim().isEmpty ||
          rule.name.trim().isEmpty ||
          rule.script.trim().isEmpty) {
        errors.add('Image transformer requires id, name and script');
      } else if (!transformerIds.add(rule.id)) {
        errors.add('Duplicate image transformer: ${rule.id}');
      }
    }
    for (final parser in definition.parsers) {
      final config = parser.config;
      final fields = switch (parser.kind) {
        EndpointKind.list => const {'preview'},
        EndpointKind.gallery => const {
          'cover',
          'thumbnail',
          'group',
          'comment.avatar',
        },
        EndpointKind.reader => const {
          'image',
          'largerImage',
          'rawImage',
          'comment.avatar',
        },
        EndpointKind.autocomplete => const <String>{},
      };
      for (final entry in config.imageTransforms.entries) {
        if (!fields.contains(entry.key) ||
            !transformerIds.contains(entry.value)) {
          errors.add(
            'Parser ${parser.id}: invalid image transform ${entry.key} → ${entry.value}',
          );
        }
      }
      final extraIds = <String>{};
      for (final extra in config.extras) {
        if (!RegExp(r'^[a-zA-Z_][\w.-]*$').hasMatch(extra.id)) {
          errors.add(
            'Parser ${parser.id} has an invalid extra ID: ${extra.id}',
          );
        } else if (!extraIds.add(extra.id.toLowerCase())) {
          errors.add(
            'Parser ${parser.id} has a duplicate extra ID: ${extra.id}',
          );
        }
      }
      final rules = <String, SelectorRule>{
        ...config.selectors,
        for (var i = 0; i < config.extras.length; i++)
          'extras[$i]': config.extras[i].selector,
      };
      for (final entry in rules.entries) {
        if ({
              ParserSelectorKey.parentData,
              ParserSelectorKey.thumbnailParentData,
              ParserSelectorKey.groupParentData,
            }.contains(entry.key) &&
            (entry.value.function != SelectorFunctionType.text ||
                entry.value.parameter.isNotEmpty ||
                entry.value.regex.isNotEmpty ||
                entry.value.replace.isNotEmpty ||
                entry.value.defaultValue.isNotEmpty ||
                entry.value.script is! OutputSelectorScript)) {
          errors.add(
            'Parser ${parser.id} ${entry.key}: parent data only accepts a node query',
          );
        }
      }
    }

    final actionIds = <String>{};
    for (final action in definition.actions) {
      if (action.id.trim().isEmpty ||
          action.id != action.id.trim() ||
          !actionIds.add(action.id)) {
        errors.add('动作 ID 为空、含首尾空格或重复：${action.id}');
      }
      if (action.title.trim().isEmpty || action.script.trim().isEmpty) {
        errors.add('动作 ${action.id} 缺少标题或脚本');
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
      final bindings = <(ActionTrigger, String)>{};
      for (final binding in endpoint.actionBindings) {
        final trigger = binding.trigger;
        final label = '页面 ${endpoint.id} 动作 ${binding.actionId}';
        if (!actionIds.contains(binding.actionId)) errors.add('$label 不存在');
        if (trigger.kind != endpoint.kind) errors.add('$label 位置不适用');
        if (!bindings.add((trigger, trigger.single ? '' : binding.actionId))) {
          errors.add('$label 重复绑定');
        }
        if (!validActionVariable(binding.selectedVariable)) {
          errors.add('$label 选中变量无效');
        }
      }
      switch (endpoint.source) {
        case FetchEndpointSource(
          :final main,
          :final additional,
          :final parserId,
        ):
          final names = {'main'};
          for (final entry in additional.entries) {
            final name = entry.key;
            if (!sourceNamePattern.hasMatch(name) ||
                !names.add(name.toLowerCase())) {
              errors.add(
                'Endpoint ${endpoint.id}: invalid or duplicate source $name',
              );
            }
            final label = '${endpoint.id} source $name';
            if (entry.value.request.url.trim().isEmpty) {
              errors.add('Endpoint $label has an empty request URL');
            }
            _validateRequest(label, entry.value.request, errors);
          }
          final request = main.request;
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
        case DirectImageEndpointSource():
          if (endpoint.kind != EndpointKind.reader) {
            errors.add(
              'Endpoint ${endpoint.id}: directImage requires a reader',
            );
          }
        case ParentEndpointSource(:final parserId):
          final parser = parsers[parserId];
          if (parser == null || parser.kind != endpoint.kind) {
            errors.add('Endpoint ${endpoint.id} requires a matching parser');
          }
        case ScriptEndpointSource(:final source):
          if (source.trim().isEmpty) {
            errors.add('Endpoint ${endpoint.id} has an empty script');
          }
      }
      if (endpoint.source is ParentEndpointSource &&
          endpoint.pagination is! NoPaginationRule) {
        errors.add(
          'Endpoint ${endpoint.id} parent source requires no pagination',
        );
      }
      final ratio = endpoint.defaultAspectRatio;
      if (ratio != null && (!ratio.isFinite || ratio <= 0)) {
        errors.add(
          'Endpoint ${endpoint.id} defaultAspectRatio must be finite and positive',
        );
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
            {EndpointKind.gallery, EndpointKind.reader},
            'item link must target a gallery or reader',
            errors,
          );
          _requireLink(
            endpoint.id,
            endpoints,
            autocomplete,
            {EndpointKind.autocomplete},
            'autocomplete link must target autocomplete',
            errors,
          );
        case GalleryEndpointConfig(:final reader, :final group):
          _requireLink(
            endpoint.id,
            endpoints,
            reader,
            {EndpointKind.reader},
            'reader link must target a reader',
            errors,
          );
          if (group == null) break;
          _requireLink(
            endpoint.id,
            endpoints,
            group,
            {EndpointKind.gallery},
            'group link must target a gallery',
            errors,
          );
          if (endpoints[group]?.config case GalleryEndpointConfig(
            reader: final innerReader,
            group: final innerGroup,
          )) {
            if (innerGroup != null) {
              errors.add(
                'Endpoint ${endpoint.id} group target cannot contain another group',
              );
            }
            if (innerReader == null || innerReader.trim().isEmpty) {
              errors.add(
                'Endpoint ${endpoint.id} group target must configure a reader',
              );
            }
          }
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
      case FixedPaginationRule(:final variable, :final step) ||
          VariablePaginationRule(:final variable, :final step):
        if (variable.trim().isEmpty) {
          errors.add('Endpoint ${endpoint.id} page variable is required');
        }
        if (step <= 0) {
          errors.add('Endpoint ${endpoint.id} page step must be positive');
        }
      case ContinuationPaginationRule(:final target, :final variable):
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
    }
  }

  void _requireLink(
    String endpointId,
    Map<String, EndpointRule> endpoints,
    String? target,
    Set<EndpointKind> expected,
    String message,
    List<String> errors,
  ) {
    if (target == null) return;
    final linked = endpoints[target];
    if (linked == null) {
      errors.add('Endpoint $endpointId links to missing endpoint $target');
      return;
    }
    if (!expected.contains(linked.kind)) {
      errors.add('Endpoint $endpointId $message');
    }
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
        entry.value is String
            ? (entry.value as String).replaceAll(mirrorToken, '')
            : entry.value,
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
