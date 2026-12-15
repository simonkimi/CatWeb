import 'package:catweb/data/site_runtime/selector_sources.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/javascript_editor/editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_inset_list.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_form_fields.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_tile.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/tab_bar.dart';
import 'package:catweb/utils/icons.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:provider/provider.dart';

import 'rules_action_editor.dart';

enum _EndpointAction { edit, delete }

class _NewEndpoint {
  const _NewEndpoint({required this.name, required this.kind});

  final String name;
  final EndpointKind kind;
}

class RulesEndpointList extends StatelessWidget {
  const RulesEndpointList({super.key});

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<RulesEditorController>();
    return RuleGroupedPage(
      children: [
        RuleInsetSection(
          hasLeading: true,
          addLabel: '添加',
          onAdd: () => _createEndpoint(context),
          children: [
            for (final endpoint in editor.definition.endpoints)
              RuleSwipeRow(
                rowKey: ValueKey(endpoint.id),
                onDelete: () => _delete(context, endpoint),
                child: GestureDetector(
                  onLongPress: () => _showMenu(context, endpoint),
                  onSecondaryTap: () => _showMenu(context, endpoint),
                  child: RuleInsetTile(
                    leading: Icon(
                      cupertinoIcons[endpoint.icon] ?? _kindIcon(endpoint.kind),
                      size: 22,
                      color: CupertinoColors.label.resolveFrom(context),
                    ),
                    title: Text(endpoint.name),
                    subtitle: Text(
                      '${_kindLabel(endpoint.kind)} · ${endpoint.id}',
                    ),
                    trailing: const CupertinoListTileChevron(),
                    onTap: () => _openEditor(context, endpoint),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _openEditor(BuildContext context, EndpointRule? endpoint) async {
    final editor = context.read<RulesEditorController>();
    final result = await Navigator.of(context).push<EndpointRule>(
      CupertinoPageRoute(
        builder: (_) => RulesEndpointEditorPage(
          endpoint: endpoint,
          editor: editor,
          mirrorGroups: editor.definition.options.mirrorGroups,
          parsers: editor.definition.parsers,
          endpoints: editor.definition.endpoints,
        ),
      ),
    );
    if (result != null) {
      editor.upsertEndpoint(result, previousId: endpoint?.id);
    }
  }

  Future<void> _createEndpoint(BuildContext context) async {
    final created = await showCupertinoDialog<_NewEndpoint>(
      context: context,
      builder: (_) => const _NewEndpointDialog(),
    );
    if (created == null || !context.mounted) return;
    final id = '${created.kind.name}-${DateTime.now().microsecondsSinceEpoch}';
    const variablePage = PaginationRule.variable(
      variable: 'page',
      initial: 0,
      step: 1,
    );
    final config = switch (created.kind) {
      EndpointKind.list => const EndpointConfig.list(pagination: variablePage),
      EndpointKind.gallery => const EndpointConfig.gallery(
        pagination: variablePage,
      ),
      EndpointKind.reader => const EndpointConfig.reader(),
      EndpointKind.autocomplete => const EndpointConfig.autocomplete(),
    };
    final endpoint = EndpointRule(
      id: id,
      name: created.name,
      source: const EndpointSource.fetch(
        main: PageRequestRule(
          request: RequestRule(method: RequestMethod.get, url: '/'),
        ),
        parserId: '',
      ),
      config: config,
    );
    await _openEditor(context, endpoint);
  }

  Future<void> _delete(BuildContext context, EndpointRule endpoint) async {
    final confirmed = await showCupertinoConfirmDialog(
      context: context,
      title: '删除页面',
      content: '确定删除“${endpoint.name}”吗？',
      confineText: '删除',
      confineTextColor: CupertinoColors.systemRed,
    );
    if (confirmed == true && context.mounted) {
      context.read<RulesEditorController>().removeEndpoint(endpoint);
    }
  }

  Future<void> _showMenu(BuildContext context, EndpointRule endpoint) async {
    final action = await showCupertinoSelectDialog<_EndpointAction>(
      context: context,
      cancelText: '取消',
      items: const [
        SelectTileItem(title: '编辑', value: _EndpointAction.edit),
        SelectTileItem(
          title: '删除',
          value: _EndpointAction.delete,
          destructive: true,
        ),
      ],
    );
    if (!context.mounted) return;
    switch (action) {
      case null:
        return;
      case _EndpointAction.edit:
        await _openEditor(context, endpoint);
      case _EndpointAction.delete:
        await _delete(context, endpoint);
    }
  }
}

class RulesEndpointEditorPage extends StatefulWidget {
  const RulesEndpointEditorPage({
    required this.endpoint,
    required this.parsers,
    required this.endpoints,
    this.editor,
    this.mirrorGroups = const [],
    this.draft,
    this.taken = const {},
    super.key,
  });

  final RulesEditorController? editor;
  final List<MirrorGroup> mirrorGroups;
  final MapEntry<String, AdditionalRequestRule>? draft;
  final Set<String> taken;
  final EndpointRule? endpoint;
  final List<ParserRule> parsers;
  final List<EndpointRule> endpoints;

  @override
  State<RulesEndpointEditorPage> createState() =>
      _RulesEndpointEditorPageState();
}

enum _SourceType { fetch, script, parent, directImage }

enum _BodyType { none, form, text, json }

enum _PaginationType { none, fixed, variable, continuation }

class _RulesEndpointEditorPageState extends State<RulesEndpointEditorPage> {
  late final TextEditingController idController;
  late final TextEditingController nameController;
  late final TextEditingController urlController;
  late final TextEditingController bodyTextController;
  late final TextEditingController pageVariableController;
  late final TextEditingController pageInitialController;
  late final TextEditingController pageStepController;
  late final TextEditingController continuationVariableController;
  late final TextEditingController autocompleteTimeoutController;

  late List<ActionBinding> bindings;
  late EndpointKind kind;
  late _SourceType sourceType;
  bool get usesScript => sourceType == _SourceType.script;
  bool get usesParent => sourceType == _SourceType.parent;
  bool get usesFetch => sourceType == _SourceType.fetch;
  late String pageScript;
  late String icon;
  late bool visible;
  late RequestMethod method;
  String? mirrorGroup;
  MirrorGroup? _group(String? id) => widget.mirrorGroups
      .where((g) => g.id.toLowerCase() == id?.toLowerCase())
      .firstOrNull;
  String _mirrorLabel(String id) {
    if (id.isEmpty) return '默认';
    final group = _group(id);
    return group == null ? '已失效 ($id)' : group.id;
  }

  late String parserId;
  late EndpointCachePolicy cachePolicy;
  late bool idempotent;
  late Map<String, Object?> query;
  late Map<String, Object?> headers;
  late _BodyType bodyType;
  late Map<String, Object?> bodyFields;
  late _PaginationType paginationType;
  late ContinuationTarget continuationTarget;
  late List<EndpointSubpage> subpages;
  late List<EndpointFilter> filters;
  late SelectorScript filterScript;
  String? itemLink;
  String? autocompleteLink;
  late bool searchEnabled;
  String? readerLink;
  String? groupLink;
  late ListDisplayStyle displayStyle;
  double? defaultAspectRatio;

  @override
  void initState() {
    super.initState();
    final endpoint = widget.endpoint;
    bindings = endpoint?.actionBindings ?? const [];
    if (endpoint?.source case FetchEndpointSource(:final additional)) {
      requests.addAll(additional);
    }
    sourceController.text = widget.draft?.key ?? '';
    final request =
        widget.draft?.value.request ??
        switch (endpoint?.source) {
          FetchEndpointSource(:final main) => main.request,
          _ => null,
        };
    idController = TextEditingController(text: endpoint?.id ?? '');
    nameController = TextEditingController(text: endpoint?.name ?? '');
    urlController = TextEditingController(text: request?.url ?? '');
    kind = endpoint?.kind ?? EndpointKind.list;
    switch (endpoint?.source) {
      case ScriptEndpointSource(:final source):
        sourceType = _SourceType.script;
        pageScript = source;
      case DirectImageEndpointSource():
        sourceType = _SourceType.directImage;
        pageScript = '';
      case ParentEndpointSource():
        sourceType = _SourceType.parent;
        pageScript = '';
      case FetchEndpointSource() || null:
        sourceType = _SourceType.fetch;
        pageScript = '';
    }
    subpages = const [];
    filters = const [];
    filterScript = const SelectorScript.output();
    searchEnabled = false;
    icon = endpoint?.icon ?? '';
    visible = endpoint?.visible ?? true;
    mirrorGroup = request?.mirrorGroup;
    method = request?.method ?? RequestMethod.get;
    parserId = switch (endpoint?.source) {
      FetchEndpointSource(:final parserId) ||
      ParentEndpointSource(:final parserId) => parserId,
      _ => '',
    };
    cachePolicy =
        widget.draft?.value.cachePolicy ??
        switch (endpoint?.source) {
          FetchEndpointSource(:final main) => main.cachePolicy,
          _ => EndpointCachePolicy.networkFirst,
        };
    idempotent = request?.idempotent ?? false;
    query = Map.of(request?.query ?? const {});
    headers = Map.of(request?.headers ?? const {});

    final body = request?.body ?? const RequestBodyRule.none();
    switch (body) {
      case NoRequestBodyRule():
        bodyType = _BodyType.none;
        bodyFields = {};
        bodyTextController = TextEditingController();
      case FormRequestBodyRule(:final fields):
        bodyType = _BodyType.form;
        bodyFields = Map.of(fields);
        bodyTextController = TextEditingController();
      case TextRequestBodyRule(:final value):
        bodyType = _BodyType.text;
        bodyFields = {};
        bodyTextController = TextEditingController(text: value);
      case JsonRequestBodyRule(:final value):
        bodyType = _BodyType.json;
        bodyFields = value is Map
            ? value.map((key, value) => MapEntry(key.toString(), value))
            : {'value': value};
        bodyTextController = TextEditingController();
    }

    var autocompleteTimeout = 2000;
    displayStyle = ListDisplayStyle.normal;
    defaultAspectRatio = endpoint?.defaultAspectRatio;
    final PaginationRule pagination;
    switch (endpoint?.config) {
      case ListEndpointConfig config:
        itemLink = config.item;
        autocompleteLink = config.autocomplete;
        searchEnabled = config.search;
        subpages = [...config.subpages];
        filters = [...config.filters];
        filterScript = config.filterScript;
        displayStyle = config.displayStyle;
        pagination = config.pagination;
      case GalleryEndpointConfig config:
        readerLink = config.reader;
        groupLink = config.group;
        pagination = config.pagination;
      case AutocompleteEndpointConfig config:
        autocompleteTimeout = config.timeout;
        pagination = const PaginationRule.none();
      case ReaderEndpointConfig() || null:
        pagination = const PaginationRule.none();
    }
    switch (pagination) {
      case NoPaginationRule():
        paginationType = _PaginationType.none;
        pageVariableController = TextEditingController(text: 'page');
        pageInitialController = TextEditingController(text: '0');
        pageStepController = TextEditingController(text: '1');
        continuationTarget = ContinuationTarget.url;
        continuationVariableController = TextEditingController();
      case FixedPaginationRule(:final variable, :final initial, :final step):
        paginationType = _PaginationType.fixed;
        pageVariableController = TextEditingController(text: variable);
        pageInitialController = TextEditingController(text: '$initial');
        pageStepController = TextEditingController(text: '$step');
        continuationTarget = ContinuationTarget.url;
        continuationVariableController = TextEditingController();
      case VariablePaginationRule(:final variable, :final initial, :final step):
        paginationType = _PaginationType.variable;
        pageVariableController = TextEditingController(text: variable);
        pageInitialController = TextEditingController(text: '$initial');
        pageStepController = TextEditingController(text: '$step');
        continuationTarget = ContinuationTarget.url;
        continuationVariableController = TextEditingController();
      case ContinuationPaginationRule(:final target, :final variable):
        paginationType = _PaginationType.continuation;
        pageVariableController = TextEditingController(text: 'page');
        pageInitialController = TextEditingController(text: '0');
        pageStepController = TextEditingController(text: '1');
        continuationTarget = target;
        continuationVariableController = TextEditingController(
          text: variable ?? '',
        );
    }

    autocompleteTimeoutController = TextEditingController(
      text: '$autocompleteTimeout',
    );
  }

  final requests = <String, AdditionalRequestRule>{};
  final sourceController = TextEditingController();
  late DocumentFormat documentFormat =
      widget.draft?.value.format ??
      switch (widget.endpoint?.source) {
        FetchEndpointSource(:final main) => main.format,
        _ => DocumentFormat.html,
      };
  late bool mandatory = widget.draft!.value.isRequired;
  late RequestTiming timing = widget.draft!.value.timing;

  Future<void> _editRequest([
    MapEntry<String, AdditionalRequestRule>? original,
  ]) async {
    final result = await Navigator.of(context)
        .push<MapEntry<String, AdditionalRequestRule>>(
          CupertinoPageRoute(
            builder: (_) => RulesEndpointEditorPage(
              endpoint: widget.endpoint,
              mirrorGroups: widget.mirrorGroups,
              parsers: widget.parsers,
              endpoints: widget.endpoints,
              taken: {
                'main',
                for (final key in requests.keys)
                  if (key != original?.key) key.toLowerCase(),
              },
              draft:
                  original ??
                  const MapEntry(
                    '',
                    AdditionalRequestRule(
                      format: DocumentFormat.html,
                      request: RequestRule(method: RequestMethod.get, url: ''),
                    ),
                  ),
            ),
          ),
        );
    if (result == null || !mounted) return;
    setState(() {
      requests.remove(original?.key);
      if (result.key.isNotEmpty) requests[result.key] = result.value;
    });
  }

  List<Widget> _requestFields() => [
    const RuleSectionTitle('请求'),
    RuleSelectField(
      label: '文档格式',
      value: documentFormat.name.toUpperCase(),
      onPressed: () => _selectEnum(
        values: DocumentFormat.values,
        selected: documentFormat,
        label: (f) => f.name.toUpperCase(),
        onSelected: (f) => documentFormat = f,
      ),
    ),

    RuleSelectField(
      label: '请求方法',
      value: method.name.toUpperCase(),
      onPressed: () => _selectEnum(
        values: RequestMethod.values,
        selected: method,
        label: (value) => value.name.toUpperCase(),
        onSelected: (value) => method = value,
      ),
    ),
    if (widget.mirrorGroups.isNotEmpty || mirrorGroup != null)
      RuleSelectField(
        label: '镜像组',
        value: _mirrorLabel(mirrorGroup ?? ''),
        onPressed: () => _selectEnum<String>(
          title: '选择镜像组',
          values: ['', for (final group in widget.mirrorGroups) group.id],
          selected: _group(mirrorGroup)?.id ?? '',
          label: _mirrorLabel,
          onSelected: (value) => mirrorGroup = value.isEmpty ? null : value,
        ),
      ),
    RuleTextField(
      label: 'URL',
      controller: urlController,
      onChanged: mirrorGroup == null ? null : (_) => setState(() {}),
    ),
    if (mirrorGroup != null &&
        Uri.tryParse(urlController.text.trim())?.hasAuthority == true)
      const Padding(
        padding: EdgeInsetsDirectional.only(start: 32, bottom: 8),
        child: Text(
          '完整 URL 将使用自身域名',
          style: TextStyle(fontSize: 13, color: CupertinoColors.secondaryLabel),
        ),
      ),
    RuleSelectField(
      label: '缓存策略',
      value: _cacheLabel(cachePolicy),
      onPressed: () => _selectEnum(
        values: EndpointCachePolicy.values,
        selected: cachePolicy,
        label: _cacheLabel,
        onSelected: (value) => cachePolicy = value,
      ),
    ),
    RuleSwitchField(
      label: '允许自动重试非 GET 请求',
      value: idempotent,
      onChanged: (value) => setState(() => idempotent = value),
    ),
    RuleKeyValueEditor(
      label: '查询参数',
      initialValue: query,
      onChanged: (value) => query = value,
    ),
    RuleKeyValueEditor(
      label: '请求头',
      initialValue: headers,
      onChanged: (value) => headers = value,
    ),
    const RuleSectionTitle('请求体'),
    RuleSelectField(
      label: '请求体类型',
      value: _bodyLabel(bodyType),
      onPressed: () => _selectEnum(
        values: _BodyType.values,
        selected: bodyType,
        label: _bodyLabel,
        onSelected: (value) => bodyType = value,
      ),
    ),
    if (bodyType == _BodyType.form || bodyType == _BodyType.json)
      RuleKeyValueEditor(
        key: ValueKey(bodyType),
        label: bodyType == _BodyType.form ? '表单字段' : '对象字段',
        initialValue: bodyFields,
        onChanged: (value) => bodyFields = value,
      ),
    if (bodyType == _BodyType.text)
      RuleTextField(label: '文本内容', controller: bodyTextController, maxLines: 4),
  ];
  Widget _additionalPage() => CupertinoPageScaffold(
    navigationBar: CupertinoNavigationBar(
      middle: const Text('附加请求'),
      trailing: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: _save,
        child: const Text('完成'),
      ),
    ),
    child: RuleFormPage(
      children: [
        RuleTextField(label: '来源名称', controller: sourceController),
        RuleSwitchField(
          label: '必需',
          value: mandatory,
          onChanged: (v) => setState(() => mandatory = v),
        ),
        RuleSwitchField(
          label: '仅首页',
          value: timing == RequestTiming.firstPageOnly,
          onChanged: (v) => setState(
            () => timing = v
                ? RequestTiming.firstPageOnly
                : RequestTiming.everyPage,
          ),
        ),
        ..._requestFields(),
        if (widget.draft!.key.isNotEmpty)
          CupertinoButton(
            onPressed: () =>
                Navigator.of(context).pop(MapEntry('', widget.draft!.value)),
            child: const Text('删除附加请求'),
          ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    if (widget.draft != null) return _additionalPage();
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        middle: Text(_kindLabel(kind)),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          onPressed: _save,
          child: const Text('完成'),
        ),
      ),
      child: CupertinoTabBarView(
        tabs: [
          const CupertinoTab('基础', icon: CupertinoIcons.info),
          if (kind == EndpointKind.list) ...const [
            CupertinoTab('子页面', icon: CupertinoIcons.square_stack),
            CupertinoTab('筛选', icon: CupertinoIcons.line_horizontal_3_decrease),
          ],
          if (kind == EndpointKind.autocomplete)
            const CupertinoTab('设置', icon: CupertinoIcons.gear),
          if (kind != EndpointKind.autocomplete && widget.editor != null)
            const CupertinoTab('动作', icon: CupertinoIcons.bolt),
        ],
        children: [
          RuleFormPage(
            children: [
              const RuleSectionTitle('基本信息'),
              RuleTextField(label: '页面 ID', controller: idController),
              RuleTextField(label: '显示名称', controller: nameController),
              if (_showsInNavigation) ...[
                RuleSelectField(
                  label: '图标',
                  value: icon.isEmpty ? '默认图标' : icon,
                  onPressed: _selectIcon,
                ),
                RuleSwitchField(
                  label: '在导航中显示',
                  value: visible,
                  onChanged: (value) => setState(() => visible = value),
                ),
                RuleSwitchField(
                  label: '启用搜索',
                  value: searchEnabled,
                  onChanged: (value) => setState(() => searchEnabled = value),
                ),
                if (searchEnabled)
                  _linkField('搜索提示页', autocompleteLink, {
                    EndpointKind.autocomplete,
                  }, (value) => autocompleteLink = value),
              ],
              RuleSelectField(
                label: '数据来源',
                value: _sourceLabel(sourceType),
                onPressed: () => _selectEnum(
                  values: [
                    for (final type in _SourceType.values)
                      if (kind == EndpointKind.reader ||
                          type != _SourceType.directImage)
                        type,
                  ],
                  selected: sourceType,
                  label: _sourceLabel,
                  onSelected: (value) {
                    sourceType = value;
                    if (usesParent) paginationType = _PaginationType.none;
                  },
                ),
              ),
              if (usesScript)
                RuleSelectField(
                  label: '页面脚本',
                  value: pageScript.trim().isEmpty ? '未填写' : '已填写',
                  onPressed: _editPageScript,
                ),
              if (kind != EndpointKind.autocomplete) ...[
                const RuleSectionTitle('展示'),
                if (kind == EndpointKind.list)
                  RuleSelectField(
                    label: '展示风格',
                    value: _displayStyleLabel(displayStyle),
                    onPressed: () => _selectEnum(
                      values: ListDisplayStyle.values,
                      selected: displayStyle,
                      label: _displayStyleLabel,
                      onSelected: (value) => displayStyle = value,
                    ),
                  ),
                RuleSelectField(
                  label: '默认图片比例',
                  value:
                      _ratios[defaultAspectRatio] ??
                      _customRatioLabel(defaultAspectRatio!),
                  onPressed: _selectAspectRatio,
                ),
              ],
              if (usesFetch || usesParent)
                RuleSelectField(
                  label: '解析器',
                  value: parserId.isEmpty ? '未选择' : parserId,
                  onPressed: _selectParser,
                ),
              if (usesFetch) ...[
                ..._requestFields(),
                const RuleSectionTitle('附加请求'),
                for (final entry in requests.entries)
                  RuleSelectField(
                    label: entry.key,
                    value: entry.value.format.name.toUpperCase(),
                    onPressed: () => _editRequest(entry),
                  ),
                CupertinoButton(
                  onPressed: () => _editRequest(),
                  child: const Text('添加附加请求'),
                ),
              ],
              if (kind == EndpointKind.list ||
                  kind == EndpointKind.gallery) ...[
                const RuleSectionTitle('分页'),
                RuleSelectField(
                  label: '分页方式',
                  value: _paginationLabel(paginationType),
                  onPressed: () => _selectEnum(
                    values: usesParent
                        ? const [_PaginationType.none]
                        : _PaginationType.values,
                    selected: paginationType,
                    label: _paginationLabel,
                    onSelected: (value) => paginationType = value,
                  ),
                ),
                if (paginationType == _PaginationType.fixed ||
                    paginationType == _PaginationType.variable) ...[
                  RuleTextField(
                    label: '页码变量',
                    controller: pageVariableController,
                  ),
                  RuleTextField(
                    label: '初始页码',
                    controller: pageInitialController,
                    keyboardType: TextInputType.number,
                  ),
                  RuleTextField(
                    label: '递增步长',
                    controller: pageStepController,
                    keyboardType: TextInputType.number,
                  ),
                ],
                if (paginationType == _PaginationType.continuation) ...[
                  RuleSelectField(
                    label: '续页值用途',
                    value: _continuationTargetLabel(continuationTarget),
                    onPressed: () => _selectEnum(
                      values: usesScript
                          ? const [ContinuationTarget.variable]
                          : ContinuationTarget.values,
                      selected: continuationTarget,
                      label: _continuationTargetLabel,
                      onSelected: (value) => continuationTarget = value,
                    ),
                  ),
                  if (continuationTarget == ContinuationTarget.variable)
                    RuleTextField(
                      label: '续页变量',
                      controller: continuationVariableController,
                    ),
                ],
              ],
              if (kind == EndpointKind.list) ...[
                const RuleSectionTitle('页面关联'),
                _linkField('条目打开页面', itemLink, {
                  EndpointKind.gallery,
                  EndpointKind.reader,
                }, (value) => itemLink = value),
              ],
              if (kind == EndpointKind.gallery) ...[
                const RuleSectionTitle('页面关联'),
                _linkField('阅读器页', readerLink, {
                  EndpointKind.reader,
                }, (value) => readerLink = value),
                _linkField('章节页', groupLink, {
                  EndpointKind.gallery,
                }, (value) => groupLink = value),
              ],
            ],
          ),
          if (kind == EndpointKind.list) _buildSubpages(),
          if (kind == EndpointKind.list) _buildFilters(),
          if (kind == EndpointKind.autocomplete) _buildAutocompleteSettings(),
          if (kind != EndpointKind.autocomplete && widget.editor != null)
            ActionBindingsEditor(
              editor: widget.editor!,
              kind: kind,
              bindings: bindings,
              onChanged: (value) => setState(() => bindings = value),
            ),
        ],
      ),
    );
  }

  Widget _buildSubpages() {
    return RuleGroupedPage(
      children: [
        RuleInsetSection(
          addLabel: '添加',
          onAdd: () => _editSubpage(null, const EndpointSubpage()),
          children: [
            for (final entry in subpages.asMap().entries)
              RuleSwipeRow(
                rowKey: ValueKey('subpage-${entry.key}-${entry.value.key}'),
                onDelete: () => _removeSubpage(entry.key),
                child: RuleInsetTile(
                  title: Text(
                    entry.value.name.isEmpty ? '未命名' : entry.value.name,
                  ),
                  subtitle: Text(
                    entry.value.key.isEmpty
                        ? '默认页面'
                        : '{ ${entry.value.key}: ${entry.value.value} }',
                  ),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () => _editSubpage(entry.key, entry.value),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return RuleGroupedPage(
      children: [
        CupertinoListSection.insetGrouped(
          hasLeading: false,
          children: [
            SettingTile(
              title: '脚本',
              trailingText: filterScript is JavaScriptSelectorScript
                  ? '已配置'
                  : '未配置',
              onTap: _editFilterScript,
            ),
          ],
        ),
        RuleInsetSection(
          addLabel: '添加',
          onAdd: () => _editFilter(null, const EndpointFilter()),
          children: [
            for (final entry in filters.asMap().entries)
              RuleSwipeRow(
                rowKey: ValueKey('filter-${entry.key}-${entry.value.key}'),
                onDelete: () => _removeFilter(entry.key),
                child: RuleInsetTile(
                  title: Text(
                    entry.value.name.isEmpty ? '未命名' : entry.value.name,
                  ),
                  subtitle: Text(
                    '${entry.value.key} · ${_filterTypeLabel(entry.value.type)}',
                  ),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () => _editFilter(entry.key, entry.value),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildAutocompleteSettings() {
    return RuleFormPage(
      children: [
        RuleTextField(
          label: '开始搜索时间',
          controller: autocompleteTimeoutController,
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Future<void> _editSubpage(int? index, EndpointSubpage initial) async {
    final value = await showCupertinoDialog<EndpointSubpage>(
      context: context,
      builder: (_) => _SubpageDialog(initialValue: initial),
    );
    if (value == null) return;
    setState(() {
      final items = [...subpages];
      index == null ? items.add(value) : items[index] = value;
      subpages = items;
    });
  }

  void _removeSubpage(int index) {
    setState(() {
      subpages = [...subpages]..removeAt(index);
    });
  }

  Future<void> _editFilter(int? index, EndpointFilter initial) async {
    final value = await showCupertinoDialog<EndpointFilter>(
      context: context,
      builder: (_) => _FilterDialog(initialValue: initial),
    );
    if (value == null) return;
    setState(() {
      final items = [...filters];
      index == null ? items.add(value) : items[index] = value;
      filters = items;
    });
  }

  void _removeFilter(int index) {
    setState(() {
      filters = [...filters]..removeAt(index);
    });
  }

  Future<void> _editPageScript() async {
    final notifier = ValueNotifier(pageScript);
    await Navigator.of(context).push<void>(
      CupertinoPageRoute(builder: (_) => JavaScriptEditor(script: notifier)),
    );
    setState(() => pageScript = notifier.value);
    notifier.dispose();
  }

  Future<void> _editFilterScript() async {
    final source = switch (filterScript) {
      JavaScriptSelectorScript(:final source) => source,
      _ => '',
    };
    final notifier = ValueNotifier(source);
    await Navigator.of(context).push<void>(
      CupertinoPageRoute(builder: (_) => JavaScriptEditor(script: notifier)),
    );
    setState(() {
      filterScript = SelectorScript.javaScript(source: notifier.value);
    });
    notifier.dispose();
  }

  RuleSelectField _linkField(
    String label,
    String? value,
    Set<EndpointKind> targetKinds,
    ValueChanged<String?> onSelected,
  ) {
    return RuleSelectField(
      label: label,
      value: value ?? '无',
      onPressed: () => _selectLink(value, targetKinds, onSelected),
    );
  }

  Future<void> _selectIcon() async {
    final selected = await showCupertinoIconDialog(context);
    if (selected != null) setState(() => icon = selected);
  }

  Future<void> _selectParser() async {
    final parsers = widget.parsers
        .where((parser) => parser.kind == kind)
        .toList();
    final selected = await showCupertinoSelectDialog<String>(
      context: context,
      selectedValue: parserId,
      cancelText: '取消',
      items: [
        SelectTileItem(title: '手动填写 ID', value: ''),
        for (final parser in parsers)
          SelectTileItem(title: parser.id, value: parser.id),
      ],
    );
    if (!mounted || selected == null) return;
    final id = selected.isEmpty
        ? await showCupertinoInputDialog(
            context,
            title: '解析器 ID',
            initialValue: parserId,
          )
        : selected;
    if (mounted && id != null) setState(() => parserId = id.trim());
  }

  Future<void> _selectLink(
    String? selectedValue,
    Set<EndpointKind> targetKinds,
    ValueChanged<String?> onSelected,
  ) async {
    final selected = await showCupertinoSelectDialog<String>(
      context: context,
      selectedValue: selectedValue ?? '',
      cancelText: '取消',
      items: [
        const SelectTileItem(title: '无', value: ''),
        ...widget.endpoints
            .where(
              (endpoint) =>
                  endpoint.id != widget.endpoint?.id &&
                  targetKinds.contains(endpoint.kind),
            )
            .map(
              (endpoint) => SelectTileItem(
                title: '${endpoint.name} (${endpoint.id})',
                value: endpoint.id,
              ),
            ),
      ],
    );
    if (selected != null) {
      setState(() => onSelected(selected.isEmpty ? null : selected));
    }
  }

  static final _ratios = <double?, String>{
    null: '自动',
    1: '1:1',
    3 / 4: '3:4',
    2 / 3: '2:3',
    9 / 16: '9:16',
    4 / 3: '4:3',
    3 / 2: '3:2',
    16 / 9: '16:9',
  };

  String _customRatioLabel(double ratio) {
    for (var h = 1; h <= 100; h++) {
      final w = ratio * h;
      if (w.isFinite && w > 0 && w == w.roundToDouble()) {
        return '${w.toInt()}:$h';
      }
    }
    return '${ratio.toStringAsPrecision(5)}:1';
  }

  Future<void> _selectAspectRatio() async {
    final selected = await showCupertinoSelectDialog<String>(
      context: context,
      title: '默认图片比例',
      message: '图片缺少尺寸时，按宽高比预留空间。自动使用 3:4。',
      cancelText: '取消',
      selectedValue: _ratios[defaultAspectRatio] ?? '自定义',
      items: [
        ..._ratios.values,
        '自定义',
      ].map((label) => SelectTileItem(title: label, value: label)),
    );
    if (selected == null || !mounted) return;
    if (selected == '自定义') {
      final ratio = await showCupertinoDialog<double>(
        context: context,
        builder: (_) => const _AspectRatioDialog(),
      );
      if (mounted && ratio != null) setState(() => defaultAspectRatio = ratio);
    } else {
      setState(
        () => defaultAspectRatio = _ratios.entries
            .firstWhere((e) => e.value == selected)
            .key,
      );
    }
  }

  Future<void> _selectEnum<T>({
    String? title,
    required List<T> values,
    required T selected,
    required String Function(T) label,
    required ValueChanged<T> onSelected,
  }) async {
    final result = await showCupertinoSelectDialog<T>(
      context: context,
      selectedValue: selected,
      title: title,
      cancelText: '取消',
      items: values.map(
        (value) => SelectTileItem(title: label(value), value: value),
      ),
    );
    if (result != null) setState(() => onSelected(result));
  }

  PageRequestRule _request() {
    final body = switch (bodyType) {
      _BodyType.none => const RequestBodyRule.none(),
      _BodyType.form => RequestBodyRule.form(bodyFields),
      _BodyType.text => RequestBodyRule.text(bodyTextController.text),
      _BodyType.json => RequestBodyRule.json(bodyFields),
    };
    return PageRequestRule(
      format: documentFormat,
      cachePolicy: cachePolicy,
      request: RequestRule(
        method: method,
        mirrorGroup: mirrorGroup,
        url: urlController.text.trim(),
        query: query,
        headers: headers,
        body: body,
        idempotent: idempotent,
      ),
    );
  }

  Future<void> _save() async {
    if ((usesFetch || widget.draft != null) &&
        mirrorGroup != null &&
        _group(mirrorGroup) == null) {
      return _showError('镜像组 $mirrorGroup 已失效，请重新选择');
    }
    if (widget.draft != null) {
      final key = sourceController.text.trim();
      if (!sourceNamePattern.hasMatch(key) ||
          widget.taken.contains(key.toLowerCase())) {
        return _showError('来源名称无效、保留或重复');
      }
      if (urlController.text.trim().isEmpty) return _showError('URL 不能为空');
      Navigator.of(context).pop(
        MapEntry(
          key,
          AdditionalRequestRule(
            request: _request().request,
            cachePolicy: cachePolicy,
            format: documentFormat,
            timing: timing,
            isRequired: mandatory,
          ),
        ),
      );
      return;
    }

    final id = idController.text.trim();
    final name = nameController.text.trim();
    if (id.isEmpty || name.isEmpty) {
      await _showError('页面 ID 和显示名称不能为空');
      return;
    }
    if (usesFetch && urlController.text.trim().isEmpty) {
      await _showError('URL 不能为空');
      return;
    }
    if (usesScript && pageScript.trim().isEmpty) {
      await _showError('页面脚本不能为空');
      return;
    }
    if (usesScript &&
        paginationType == _PaginationType.continuation &&
        continuationTarget == ContinuationTarget.url) {
      await _showError('脚本页面不能把续页值写回请求 URL');
      return;
    }
    if (id != widget.endpoint?.id &&
        widget.endpoints.any((endpoint) => endpoint.id == id)) {
      await _showError('页面 ID 已存在');
      return;
    }
    final EndpointConfig config;
    switch (kind) {
      case EndpointKind.list:
        final pagination = _buildPagination();
        if (pagination == null) return;
        config = EndpointConfig.list(
          pagination: pagination,
          item: itemLink,
          search: searchEnabled,
          autocomplete: searchEnabled ? autocompleteLink : null,
          subpages: subpages,
          filters: filters,
          filterScript: filterScript,
          displayStyle: displayStyle,
          defaultAspectRatio: defaultAspectRatio,
        );
      case EndpointKind.gallery:
        final pagination = _buildPagination();
        if (pagination == null) return;
        config = EndpointConfig.gallery(
          pagination: pagination,
          defaultAspectRatio: defaultAspectRatio,
          reader: readerLink,
          group: groupLink,
        );
      case EndpointKind.reader:
        config = EndpointConfig.reader(defaultAspectRatio: defaultAspectRatio);
      case EndpointKind.autocomplete:
        final autocompleteTimeout = int.tryParse(
          autocompleteTimeoutController.text,
        );
        if (autocompleteTimeout == null) {
          await _showError('开始搜索时间必须是数字');
          return;
        }
        config = EndpointConfig.autocomplete(timeout: autocompleteTimeout);
    }
    final endpoint = EndpointRule(
      id: id,
      name: name,
      icon: _showsInNavigation ? icon : '',
      actionBindings: bindings,
      visible: _showsInNavigation && visible,
      source: switch (sourceType) {
        _SourceType.directImage => const EndpointSource.directImage(),
        _SourceType.parent => EndpointSource.parent(parserId: parserId),
        _SourceType.script => EndpointSource.script(source: pageScript),
        _SourceType.fetch => EndpointSource.fetch(
          main: _request(),
          parserId: parserId,
          additional: requests,
        ),
      },
      config: config,
    );
    if (mounted) Navigator.of(context).pop(endpoint);
  }

  PaginationRule? _buildPagination() {
    switch (paginationType) {
      case _PaginationType.none:
        return const PaginationRule.none();
      case _PaginationType.fixed || _PaginationType.variable:
        final initial = int.tryParse(pageInitialController.text);
        final step = int.tryParse(pageStepController.text);
        if (initial == null || step == null) {
          _showError('分页数字格式不正确');
          return null;
        }
        final variable = pageVariableController.text.trim();
        return paginationType == _PaginationType.fixed
            ? PaginationRule.fixed(
                variable: variable,
                initial: initial,
                step: step,
              )
            : PaginationRule.variable(
                variable: variable,
                initial: initial,
                step: step,
              );
      case _PaginationType.continuation:
        return PaginationRule.continuation(
          target: continuationTarget,
          variable: continuationTarget == ContinuationTarget.variable
              ? continuationVariableController.text.trim()
              : null,
        );
    }
  }

  bool get _showsInNavigation => kind == EndpointKind.list;

  Future<void> _showError(String message) => showCupertinoConfirmDialog(
    context: context,
    title: '无法保存',
    content: message,
    showCancel: false,
  );

  @override
  void dispose() {
    for (final controller in [
      sourceController,
      idController,
      nameController,
      urlController,
      bodyTextController,
      pageVariableController,
      pageInitialController,
      pageStepController,
      continuationVariableController,
      autocompleteTimeoutController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }
}

class _NewEndpointDialog extends HookWidget {
  const _NewEndpointDialog();

  @override
  Widget build(BuildContext context) {
    final name = useTextEditingController();
    final kind = useState(EndpointKind.list);
    final nameMissing = useState(false);

    Future<void> selectKind() async {
      final value = await showCupertinoSelectDialog<EndpointKind>(
        context: context,
        title: '类型',
        selectedValue: kind.value,
        cancelText: '取消',
        items: EndpointKind.values.map(
          (value) => SelectTileItem(title: _kindLabel(value), value: value),
        ),
      );
      if (value != null && context.mounted) kind.value = value;
    }

    return CupertinoAlertDialog(
      title: const Text('添加页面'),
      content: Column(
        children: [
          const SizedBox(height: 12),
          RuleTextField(
            label: '名称',
            controller: name,
            autofocus: true,
            onChanged: (_) {
              if (nameMissing.value) nameMissing.value = false;
            },
          ),
          if (nameMissing.value)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '请填写名称',
                  style: TextStyle(
                    color: CupertinoColors.systemRed,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          RuleSelectField(
            label: '类型',
            value: _kindLabel(kind.value),
            onPressed: selectKind,
          ),
        ],
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        CupertinoDialogAction(
          onPressed: () {
            final trimmed = name.text.trim();
            if (trimmed.isEmpty) {
              nameMissing.value = true;
              return;
            }
            Navigator.of(context)
                .pop(_NewEndpoint(name: trimmed, kind: kind.value));
          },
          child: const Text('确定'),
        ),
      ],
    );
  }
}

class _SubpageDialog extends HookWidget {
  const _SubpageDialog({required this.initialValue});

  final EndpointSubpage initialValue;

  @override
  Widget build(BuildContext context) {
    final name = useTextEditingController(text: initialValue.name);
    final key = useTextEditingController(text: initialValue.key);
    final value = useTextEditingController(text: initialValue.value);
    return CupertinoAlertDialog(
      content: Column(
        children: [
          RuleTextField(label: '名称', controller: name),
          RuleTextField(label: 'Key', controller: key),
          RuleTextField(label: 'Value', controller: value),
        ],
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(
            EndpointSubpage(name: name.text, key: key.text, value: value.text),
          ),
          child: const Text('保存'),
        ),
      ],
    );
  }
}

class _FilterDialog extends HookWidget {
  const _FilterDialog({required this.initialValue});

  final EndpointFilter initialValue;

  @override
  Widget build(BuildContext context) {
    final name = useTextEditingController(text: initialValue.name);
    final key = useTextEditingController(text: initialValue.key);
    final defaultValue = useTextEditingController(
      text: initialValue.defaultValue,
    );
    final type = useState(initialValue.type);

    Future<void> selectType() async {
      final value = await showCupertinoSelectDialog<EndpointFilterType>(
        context: context,
        selectedValue: type.value,
        items: EndpointFilterType.values.map(
          (type) => SelectTileItem(title: _filterTypeLabel(type), value: type),
        ),
      );
      if (value != null && context.mounted) type.value = value;
    }

    return CupertinoAlertDialog(
      content: Column(
        children: [
          RuleTextField(label: '名称', controller: name),
          RuleTextField(label: 'Key', controller: key),
          RuleSelectField(
            label: '类型',
            value: _filterTypeLabel(type.value),
            onPressed: selectType,
          ),
          RuleTextField(label: '默认值', controller: defaultValue),
        ],
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(
            EndpointFilter(
              name: name.text,
              key: key.text,
              type: type.value,
              defaultValue: defaultValue.text,
            ),
          ),
          child: const Text('保存'),
        ),
      ],
    );
  }
}

String _kindLabel(EndpointKind kind) => switch (kind) {
  EndpointKind.list => '列表',
  EndpointKind.gallery => '详情',
  EndpointKind.reader => '阅读器',
  EndpointKind.autocomplete => '自动补全',
};

IconData _kindIcon(EndpointKind kind) => switch (kind) {
  EndpointKind.list => CupertinoIcons.list_bullet,
  EndpointKind.gallery => CupertinoIcons.rectangle_grid_2x2,
  EndpointKind.reader => CupertinoIcons.book,
  EndpointKind.autocomplete => CupertinoIcons.search,
};

String _cacheLabel(EndpointCachePolicy policy) => switch (policy) {
  EndpointCachePolicy.networkFirst => '网络优先',
  EndpointCachePolicy.cacheFirst => '缓存优先',
  EndpointCachePolicy.noCache => '不使用缓存',
};

String _bodyLabel(_BodyType type) => switch (type) {
  _BodyType.none => '无',
  _BodyType.form => '表单',
  _BodyType.text => '文本',
  _BodyType.json => '对象',
};

String _displayStyleLabel(ListDisplayStyle style) => switch (style) {
  ListDisplayStyle.normal => '默认',
  ListDisplayStyle.waterfall => '瀑布流',
};

String _paginationLabel(_PaginationType type) => switch (type) {
  _PaginationType.none => '无',
  _PaginationType.fixed => '固定分页',
  _PaginationType.variable => '不固定分页',
  _PaginationType.continuation => '续页标志',
};

String _continuationTargetLabel(ContinuationTarget target) => switch (target) {
  ContinuationTarget.url => '作为下一页 URL',
  ContinuationTarget.variable => '写入请求变量',
};

String _filterTypeLabel(EndpointFilterType type) => switch (type) {
  EndpointFilterType.boolean => '布尔',
  EndpointFilterType.integer => '整数',
  EndpointFilterType.decimal => '小数',
  EndpointFilterType.text => '文本',
};

String _sourceLabel(_SourceType type) => switch (type) {
  _SourceType.fetch => '网络请求',
  _SourceType.script => '脚本',
  _SourceType.parent => '父页面数据',
  _SourceType.directImage => '直接使用条目图片',
};

class _AspectRatioDialog extends HookWidget {
  const _AspectRatioDialog();

  @override
  Widget build(BuildContext context) {
    final width = useTextEditingController();
    final height = useTextEditingController();
    final invalid = useState(false);
    return CupertinoAlertDialog(
      title: const Text('自定义图片比例'),
      content: Column(
        children: [
          const SizedBox(height: 12),
          Row(
            children: [
              for (final field in [(width, '宽'), (height, '高')]) ...[
                if (field.$1 == height) const Text(' : '),
                Expanded(
                  child: CupertinoTextField(
                    controller: field.$1,
                    placeholder: field.$2,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (invalid.value)
            const Text(
              '请输入有效的正数',
              style: TextStyle(color: CupertinoColors.systemRed),
            ),
        ],
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        CupertinoDialogAction(
          onPressed: () {
            final w = double.tryParse(width.text) ?? 0;
            final h = double.tryParse(height.text) ?? 0;
            final ratio = w / h;
            if (w <= 0 || h <= 0 || !ratio.isFinite || ratio <= 0) {
              invalid.value = true;
              return;
            }
            Navigator.pop(context, ratio);
          },
          child: const Text('确定'),
        ),
      ],
    );
  }
}
