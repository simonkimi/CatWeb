import 'package:freezed_annotation/freezed_annotation.dart';

import 'json_values.dart';

export 'parser_selector_keys.dart';

part 'site_definition.freezed.dart';
part 'site_definition.g.dart';

/// JSON object 的统一类型别名。
typedef JsonMap = Map<String, Object?>;

/// 首版运行时支持的业务 endpoint 类型。
enum EndpointKind { list, gallery, reader, autocomplete }

/// endpoint 支持的 HTTP 方法。
enum RequestMethod { get, post, put, delete }

/// endpoint 的默认文档缓存策略。
enum EndpointCachePolicy { networkFirst, cacheFirst, noCache }

/// 站点级缓存保留时间。`standard` 沿用应用默认。
enum SiteCacheMode { standard, temporary, permanent, days }

/// continuation 值在下一次请求中的注入位置。
enum ContinuationTarget { url, variable }

/// Storage lifetime of an extra or script variable.
enum VariableLifetime {
  @JsonValue('default')
  context,
  scope,
  global;

  String get label => switch (this) {
    context => '随上下文',
    scope => '当前站点会话',
    global => '持久保存',
  };
}

/// 站点身份与发布信息。
@freezed
sealed class SiteMeta with _$SiteMeta {
  @JsonSerializable(explicitToJson: true)
  const factory SiteMeta({
    @Default('') String id,
    @Default('') String name,

    @Default('') String namespace,
    @Default('') String baseUrl,
    @Default('') String version,
    @Default('') String description,
    @Default('') String author,
    @Default('') String supportUrl,
  }) = _SiteMeta;

  factory SiteMeta.fromJson(Map<String, dynamic> json) =>
      _$SiteMetaFromJson(json);
}

/// 规则更新地址。
@freezed
sealed class SiteUpdate with _$SiteUpdate {
  @JsonSerializable(explicitToJson: true)
  const factory SiteUpdate({
    @Default('') String downloadURL,
    @Default('') String updateURL,
  }) = _SiteUpdate;

  factory SiteUpdate.fromJson(Map<String, dynamic> json) =>
      _$SiteUpdateFromJson(json);
}

@freezed
sealed class ImageTransformerRule with _$ImageTransformerRule {
  const factory ImageTransformerRule({
    required String id,
    required String name,
    required String script,
  }) = _ImageTransformerRule;

  factory ImageTransformerRule.fromJson(Map<String, dynamic> json) =>
      _$ImageTransformerRuleFromJson(json);
}

/// 当前 schema 站点的声明式定义。
///
/// 定义本身不执行网络或解析操作，必须先通过 `SiteCompiler` 校验。
@freezed
sealed class SiteDefinition with _$SiteDefinition {
  const SiteDefinition._();

  @JsonSerializable(explicitToJson: true)
  const factory SiteDefinition({
    @Default(0) int schemaVersion,
    @Default(SiteMeta()) SiteMeta meta,
    @Default(SiteUpdate()) SiteUpdate update,
    @Default(SiteOptions()) SiteOptions options,
    @Default(<ImageTransformerRule>[])
    List<ImageTransformerRule> imageTransformers,
    @Default(<ActionRule>[]) List<ActionRule> actions,
    @Default(<ParserRule>[]) List<ParserRule> parsers,
    @Default(<EndpointRule>[]) List<EndpointRule> endpoints,
  }) = _SiteDefinition;

  /// 当前加载层唯一接受的 schema 版本。
  static const currentSchemaVersion = 8;

  factory SiteDefinition.fromJson(Map<String, dynamic> json) =>
      _$SiteDefinitionFromJson(json);
}

/// Header 和 Cookie 按主机名生效的方式。
enum DomainMatchMode {
  /// 忽略 pattern，对所有主机生效。
  all,

  /// 主机名与 pattern 完全相同。
  exact,

  /// 主机名等于 pattern，或以 `.` + pattern 结尾。
  suffix,

  /// 主机名包含 pattern。
  keyword,

  /// pattern 是匹配主机名的正则表达式。
  regex,
}

/// 按主机名决定是否写入的 Header 或 Cookie。
@freezed
sealed class DomainValueRule with _$DomainValueRule {
  const DomainValueRule._();

  const factory DomainValueRule({
    /// 缺少该字段的旧数据仍按正则匹配主机名。
    @Default(DomainMatchMode.regex) DomainMatchMode mode,
    @Default('') String pattern,
    @Default('') String value,
  }) = _DomainValueRule;

  factory DomainValueRule.fromJson(Map<String, dynamic> json) =>
      _$DomainValueRuleFromJson(json);

  /// [host] 是否应带上 [value]。`all` 不读取 [pattern]。
  bool matchesHost(String host) {
    switch (mode) {
      case DomainMatchMode.all:
        return true;
      case DomainMatchMode.exact:
        final domain = _normalizedDomain(pattern);
        return domain.isNotEmpty && host.toLowerCase() == domain;
      case DomainMatchMode.suffix:
        final suffix = _normalizedDomain(pattern);
        if (suffix.isEmpty) return false;
        final normalizedHost = host.toLowerCase();
        return normalizedHost == suffix || normalizedHost.endsWith('.$suffix');
      case DomainMatchMode.keyword:
        final keyword = pattern.trim().toLowerCase();
        return keyword.isNotEmpty && host.toLowerCase().contains(keyword);
      case DomainMatchMode.regex:
        final expression = _domainPattern(pattern);
        return expression != null && expression.hasMatch(host);
    }
  }

  static String _normalizedDomain(String raw) {
    var value = raw.trim().toLowerCase();
    while (value.startsWith('.')) {
      value = value.substring(1);
    }
    while (value.endsWith('.')) {
      value = value.substring(0, value.length - 1);
    }
    return value;
  }

  static RegExp? _domainPattern(String raw) {
    final source = raw.trim();
    if (source.isEmpty) return null;
    try {
      // 旧规则用 `*` 表示匹配任意地址。
      return RegExp(source == '*' ? '.*' : source, caseSensitive: false);
    } on FormatException {
      return null;
    }
  }
}

/// Processing runs before the transport or before response decoding.
enum ProcessorTarget { document, fetch, image }

@freezed
sealed class NetworkProcessorOptions with _$NetworkProcessorOptions {
  const NetworkProcessorOptions._();
  @JsonSerializable(explicitToJson: true)
  const factory NetworkProcessorOptions({
    @Default(false) bool enabled,
    @Default([ProcessorTarget.document, ProcessorTarget.fetch])
    List<ProcessorTarget> targets,
    @Default('') String script,

    /// Request processors can explicitly opt into caching stable business results.
    @Default(false) bool cacheable,
  }) = _NetworkProcessorOptions;
  factory NetworkProcessorOptions.fromJson(Map<String, dynamic> json) =>
      _$NetworkProcessorOptionsFromJson(json);
  bool applies(ProcessorTarget target) =>
      enabled && script.trim().isNotEmpty && targets.contains(target);
}

@freezed
sealed class MirrorGroup with _$MirrorGroup {
  const factory MirrorGroup({
    required String id,
    required List<String> origins,
    @Default('/') String probePath,
  }) = _MirrorGroup;

  factory MirrorGroup.fromJson(Map<String, dynamic> json) =>
      _$MirrorGroupFromJson(json);
}

@freezed
sealed class SiteOptions with _$SiteOptions {
  @JsonSerializable(explicitToJson: true)
  const factory SiteOptions({
    @Default(<MirrorGroup>[]) List<MirrorGroup> mirrorGroups,

    /// 站点图标：HTTP(S) 图片链接或 data:image/...;base64,...。
    @Default('') String icon,
    @Default(false) bool ignoreCertificate,

    /// 导入规则时把站点安全模式默认关掉。导入后仍可在网站设置里打开。
    @Default(false) bool disableSafeMode,
    @Default(SiteCacheMode.standard) SiteCacheMode cacheMode,

    /// [cacheMode] 为 [SiteCacheMode.days] 时的保留天数。
    @Default(1) int cacheDays,
    @Default(<DomainValueRule>[]) List<DomainValueRule> headers,

    @Default(NetworkProcessorOptions())
    NetworkProcessorOptions requestProcessor,
    @Default(NetworkProcessorOptions())
    NetworkProcessorOptions responseProcessor,
    @Default(<DomainValueRule>[]) List<DomainValueRule> cookies,

    /// 安全模式下，除站点地址外还允许页面请求和 `$fetch` 访问的主机。
    @Default(<String>[]) List<String> activeDomains,
  }) = _SiteOptions;

  factory SiteOptions.fromJson(Map<String, dynamic> json) =>
      _$SiteOptionsFromJson(json);
}

extension SiteOptionFlags on SiteOptions {
  /// 这条缓存标志要求的最长保留时间。`standard` 为 null，继续用应用默认值。
  /// 临时缓存用 [Duration.zero]，不保留过期内容。
  Duration? get cacheMaxStale => switch (cacheMode) {
    SiteCacheMode.standard => null,
    SiteCacheMode.temporary => Duration.zero,
    SiteCacheMode.permanent => const Duration(days: 36500),
    SiteCacheMode.days => Duration(days: cacheDays),
  };
}

/// 一个可注入解析引擎的 parser 声明。
@freezed
sealed class ParserRule with _$ParserRule {
  @JsonSerializable(explicitToJson: true)
  const factory ParserRule({
    required String id,
    @Default('') String name,
    @ParserEndpointKindJsonConverter() required EndpointKind kind,
    @Default(ParserConfig()) ParserConfig config,
  }) = _ParserRule;

  factory ParserRule.fromJson(Map<String, dynamic> json) =>
      _$ParserRuleFromJson(json);
}

enum DocumentFormat { html, xml, json }

/// Independent source data exported by one parent item.
@freezed
sealed class DocumentFragment with _$DocumentFragment {
  const factory DocumentFragment({
    required DocumentFormat format,
    required String content,
  }) = _DocumentFragment;

  factory DocumentFragment.fromJson(Map<String, dynamic> json) =>
      _$DocumentFragmentFromJson(json);
}

enum SelectorQueryType { self, css, xpath, jsonPath }

enum SelectorFunctionType { text, attribute, raw }

@Freezed(unionKey: 'type')
sealed class SelectorScript with _$SelectorScript {
  const factory SelectorScript.output() = OutputSelectorScript;

  const factory SelectorScript.replace({
    @Default(<String, String>{}) Map<String, String> values,
  }) = ReplaceSelectorScript;

  const factory SelectorScript.javaScript({@Default('') String source}) =
      JavaScriptSelectorScript;

  factory SelectorScript.fromJson(Map<String, dynamic> json) =>
      _$SelectorScriptFromJson(json);
}

@freezed
sealed class SelectorRule with _$SelectorRule {
  const SelectorRule._();

  @JsonSerializable(explicitToJson: true)
  const factory SelectorRule({
    String? source,
    @Default('') String selector,
    @Default(SelectorQueryType.css) SelectorQueryType queryType,
    @Default(SelectorFunctionType.text) SelectorFunctionType function,
    @Default('') String parameter,
    @Default('') String regex,
    @Default('') String replace,
    @Default(SelectorScript.output()) SelectorScript script,
    @Default('') String defaultValue,
  }) = _SelectorRule;

  factory SelectorRule.fromJson(Map<String, dynamic> json) =>
      _$SelectorRuleFromJson(json);

  bool get isEmpty =>
      queryType != SelectorQueryType.self &&
      selector.isEmpty &&
      function == SelectorFunctionType.text &&
      parameter.isEmpty &&
      defaultValue.isEmpty &&
      regex.isEmpty &&
      replace.isEmpty &&
      script is OutputSelectorScript;
}

@freezed
sealed class ExtraSelectorRule with _$ExtraSelectorRule {
  @JsonSerializable(explicitToJson: true)
  const factory ExtraSelectorRule({
    required String id,
    @Default(VariableLifetime.context) VariableLifetime lifetime,
    @Default(SelectorRule()) SelectorRule selector,
  }) = _ExtraSelectorRule;

  factory ExtraSelectorRule.fromJson(Map<String, dynamic> json) =>
      _$ExtraSelectorRuleFromJson(json);
}

@freezed
sealed class ParserConfig with _$ParserConfig {
  const ParserConfig._();

  @JsonSerializable(explicitToJson: true)
  const factory ParserConfig({
    @Default(<String, String>{}) Map<String, String> imageTransforms,
    @Default(<String, SelectorRule>{}) Map<String, SelectorRule> selectors,
    @Default(<ExtraSelectorRule>[]) List<ExtraSelectorRule> extras,
    @Default('') String postProcessScript,
  }) = _ParserConfig;

  factory ParserConfig.fromJson(Map<String, dynamic> json) =>
      _$ParserConfigFromJson(json);
}

enum RequestTiming { everyPage, firstPageOnly }

@freezed
sealed class PageRequestRule with _$PageRequestRule {
  @JsonSerializable(explicitToJson: true)
  const factory PageRequestRule({
    @Default(DocumentFormat.html) DocumentFormat format,
    required RequestRule request,
    @Default(EndpointCachePolicy.networkFirst) EndpointCachePolicy cachePolicy,
  }) = _PageRequestRule;
  factory PageRequestRule.fromJson(Map<String, dynamic> json) =>
      _$PageRequestRuleFromJson(json);
}

@freezed
sealed class AdditionalRequestRule with _$AdditionalRequestRule {
  @JsonSerializable(explicitToJson: true)
  const factory AdditionalRequestRule({
    required RequestRule request,
    @Default(EndpointCachePolicy.networkFirst) EndpointCachePolicy cachePolicy,
    required DocumentFormat format,
    @Default(false) bool isRequired,
    @Default(RequestTiming.everyPage) RequestTiming timing,
  }) = _AdditionalRequestRule;
  factory AdditionalRequestRule.fromJson(Map<String, dynamic> json) =>
      _$AdditionalRequestRuleFromJson(json);
}

/// 页面数据从哪来。`fetch` 发请求再解析，`script` 由页面脚本直接返回 JSON。
@Freezed(unionKey: 'type')
sealed class EndpointSource with _$EndpointSource {
  const EndpointSource._();

  @JsonSerializable(explicitToJson: true)
  const factory EndpointSource.fetch({
    required PageRequestRule main,
    required String parserId,
    @Default(<String, AdditionalRequestRule>{})
    Map<String, AdditionalRequestRule> additional,
  }) = FetchEndpointSource;

  @JsonSerializable(explicitToJson: true)
  const factory EndpointSource.script({required String source}) =
      ScriptEndpointSource;

  const factory EndpointSource.parent({required String parserId}) =
      ParentEndpointSource;

  /// 仅阅读器可选。条目已提供完整图片，无须执行页面解析器。
  const factory EndpointSource.directImage() = DirectImageEndpointSource;

  factory EndpointSource.fromJson(Map<String, dynamic> json) =>
      _$EndpointSourceFromJson(json);
}

enum ActionTrigger {
  listToolbar(EndpointKind.list),
  listItem(EndpointKind.list),
  galleryButton(EndpointKind.gallery),
  tagTap(EndpointKind.gallery),
  userTap(EndpointKind.gallery),
  readerToolbar(EndpointKind.reader);

  const ActionTrigger(this.kind);
  bool get single => this == tagTap || this == userTap;
  final EndpointKind kind;
}

@freezed
sealed class ActionRule with _$ActionRule {
  const factory ActionRule({
    required String id,
    required String title,
    required String script,
    @Default('') String icon,
    @Default('') String selectedTitle,
    @Default('') String selectedIcon,
  }) = _ActionRule;

  factory ActionRule.fromJson(Map<String, dynamic> json) =>
      _$ActionRuleFromJson(json);
}

@freezed
sealed class ActionBinding with _$ActionBinding {
  const factory ActionBinding({
    required String actionId,
    required ActionTrigger trigger,
    @Default('') String selectedVariable,
    @Default('') String selectedValue,
  }) = _ActionBinding;

  factory ActionBinding.fromJson(Map<String, dynamic> json) =>
      _$ActionBindingFromJson(json);
}

/// 一个业务操作的完整声明。
///
/// 各类型不共享的配置放在 [config] 里。
@freezed
sealed class EndpointRule with _$EndpointRule {
  const EndpointRule._();

  @JsonSerializable(explicitToJson: true)
  const factory EndpointRule({
    required String id,
    required String name,
    @Default('') String icon,
    @Default(true) bool visible,
    @Default(<ActionBinding>[]) List<ActionBinding> actionBindings,
    required EndpointSource source,
    required EndpointConfig config,
  }) = _EndpointRule;

  factory EndpointRule.fromJson(Map<String, dynamic> json) =>
      _$EndpointRuleFromJson(json);

  EndpointKind get kind => switch (config) {
    ListEndpointConfig() => EndpointKind.list,
    GalleryEndpointConfig() => EndpointKind.gallery,
    ReaderEndpointConfig() => EndpointKind.reader,
    AutocompleteEndpointConfig() => EndpointKind.autocomplete,
  };

  double? get defaultAspectRatio => switch (config) {
    ListEndpointConfig(:final defaultAspectRatio) ||
    GalleryEndpointConfig(:final defaultAspectRatio) ||
    ReaderEndpointConfig(:final defaultAspectRatio) => defaultAspectRatio,
    AutocompleteEndpointConfig() => null,
  };

  /// 阅读器和自动补全没有分页，这里返回 [PaginationRule.none]。
  PaginationRule get pagination => switch (config) {
    ListEndpointConfig(:final pagination) => pagination,
    GalleryEndpointConfig(:final pagination) => pagination,
    ReaderEndpointConfig() ||
    AutocompleteEndpointConfig() => const PaginationRule.none(),
  };

  /// 把指向 [from] 的跳转改成 [to]。[to] 为空时断开这条跳转。
  EndpointRule retarget(String from, String? to) => switch (config) {
    ListEndpointConfig config => copyWith(
      config: config.copyWith(
        item: config.item == from ? to : config.item,
        autocomplete: config.autocomplete == from ? to : config.autocomplete,
      ),
    ),
    GalleryEndpointConfig config => copyWith(
      config: config.copyWith(
        reader: config.reader == from ? to : config.reader,
        group: config.group == from ? to : config.group,
      ),
    ),
    ReaderEndpointConfig() || AutocompleteEndpointConfig() => this,
  };
}

/// 只属于某一种页面的配置。
@Freezed(unionKey: 'type')
sealed class EndpointConfig with _$EndpointConfig {
  const EndpointConfig._();

  @JsonSerializable(explicitToJson: true)
  const factory EndpointConfig.list({
    @JsonKey(includeIfNull: false) double? defaultAspectRatio,
    required PaginationRule pagination,
    @JsonKey(includeIfNull: false) String? item,
    @Default(false) bool search,
    @JsonKey(includeIfNull: false) String? autocomplete,
    @Default(<EndpointSubpage>[]) List<EndpointSubpage> subpages,
    @Default(<EndpointFilter>[]) List<EndpointFilter> filters,
    @Default(SelectorScript.output()) SelectorScript filterScript,
    @Default(ListDisplayStyle.normal) ListDisplayStyle displayStyle,
  }) = ListEndpointConfig;

  @JsonSerializable(explicitToJson: true)
  const factory EndpointConfig.gallery({
    @JsonKey(includeIfNull: false) double? defaultAspectRatio,
    required PaginationRule pagination,
    @JsonKey(includeIfNull: false) String? reader,
    @JsonKey(includeIfNull: false) String? group,
  }) = GalleryEndpointConfig;

  const factory EndpointConfig.reader({
    @JsonKey(includeIfNull: false) double? defaultAspectRatio,
  }) = ReaderEndpointConfig;

  const factory EndpointConfig.autocomplete({@Default(2000) int timeout}) =
      AutocompleteEndpointConfig;

  factory EndpointConfig.fromJson(Map<String, dynamic> json) =>
      _$EndpointConfigFromJson(json);
}

enum EndpointFilterType { boolean, integer, decimal, text }

/// 列表页的展示方式。缺省为纵向卡片。
enum ListDisplayStyle { normal, waterfall }

@freezed
sealed class EndpointSubpage with _$EndpointSubpage {
  const factory EndpointSubpage({
    @Default('') String name,
    @Default('') String key,
    @Default('') String value,
  }) = _EndpointSubpage;

  factory EndpointSubpage.fromJson(Map<String, dynamic> json) =>
      _$EndpointSubpageFromJson(json);
}

@freezed
sealed class EndpointFilter with _$EndpointFilter {
  const factory EndpointFilter({
    @Default('') String name,
    @Default('') String key,
    @Default(EndpointFilterType.text) EndpointFilterType type,
    @Default('') String defaultValue,
  }) = _EndpointFilter;

  factory EndpointFilter.fromJson(Map<String, dynamic> json) =>
      _$EndpointFilterFromJson(json);
}

/// URI、query、header 和 body 分离的结构化请求规则。
///
/// query、header 和 body 中的值允许使用 `${variable}` 模板。
/// `!` 表示必填，`?` 表示为空时丢掉该字段，`??value` 表示为空时使用缺省值。
@freezed
sealed class RequestRule with _$RequestRule {
  const RequestRule._();

  @JsonSerializable(explicitToJson: true)
  const factory RequestRule({
    required RequestMethod method,
    @JsonKey(includeIfNull: false) String? mirrorGroup,
    required String url,
    @FrozenJsonMapConverter() @Default(<String, Object?>{}) JsonMap query,
    @FrozenJsonMapConverter() @Default(<String, Object?>{}) JsonMap headers,
    @Default(RequestBodyRule.none()) RequestBodyRule body,
    @Default(false) bool idempotent,
  }) = _RequestRule;

  factory RequestRule.fromJson(Map<String, dynamic> json) =>
      _$RequestRuleFromJson(json);

  /// 此请求是否允许传输层自动重试。
  bool get canRetryAutomatically =>
      method == RequestMethod.get ||
      method == RequestMethod.delete ||
      idempotent;
}

/// 请求体的声明式规则。
@Freezed(unionKey: 'type')
sealed class RequestBodyRule with _$RequestBodyRule {
  const factory RequestBodyRule.none() = NoRequestBodyRule;

  const factory RequestBodyRule.json(
    @FrozenJsonValueConverter() Object? value,
  ) = JsonRequestBodyRule;

  const factory RequestBodyRule.form(@FrozenJsonMapConverter() JsonMap fields) =
      FormRequestBodyRule;

  const factory RequestBodyRule.text(String value) = TextRequestBodyRule;

  factory RequestBodyRule.fromJson(Map<String, dynamic> json) =>
      _$RequestBodyRuleFromJson(json);
}

/// endpoint 的显式分页规则。
@Freezed(unionKey: 'type')
sealed class PaginationRule with _$PaginationRule {
  const factory PaginationRule.none() = NoPaginationRule;

  /// 页码递增。每页数量、总张数和总页数由解析器返回。
  const factory PaginationRule.fixed({
    required String variable,
    required int initial,
    required int step,
  }) = FixedPaginationRule;

  /// 页码递增，每页条数不固定。是否最后一页看解析器返回的总页数。
  const factory PaginationRule.variable({
    required String variable,
    required int initial,
    required int step,
  }) = VariablePaginationRule;

  const factory PaginationRule.continuation({
    required ContinuationTarget target,
    @JsonKey(includeIfNull: false) String? variable,
  }) = ContinuationPaginationRule;

  factory PaginationRule.fromJson(Map<String, dynamic> json) =>
      _$PaginationRuleFromJson(json);
}

final class FrozenJsonMapConverter implements JsonConverter<JsonMap, Object?> {
  const FrozenJsonMapConverter();

  @override
  JsonMap fromJson(Object? json) {
    if (json is! Map) return const {};
    return freezeJsonMap(
      json.map((key, value) => MapEntry(key.toString(), value)),
      path: r'$.json',
    );
  }

  @override
  Object? toJson(JsonMap object) => object;
}

final class FrozenJsonValueConverter
    implements JsonConverter<Object?, Object?> {
  const FrozenJsonValueConverter();

  @override
  Object? fromJson(Object? json) => freezeJsonValue(json, path: r'$.json');

  @override
  Object? toJson(Object? object) => object;
}

final class ParserEndpointKindJsonConverter
    implements JsonConverter<EndpointKind, String> {
  const ParserEndpointKindJsonConverter();

  @override
  EndpointKind fromJson(String json) =>
      _requiredEnumByName(EndpointKind.values, json, 'parser.kind');

  @override
  String toJson(EndpointKind object) => object.name;
}

T _requiredEnumByName<T extends Enum>(
  List<T> values,
  Object? name,
  String path,
) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  throw FormatException('Unknown $path: $name');
}
