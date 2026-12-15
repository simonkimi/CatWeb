// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'site_definition.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SiteMeta _$SiteMetaFromJson(Map<String, dynamic> json) => _SiteMeta(
  id: json['id'] as String? ?? '',
  name: json['name'] as String? ?? '',
  namespace: json['namespace'] as String? ?? '',
  baseUrl: json['baseUrl'] as String? ?? '',
  version: json['version'] as String? ?? '',
  description: json['description'] as String? ?? '',
  author: json['author'] as String? ?? '',
  supportUrl: json['supportUrl'] as String? ?? '',
);

Map<String, dynamic> _$SiteMetaToJson(_SiteMeta instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'namespace': instance.namespace,
  'baseUrl': instance.baseUrl,
  'version': instance.version,
  'description': instance.description,
  'author': instance.author,
  'supportUrl': instance.supportUrl,
};

_SiteUpdate _$SiteUpdateFromJson(Map<String, dynamic> json) => _SiteUpdate(
  downloadURL: json['downloadURL'] as String? ?? '',
  updateURL: json['updateURL'] as String? ?? '',
);

Map<String, dynamic> _$SiteUpdateToJson(_SiteUpdate instance) =>
    <String, dynamic>{
      'downloadURL': instance.downloadURL,
      'updateURL': instance.updateURL,
    };

_ImageTransformerRule _$ImageTransformerRuleFromJson(
  Map<String, dynamic> json,
) => _ImageTransformerRule(
  id: json['id'] as String,
  name: json['name'] as String,
  script: json['script'] as String,
);

Map<String, dynamic> _$ImageTransformerRuleToJson(
  _ImageTransformerRule instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'script': instance.script,
};

_SiteDefinition _$SiteDefinitionFromJson(Map<String, dynamic> json) =>
    _SiteDefinition(
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 0,
      meta: json['meta'] == null
          ? const SiteMeta()
          : SiteMeta.fromJson(json['meta'] as Map<String, dynamic>),
      update: json['update'] == null
          ? const SiteUpdate()
          : SiteUpdate.fromJson(json['update'] as Map<String, dynamic>),
      options: json['options'] == null
          ? const SiteOptions()
          : SiteOptions.fromJson(json['options'] as Map<String, dynamic>),
      imageTransformers:
          (json['imageTransformers'] as List<dynamic>?)
              ?.map(
                (e) => ImageTransformerRule.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <ImageTransformerRule>[],
      actions:
          (json['actions'] as List<dynamic>?)
              ?.map((e) => ActionRule.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ActionRule>[],
      parsers:
          (json['parsers'] as List<dynamic>?)
              ?.map((e) => ParserRule.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ParserRule>[],
      endpoints:
          (json['endpoints'] as List<dynamic>?)
              ?.map((e) => EndpointRule.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <EndpointRule>[],
    );

Map<String, dynamic> _$SiteDefinitionToJson(_SiteDefinition instance) =>
    <String, dynamic>{
      'schemaVersion': instance.schemaVersion,
      'meta': instance.meta.toJson(),
      'update': instance.update.toJson(),
      'options': instance.options.toJson(),
      'imageTransformers': instance.imageTransformers
          .map((e) => e.toJson())
          .toList(),
      'actions': instance.actions.map((e) => e.toJson()).toList(),
      'parsers': instance.parsers.map((e) => e.toJson()).toList(),
      'endpoints': instance.endpoints.map((e) => e.toJson()).toList(),
    };

_DomainValueRule _$DomainValueRuleFromJson(Map<String, dynamic> json) =>
    _DomainValueRule(
      mode:
          $enumDecodeNullable(_$DomainMatchModeEnumMap, json['mode']) ??
          DomainMatchMode.regex,
      pattern: json['pattern'] as String? ?? '',
      value: json['value'] as String? ?? '',
    );

Map<String, dynamic> _$DomainValueRuleToJson(_DomainValueRule instance) =>
    <String, dynamic>{
      'mode': _$DomainMatchModeEnumMap[instance.mode]!,
      'pattern': instance.pattern,
      'value': instance.value,
    };

const _$DomainMatchModeEnumMap = {
  DomainMatchMode.all: 'all',
  DomainMatchMode.exact: 'exact',
  DomainMatchMode.suffix: 'suffix',
  DomainMatchMode.keyword: 'keyword',
  DomainMatchMode.regex: 'regex',
};

_NetworkProcessorOptions _$NetworkProcessorOptionsFromJson(
  Map<String, dynamic> json,
) => _NetworkProcessorOptions(
  enabled: json['enabled'] as bool? ?? false,
  targets:
      (json['targets'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$ProcessorTargetEnumMap, e))
          .toList() ??
      const [ProcessorTarget.document, ProcessorTarget.fetch],
  script: json['script'] as String? ?? '',
  cacheable: json['cacheable'] as bool? ?? false,
);

Map<String, dynamic> _$NetworkProcessorOptionsToJson(
  _NetworkProcessorOptions instance,
) => <String, dynamic>{
  'enabled': instance.enabled,
  'targets': instance.targets.map((e) => _$ProcessorTargetEnumMap[e]!).toList(),
  'script': instance.script,
  'cacheable': instance.cacheable,
};

const _$ProcessorTargetEnumMap = {
  ProcessorTarget.document: 'document',
  ProcessorTarget.fetch: 'fetch',
  ProcessorTarget.image: 'image',
};

_MirrorGroup _$MirrorGroupFromJson(Map<String, dynamic> json) => _MirrorGroup(
  id: json['id'] as String,
  origins: (json['origins'] as List<dynamic>).map((e) => e as String).toList(),
  probePath: json['probePath'] as String? ?? '/',
);

Map<String, dynamic> _$MirrorGroupToJson(_MirrorGroup instance) =>
    <String, dynamic>{
      'id': instance.id,
      'origins': instance.origins,
      'probePath': instance.probePath,
    };

_SiteOptions _$SiteOptionsFromJson(Map<String, dynamic> json) => _SiteOptions(
  mirrorGroups:
      (json['mirrorGroups'] as List<dynamic>?)
          ?.map((e) => MirrorGroup.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <MirrorGroup>[],
  icon: json['icon'] as String? ?? '',
  ignoreCertificate: json['ignoreCertificate'] as bool? ?? false,
  disableSafeMode: json['disableSafeMode'] as bool? ?? false,
  cacheMode:
      $enumDecodeNullable(_$SiteCacheModeEnumMap, json['cacheMode']) ??
      SiteCacheMode.standard,
  cacheDays: (json['cacheDays'] as num?)?.toInt() ?? 1,
  headers:
      (json['headers'] as List<dynamic>?)
          ?.map((e) => DomainValueRule.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DomainValueRule>[],
  requestProcessor: json['requestProcessor'] == null
      ? const NetworkProcessorOptions()
      : NetworkProcessorOptions.fromJson(
          json['requestProcessor'] as Map<String, dynamic>,
        ),
  responseProcessor: json['responseProcessor'] == null
      ? const NetworkProcessorOptions()
      : NetworkProcessorOptions.fromJson(
          json['responseProcessor'] as Map<String, dynamic>,
        ),
  cookies:
      (json['cookies'] as List<dynamic>?)
          ?.map((e) => DomainValueRule.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DomainValueRule>[],
  activeDomains:
      (json['activeDomains'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$SiteOptionsToJson(_SiteOptions instance) =>
    <String, dynamic>{
      'mirrorGroups': instance.mirrorGroups.map((e) => e.toJson()).toList(),
      'icon': instance.icon,
      'ignoreCertificate': instance.ignoreCertificate,
      'disableSafeMode': instance.disableSafeMode,
      'cacheMode': _$SiteCacheModeEnumMap[instance.cacheMode]!,
      'cacheDays': instance.cacheDays,
      'headers': instance.headers.map((e) => e.toJson()).toList(),
      'requestProcessor': instance.requestProcessor.toJson(),
      'responseProcessor': instance.responseProcessor.toJson(),
      'cookies': instance.cookies.map((e) => e.toJson()).toList(),
      'activeDomains': instance.activeDomains,
    };

const _$SiteCacheModeEnumMap = {
  SiteCacheMode.standard: 'standard',
  SiteCacheMode.temporary: 'temporary',
  SiteCacheMode.permanent: 'permanent',
  SiteCacheMode.days: 'days',
};

_ParserRule _$ParserRuleFromJson(Map<String, dynamic> json) => _ParserRule(
  id: json['id'] as String,
  name: json['name'] as String? ?? '',
  kind: const ParserEndpointKindJsonConverter().fromJson(
    json['kind'] as String,
  ),
  config: json['config'] == null
      ? const ParserConfig()
      : ParserConfig.fromJson(json['config'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ParserRuleToJson(_ParserRule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'kind': const ParserEndpointKindJsonConverter().toJson(instance.kind),
      'config': instance.config.toJson(),
    };

_DocumentFragment _$DocumentFragmentFromJson(Map<String, dynamic> json) =>
    _DocumentFragment(
      format: $enumDecode(_$DocumentFormatEnumMap, json['format']),
      content: json['content'] as String,
    );

Map<String, dynamic> _$DocumentFragmentToJson(_DocumentFragment instance) =>
    <String, dynamic>{
      'format': _$DocumentFormatEnumMap[instance.format]!,
      'content': instance.content,
    };

const _$DocumentFormatEnumMap = {
  DocumentFormat.html: 'html',
  DocumentFormat.xml: 'xml',
  DocumentFormat.json: 'json',
};

OutputSelectorScript _$OutputSelectorScriptFromJson(
  Map<String, dynamic> json,
) => OutputSelectorScript($type: json['type'] as String?);

Map<String, dynamic> _$OutputSelectorScriptToJson(
  OutputSelectorScript instance,
) => <String, dynamic>{'type': instance.$type};

ReplaceSelectorScript _$ReplaceSelectorScriptFromJson(
  Map<String, dynamic> json,
) => ReplaceSelectorScript(
  values:
      (json['values'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
  $type: json['type'] as String?,
);

Map<String, dynamic> _$ReplaceSelectorScriptToJson(
  ReplaceSelectorScript instance,
) => <String, dynamic>{'values': instance.values, 'type': instance.$type};

JavaScriptSelectorScript _$JavaScriptSelectorScriptFromJson(
  Map<String, dynamic> json,
) => JavaScriptSelectorScript(
  source: json['source'] as String? ?? '',
  $type: json['type'] as String?,
);

Map<String, dynamic> _$JavaScriptSelectorScriptToJson(
  JavaScriptSelectorScript instance,
) => <String, dynamic>{'source': instance.source, 'type': instance.$type};

_SelectorRule _$SelectorRuleFromJson(Map<String, dynamic> json) =>
    _SelectorRule(
      source: json['source'] as String?,
      selector: json['selector'] as String? ?? '',
      queryType:
          $enumDecodeNullable(_$SelectorQueryTypeEnumMap, json['queryType']) ??
          SelectorQueryType.css,
      function:
          $enumDecodeNullable(
            _$SelectorFunctionTypeEnumMap,
            json['function'],
          ) ??
          SelectorFunctionType.text,
      parameter: json['parameter'] as String? ?? '',
      regex: json['regex'] as String? ?? '',
      replace: json['replace'] as String? ?? '',
      script: json['script'] == null
          ? const SelectorScript.output()
          : SelectorScript.fromJson(json['script'] as Map<String, dynamic>),
      defaultValue: json['defaultValue'] as String? ?? '',
    );

Map<String, dynamic> _$SelectorRuleToJson(_SelectorRule instance) =>
    <String, dynamic>{
      'source': instance.source,
      'selector': instance.selector,
      'queryType': _$SelectorQueryTypeEnumMap[instance.queryType]!,
      'function': _$SelectorFunctionTypeEnumMap[instance.function]!,
      'parameter': instance.parameter,
      'regex': instance.regex,
      'replace': instance.replace,
      'script': instance.script.toJson(),
      'defaultValue': instance.defaultValue,
    };

const _$SelectorQueryTypeEnumMap = {
  SelectorQueryType.self: 'self',
  SelectorQueryType.css: 'css',
  SelectorQueryType.xpath: 'xpath',
  SelectorQueryType.jsonPath: 'jsonPath',
};

const _$SelectorFunctionTypeEnumMap = {
  SelectorFunctionType.text: 'text',
  SelectorFunctionType.attribute: 'attribute',
  SelectorFunctionType.raw: 'raw',
};

_ExtraSelectorRule _$ExtraSelectorRuleFromJson(Map<String, dynamic> json) =>
    _ExtraSelectorRule(
      id: json['id'] as String,
      lifetime:
          $enumDecodeNullable(_$VariableLifetimeEnumMap, json['lifetime']) ??
          VariableLifetime.context,
      selector: json['selector'] == null
          ? const SelectorRule()
          : SelectorRule.fromJson(json['selector'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ExtraSelectorRuleToJson(_ExtraSelectorRule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'lifetime': _$VariableLifetimeEnumMap[instance.lifetime]!,
      'selector': instance.selector.toJson(),
    };

const _$VariableLifetimeEnumMap = {
  VariableLifetime.context: 'default',
  VariableLifetime.scope: 'scope',
  VariableLifetime.global: 'global',
};

_ParserConfig _$ParserConfigFromJson(Map<String, dynamic> json) =>
    _ParserConfig(
      imageTransforms:
          (json['imageTransforms'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as String),
          ) ??
          const <String, String>{},
      selectors:
          (json['selectors'] as Map<String, dynamic>?)?.map(
            (k, e) =>
                MapEntry(k, SelectorRule.fromJson(e as Map<String, dynamic>)),
          ) ??
          const <String, SelectorRule>{},
      extras:
          (json['extras'] as List<dynamic>?)
              ?.map(
                (e) => ExtraSelectorRule.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <ExtraSelectorRule>[],
      postProcessScript: json['postProcessScript'] as String? ?? '',
    );

Map<String, dynamic> _$ParserConfigToJson(_ParserConfig instance) =>
    <String, dynamic>{
      'imageTransforms': instance.imageTransforms,
      'selectors': instance.selectors.map((k, e) => MapEntry(k, e.toJson())),
      'extras': instance.extras.map((e) => e.toJson()).toList(),
      'postProcessScript': instance.postProcessScript,
    };

_PageRequestRule _$PageRequestRuleFromJson(Map<String, dynamic> json) =>
    _PageRequestRule(
      format:
          $enumDecodeNullable(_$DocumentFormatEnumMap, json['format']) ??
          DocumentFormat.html,
      request: RequestRule.fromJson(json['request'] as Map<String, dynamic>),
      cachePolicy:
          $enumDecodeNullable(
            _$EndpointCachePolicyEnumMap,
            json['cachePolicy'],
          ) ??
          EndpointCachePolicy.networkFirst,
    );

Map<String, dynamic> _$PageRequestRuleToJson(_PageRequestRule instance) =>
    <String, dynamic>{
      'format': _$DocumentFormatEnumMap[instance.format]!,
      'request': instance.request.toJson(),
      'cachePolicy': _$EndpointCachePolicyEnumMap[instance.cachePolicy]!,
    };

const _$EndpointCachePolicyEnumMap = {
  EndpointCachePolicy.networkFirst: 'networkFirst',
  EndpointCachePolicy.cacheFirst: 'cacheFirst',
  EndpointCachePolicy.noCache: 'noCache',
};

_AdditionalRequestRule _$AdditionalRequestRuleFromJson(
  Map<String, dynamic> json,
) => _AdditionalRequestRule(
  request: RequestRule.fromJson(json['request'] as Map<String, dynamic>),
  cachePolicy:
      $enumDecodeNullable(_$EndpointCachePolicyEnumMap, json['cachePolicy']) ??
      EndpointCachePolicy.networkFirst,
  format: $enumDecode(_$DocumentFormatEnumMap, json['format']),
  isRequired: json['isRequired'] as bool? ?? false,
  timing:
      $enumDecodeNullable(_$RequestTimingEnumMap, json['timing']) ??
      RequestTiming.everyPage,
);

Map<String, dynamic> _$AdditionalRequestRuleToJson(
  _AdditionalRequestRule instance,
) => <String, dynamic>{
  'request': instance.request.toJson(),
  'cachePolicy': _$EndpointCachePolicyEnumMap[instance.cachePolicy]!,
  'format': _$DocumentFormatEnumMap[instance.format]!,
  'isRequired': instance.isRequired,
  'timing': _$RequestTimingEnumMap[instance.timing]!,
};

const _$RequestTimingEnumMap = {
  RequestTiming.everyPage: 'everyPage',
  RequestTiming.firstPageOnly: 'firstPageOnly',
};

FetchEndpointSource _$FetchEndpointSourceFromJson(Map<String, dynamic> json) =>
    FetchEndpointSource(
      main: PageRequestRule.fromJson(json['main'] as Map<String, dynamic>),
      parserId: json['parserId'] as String,
      additional:
          (json['additional'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              k,
              AdditionalRequestRule.fromJson(e as Map<String, dynamic>),
            ),
          ) ??
          const <String, AdditionalRequestRule>{},
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$FetchEndpointSourceToJson(
  FetchEndpointSource instance,
) => <String, dynamic>{
  'main': instance.main.toJson(),
  'parserId': instance.parserId,
  'additional': instance.additional.map((k, e) => MapEntry(k, e.toJson())),
  'type': instance.$type,
};

ScriptEndpointSource _$ScriptEndpointSourceFromJson(
  Map<String, dynamic> json,
) => ScriptEndpointSource(
  source: json['source'] as String,
  $type: json['type'] as String?,
);

Map<String, dynamic> _$ScriptEndpointSourceToJson(
  ScriptEndpointSource instance,
) => <String, dynamic>{'source': instance.source, 'type': instance.$type};

ParentEndpointSource _$ParentEndpointSourceFromJson(
  Map<String, dynamic> json,
) => ParentEndpointSource(
  parserId: json['parserId'] as String,
  $type: json['type'] as String?,
);

Map<String, dynamic> _$ParentEndpointSourceToJson(
  ParentEndpointSource instance,
) => <String, dynamic>{'parserId': instance.parserId, 'type': instance.$type};

DirectImageEndpointSource _$DirectImageEndpointSourceFromJson(
  Map<String, dynamic> json,
) => DirectImageEndpointSource($type: json['type'] as String?);

Map<String, dynamic> _$DirectImageEndpointSourceToJson(
  DirectImageEndpointSource instance,
) => <String, dynamic>{'type': instance.$type};

_ActionRule _$ActionRuleFromJson(Map<String, dynamic> json) => _ActionRule(
  id: json['id'] as String,
  title: json['title'] as String,
  script: json['script'] as String,
  icon: json['icon'] as String? ?? '',
  selectedTitle: json['selectedTitle'] as String? ?? '',
  selectedIcon: json['selectedIcon'] as String? ?? '',
);

Map<String, dynamic> _$ActionRuleToJson(_ActionRule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'script': instance.script,
      'icon': instance.icon,
      'selectedTitle': instance.selectedTitle,
      'selectedIcon': instance.selectedIcon,
    };

_ActionBinding _$ActionBindingFromJson(Map<String, dynamic> json) =>
    _ActionBinding(
      actionId: json['actionId'] as String,
      trigger: $enumDecode(_$ActionTriggerEnumMap, json['trigger']),
      selectedVariable: json['selectedVariable'] as String? ?? '',
      selectedValue: json['selectedValue'] as String? ?? '',
    );

Map<String, dynamic> _$ActionBindingToJson(_ActionBinding instance) =>
    <String, dynamic>{
      'actionId': instance.actionId,
      'trigger': _$ActionTriggerEnumMap[instance.trigger]!,
      'selectedVariable': instance.selectedVariable,
      'selectedValue': instance.selectedValue,
    };

const _$ActionTriggerEnumMap = {
  ActionTrigger.listToolbar: 'listToolbar',
  ActionTrigger.listItem: 'listItem',
  ActionTrigger.galleryButton: 'galleryButton',
  ActionTrigger.tagTap: 'tagTap',
  ActionTrigger.userTap: 'userTap',
  ActionTrigger.readerToolbar: 'readerToolbar',
};

_EndpointRule _$EndpointRuleFromJson(Map<String, dynamic> json) =>
    _EndpointRule(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? '',
      visible: json['visible'] as bool? ?? true,
      actionBindings:
          (json['actionBindings'] as List<dynamic>?)
              ?.map((e) => ActionBinding.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ActionBinding>[],
      source: EndpointSource.fromJson(json['source'] as Map<String, dynamic>),
      config: EndpointConfig.fromJson(json['config'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$EndpointRuleToJson(_EndpointRule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'icon': instance.icon,
      'visible': instance.visible,
      'actionBindings': instance.actionBindings.map((e) => e.toJson()).toList(),
      'source': instance.source.toJson(),
      'config': instance.config.toJson(),
    };

ListEndpointConfig _$ListEndpointConfigFromJson(
  Map<String, dynamic> json,
) => ListEndpointConfig(
  defaultAspectRatio: (json['defaultAspectRatio'] as num?)?.toDouble(),
  pagination: PaginationRule.fromJson(
    json['pagination'] as Map<String, dynamic>,
  ),
  item: json['item'] as String?,
  search: json['search'] as bool? ?? false,
  autocomplete: json['autocomplete'] as String?,
  subpages:
      (json['subpages'] as List<dynamic>?)
          ?.map((e) => EndpointSubpage.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <EndpointSubpage>[],
  filters:
      (json['filters'] as List<dynamic>?)
          ?.map((e) => EndpointFilter.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <EndpointFilter>[],
  filterScript: json['filterScript'] == null
      ? const SelectorScript.output()
      : SelectorScript.fromJson(json['filterScript'] as Map<String, dynamic>),
  displayStyle:
      $enumDecodeNullable(_$ListDisplayStyleEnumMap, json['displayStyle']) ??
      ListDisplayStyle.normal,
  $type: json['type'] as String?,
);

Map<String, dynamic> _$ListEndpointConfigToJson(ListEndpointConfig instance) =>
    <String, dynamic>{
      'defaultAspectRatio': ?instance.defaultAspectRatio,
      'pagination': instance.pagination.toJson(),
      'item': ?instance.item,
      'search': instance.search,
      'autocomplete': ?instance.autocomplete,
      'subpages': instance.subpages.map((e) => e.toJson()).toList(),
      'filters': instance.filters.map((e) => e.toJson()).toList(),
      'filterScript': instance.filterScript.toJson(),
      'displayStyle': _$ListDisplayStyleEnumMap[instance.displayStyle]!,
      'type': instance.$type,
    };

const _$ListDisplayStyleEnumMap = {
  ListDisplayStyle.normal: 'normal',
  ListDisplayStyle.waterfall: 'waterfall',
};

GalleryEndpointConfig _$GalleryEndpointConfigFromJson(
  Map<String, dynamic> json,
) => GalleryEndpointConfig(
  defaultAspectRatio: (json['defaultAspectRatio'] as num?)?.toDouble(),
  pagination: PaginationRule.fromJson(
    json['pagination'] as Map<String, dynamic>,
  ),
  reader: json['reader'] as String?,
  group: json['group'] as String?,
  $type: json['type'] as String?,
);

Map<String, dynamic> _$GalleryEndpointConfigToJson(
  GalleryEndpointConfig instance,
) => <String, dynamic>{
  'defaultAspectRatio': ?instance.defaultAspectRatio,
  'pagination': instance.pagination.toJson(),
  'reader': ?instance.reader,
  'group': ?instance.group,
  'type': instance.$type,
};

ReaderEndpointConfig _$ReaderEndpointConfigFromJson(
  Map<String, dynamic> json,
) => ReaderEndpointConfig(
  defaultAspectRatio: (json['defaultAspectRatio'] as num?)?.toDouble(),
  $type: json['type'] as String?,
);

Map<String, dynamic> _$ReaderEndpointConfigToJson(
  ReaderEndpointConfig instance,
) => <String, dynamic>{
  'defaultAspectRatio': ?instance.defaultAspectRatio,
  'type': instance.$type,
};

AutocompleteEndpointConfig _$AutocompleteEndpointConfigFromJson(
  Map<String, dynamic> json,
) => AutocompleteEndpointConfig(
  timeout: (json['timeout'] as num?)?.toInt() ?? 2000,
  $type: json['type'] as String?,
);

Map<String, dynamic> _$AutocompleteEndpointConfigToJson(
  AutocompleteEndpointConfig instance,
) => <String, dynamic>{'timeout': instance.timeout, 'type': instance.$type};

_EndpointSubpage _$EndpointSubpageFromJson(Map<String, dynamic> json) =>
    _EndpointSubpage(
      name: json['name'] as String? ?? '',
      key: json['key'] as String? ?? '',
      value: json['value'] as String? ?? '',
    );

Map<String, dynamic> _$EndpointSubpageToJson(_EndpointSubpage instance) =>
    <String, dynamic>{
      'name': instance.name,
      'key': instance.key,
      'value': instance.value,
    };

_EndpointFilter _$EndpointFilterFromJson(Map<String, dynamic> json) =>
    _EndpointFilter(
      name: json['name'] as String? ?? '',
      key: json['key'] as String? ?? '',
      type:
          $enumDecodeNullable(_$EndpointFilterTypeEnumMap, json['type']) ??
          EndpointFilterType.text,
      defaultValue: json['defaultValue'] as String? ?? '',
    );

Map<String, dynamic> _$EndpointFilterToJson(_EndpointFilter instance) =>
    <String, dynamic>{
      'name': instance.name,
      'key': instance.key,
      'type': _$EndpointFilterTypeEnumMap[instance.type]!,
      'defaultValue': instance.defaultValue,
    };

const _$EndpointFilterTypeEnumMap = {
  EndpointFilterType.boolean: 'boolean',
  EndpointFilterType.integer: 'integer',
  EndpointFilterType.decimal: 'decimal',
  EndpointFilterType.text: 'text',
};

_RequestRule _$RequestRuleFromJson(Map<String, dynamic> json) => _RequestRule(
  method: $enumDecode(_$RequestMethodEnumMap, json['method']),
  mirrorGroup: json['mirrorGroup'] as String?,
  url: json['url'] as String,
  query: json['query'] == null
      ? const <String, Object?>{}
      : const FrozenJsonMapConverter().fromJson(json['query']),
  headers: json['headers'] == null
      ? const <String, Object?>{}
      : const FrozenJsonMapConverter().fromJson(json['headers']),
  body: json['body'] == null
      ? const RequestBodyRule.none()
      : RequestBodyRule.fromJson(json['body'] as Map<String, dynamic>),
  idempotent: json['idempotent'] as bool? ?? false,
);

Map<String, dynamic> _$RequestRuleToJson(_RequestRule instance) =>
    <String, dynamic>{
      'method': _$RequestMethodEnumMap[instance.method]!,
      'mirrorGroup': ?instance.mirrorGroup,
      'url': instance.url,
      'query': const FrozenJsonMapConverter().toJson(instance.query),
      'headers': const FrozenJsonMapConverter().toJson(instance.headers),
      'body': instance.body.toJson(),
      'idempotent': instance.idempotent,
    };

const _$RequestMethodEnumMap = {
  RequestMethod.get: 'get',
  RequestMethod.post: 'post',
  RequestMethod.put: 'put',
  RequestMethod.delete: 'delete',
};

NoRequestBodyRule _$NoRequestBodyRuleFromJson(Map<String, dynamic> json) =>
    NoRequestBodyRule($type: json['type'] as String?);

Map<String, dynamic> _$NoRequestBodyRuleToJson(NoRequestBodyRule instance) =>
    <String, dynamic>{'type': instance.$type};

JsonRequestBodyRule _$JsonRequestBodyRuleFromJson(Map<String, dynamic> json) =>
    JsonRequestBodyRule(
      const FrozenJsonValueConverter().fromJson(json['value']),
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$JsonRequestBodyRuleToJson(
  JsonRequestBodyRule instance,
) => <String, dynamic>{
  'value': const FrozenJsonValueConverter().toJson(instance.value),
  'type': instance.$type,
};

FormRequestBodyRule _$FormRequestBodyRuleFromJson(Map<String, dynamic> json) =>
    FormRequestBodyRule(
      const FrozenJsonMapConverter().fromJson(json['fields']),
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$FormRequestBodyRuleToJson(
  FormRequestBodyRule instance,
) => <String, dynamic>{
  'fields': const FrozenJsonMapConverter().toJson(instance.fields),
  'type': instance.$type,
};

TextRequestBodyRule _$TextRequestBodyRuleFromJson(Map<String, dynamic> json) =>
    TextRequestBodyRule(
      json['value'] as String,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$TextRequestBodyRuleToJson(
  TextRequestBodyRule instance,
) => <String, dynamic>{'value': instance.value, 'type': instance.$type};

NoPaginationRule _$NoPaginationRuleFromJson(Map<String, dynamic> json) =>
    NoPaginationRule($type: json['type'] as String?);

Map<String, dynamic> _$NoPaginationRuleToJson(NoPaginationRule instance) =>
    <String, dynamic>{'type': instance.$type};

FixedPaginationRule _$FixedPaginationRuleFromJson(Map<String, dynamic> json) =>
    FixedPaginationRule(
      variable: json['variable'] as String,
      initial: (json['initial'] as num).toInt(),
      step: (json['step'] as num).toInt(),
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$FixedPaginationRuleToJson(
  FixedPaginationRule instance,
) => <String, dynamic>{
  'variable': instance.variable,
  'initial': instance.initial,
  'step': instance.step,
  'type': instance.$type,
};

VariablePaginationRule _$VariablePaginationRuleFromJson(
  Map<String, dynamic> json,
) => VariablePaginationRule(
  variable: json['variable'] as String,
  initial: (json['initial'] as num).toInt(),
  step: (json['step'] as num).toInt(),
  $type: json['type'] as String?,
);

Map<String, dynamic> _$VariablePaginationRuleToJson(
  VariablePaginationRule instance,
) => <String, dynamic>{
  'variable': instance.variable,
  'initial': instance.initial,
  'step': instance.step,
  'type': instance.$type,
};

ContinuationPaginationRule _$ContinuationPaginationRuleFromJson(
  Map<String, dynamic> json,
) => ContinuationPaginationRule(
  target: $enumDecode(_$ContinuationTargetEnumMap, json['target']),
  variable: json['variable'] as String?,
  $type: json['type'] as String?,
);

Map<String, dynamic> _$ContinuationPaginationRuleToJson(
  ContinuationPaginationRule instance,
) => <String, dynamic>{
  'target': _$ContinuationTargetEnumMap[instance.target]!,
  'variable': ?instance.variable,
  'type': instance.$type,
};

const _$ContinuationTargetEnumMap = {
  ContinuationTarget.url: 'url',
  ContinuationTarget.variable: 'variable',
};
