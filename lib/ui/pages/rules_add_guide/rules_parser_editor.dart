import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/javascript_editor/editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_inset_list.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_form_fields.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/modal_sheet.dart';
import 'package:catweb/ui/widgets/setting_group.dart';
import 'package:catweb/ui/widgets/tab_bar.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:provider/provider.dart';

import 'rules_image_transformer.dart';

class RulesParserList extends StatelessWidget {
  const RulesParserList({super.key});

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<RulesEditorController>();
    return RuleGroupedPage(
      children: [
        RuleInsetSection(
          hasLeading: true,
          addLabel: '添加',
          onAdd: () => _createParser(context),
          children: [
            for (final parser in editor.definition.parsers)
              RuleSwipeRow(
                rowKey: ValueKey(parser.id),
                onDelete: () => _delete(context, parser),
                child: GestureDetector(
                  onLongPress: () => _showMenu(context, parser),
                  onSecondaryTap: () => _showMenu(context, parser),
                  child: RuleInsetTile(
                    leading: Icon(
                      _kindIcon(parser.kind),
                      size: 22,
                      color: CupertinoColors.label.resolveFrom(context),
                    ),
                    title: Text(parser.name.isEmpty ? parser.id : parser.name),
                    subtitle: Text(_kindLabel(parser.kind)),
                    trailing: const CupertinoListTileChevron(),
                    onTap: () => _openEditor(context, parser),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _createParser(BuildContext context) async {
    final kind = await showCupertinoSelectDialog<EndpointKind>(
      context: context,
      title: '规则类型',
      cancelText: '取消',
      items: EndpointKind.values.map(
        (value) => SelectTileItem(title: _kindLabel(value), value: value),
      ),
    );
    if (kind == null || !context.mounted) return;
    final name = await showCupertinoInputDialog(context, title: '名称');
    if (name == null || !context.mounted) return;
    final parser = ParserRule(
      id: '${kind.name}-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      kind: kind,
    );
    await _openEditor(context, parser, isNew: true);
  }

  Future<void> _openEditor(
    BuildContext context,
    ParserRule parser, {
    bool isNew = false,
  }) async {
    final editor = context.read<RulesEditorController>();
    // Stage shared script edits together with the parser until 完成.
    final transformers = {
      for (final rule in editor.definition.imageTransformers) rule.id: rule,
    };
    final result = await Navigator.of(context).push<ParserRule>(
      CupertinoPageRoute(
        builder: (_) =>
            _ParserEditorPage(parser: parser, transformers: transformers),
      ),
    );
    if (result != null) {
      editor.upsertParser(
        result,
        transformers: transformers.values.toList(),
        previousId: isNew ? null : parser.id,
      );
    }
  }

  Future<void> _showMenu(BuildContext context, ParserRule parser) async {
    final action = await showCupertinoSelectDialog<_ParserAction>(
      context: context,
      cancelText: '取消',
      items: const [
        SelectTileItem(title: '编辑', value: _ParserAction.edit),
        SelectTileItem(
          title: '删除',
          value: _ParserAction.delete,
          destructive: true,
        ),
      ],
    );
    if (!context.mounted) return;
    switch (action) {
      case null:
        return;
      case _ParserAction.edit:
        await _openEditor(context, parser);
      case _ParserAction.delete:
        await _delete(context, parser);
    }
  }

  Future<void> _delete(BuildContext context, ParserRule parser) async {
    final editor = context.read<RulesEditorController>();
    editor.removeParser(parser);
  }
}

enum _ParserAction { edit, delete }

class _ParserEditorPage extends StatefulWidget {
  const _ParserEditorPage({required this.parser, required this.transformers});

  final Map<String, ImageTransformerRule> transformers;

  final ParserRule parser;

  @override
  State<_ParserEditorPage> createState() => _ParserEditorPageState();
}

class _ParserEditorPageState extends State<_ParserEditorPage> {
  late ParserRule parser;
  @override
  void initState() {
    super.initState();
    parser = widget.parser;
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        middle: const Text('规则'),
        border: const Border(),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          onPressed: () => Navigator.of(context).pop(parser),
          child: const Text('完成'),
        ),
      ),
      child: CupertinoTabBarView(
        tabs: const [
          CupertinoTab('基础规则', icon: CupertinoIcons.list_bullet),
          CupertinoTab('附加字段', icon: CupertinoIcons.plus_rectangle),
        ],
        children: [_buildSelectorGroups(), _buildExtras()],
      ),
    );
  }

  Widget _buildSelectorGroups() {
    return ListView(
      children: [
        for (final section in _sectionsFor(parser.kind))
          CupertinoListSection.insetGrouped(
            hasLeading: false,
            header: SettingGroupTitle(section.title),
            children: [
              for (final field in section.fields)
                switch (field) {
                  _SelectorField() => _SelectorTile(
                    title: field.label,
                    selector:
                        parser.config.selectors[field.key] ??
                        const SelectorRule(),
                    onlySelector: field.onlySelector,
                    onChanged: (value) => _updateSelector(field.key, value),
                  ),
                  _ImageGroup() => _imageTile(field),
                },
            ],
          ),
      ],
    );
  }

  Widget _imageTile(_ImageGroup group) {
    final config = parser.config;
    final url = config.selectors[group.urlKey] ?? const SelectorRule();
    final configured =
        config.imageTransforms.containsKey(group.key) ||
        group.fields.any(
          (field) => config.selectors[field.key]?.isEmpty == false,
        );
    return _SummaryTile(
      title: group.label,
      summary: !url.isEmpty
          ? _selectorSummary(url)
          : configured
          ? '已设置'
          : '未设置',
      isEmpty: !configured,
      onTap: () => Navigator.of(context).push<void>(
        CupertinoPageRoute(
          builder: (_) => _ImageSettingsPage(
            group: group,
            initialConfig: config,
            transformers: widget.transformers,
            onChanged: (value) =>
                setState(() => parser = parser.copyWith(config: value)),
          ),
        ),
      ),
    );
  }

  Widget _buildExtras() {
    final extras = parser.config.extras;
    return RuleGroupedPage(
      children: [
        RuleInsetSection(
          addLabel: '添加规则',
          onAdd: _addExtra,
          children: [
            for (var index = 0; index < extras.length; index++)
              RuleSwipeRow(
                rowKey: ValueKey('extra-$index-${extras[index].id}'),
                onDelete: () => _deleteExtra(index),
                child: RuleInsetTile(
                  title: Text(extras[index].id),
                  subtitle: Text(extras[index].lifetime.label),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () => _editExtra(index),
                ),
              ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          hasLeading: false,
          children: [
            CupertinoListTile.notched(
              title: const Text('脚本'),
              additionalInfo: Text(
                parser.config.postProcessScript.trim().isEmpty ? '未配置' : '已配置',
              ),
              trailing: const CupertinoListTileChevron(),
              onTap: _editPostProcessScript,
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _editPostProcessScript() async {
    final script = ValueNotifier(parser.config.postProcessScript);
    await Navigator.of(context).push<void>(
      CupertinoPageRoute(builder: (_) => JavaScriptEditor(script: script)),
    );
    if (mounted) {
      setState(() {
        parser = parser.copyWith(
          config: parser.config.copyWith(postProcessScript: script.value),
        );
      });
    }
    script.dispose();
  }

  void _updateSelector(String key, SelectorRule value) {
    setState(
      () => parser = parser.copyWith(
        config: parser.config.copyWith(
          selectors: {...parser.config.selectors, key: value},
        ),
      ),
    );
  }

  Future<void> _addExtra() async {
    final id = await showCupertinoInputDialog(context, title: '规则 ID');
    if (id == null || id.trim().isEmpty) return;
    setState(() {
      parser = parser.copyWith(
        config: parser.config.copyWith(
          extras: [
            ...parser.config.extras,
            ExtraSelectorRule(id: id.trim(), selector: const SelectorRule()),
          ],
        ),
      );
    });
  }

  Future<void> _editExtra(int index) async {
    final result = await Navigator.of(context).push<ExtraSelectorRule>(
      CupertinoPageRoute(
        builder: (_) =>
            _ExtraSelectorEditor(extra: parser.config.extras[index]),
      ),
    );
    if (result == null) return;
    setState(() {
      final extras = [...parser.config.extras]..[index] = result;
      parser = parser.copyWith(config: parser.config.copyWith(extras: extras));
    });
  }

  void _deleteExtra(int index) {
    setState(() {
      final extras = [...parser.config.extras]..removeAt(index);
      parser = parser.copyWith(config: parser.config.copyWith(extras: extras));
    });
  }
}

class _ImageSettingsPage extends StatefulWidget {
  const _ImageSettingsPage({
    required this.group,
    required this.initialConfig,
    required this.transformers,
    required this.onChanged,
  });

  final _ImageGroup group;
  final ParserConfig initialConfig;
  final Map<String, ImageTransformerRule> transformers;
  final ValueChanged<ParserConfig> onChanged;

  @override
  State<_ImageSettingsPage> createState() => _ImageSettingsPageState();
}

class _ImageSettingsPageState extends State<_ImageSettingsPage> {
  late ParserConfig config = widget.initialConfig;

  void update(ParserConfig next) {
    setState(() => config = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final transformers = widget.transformers;
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(middle: Text(group.label)),
      child: SafeArea(
        child: ListView(
          children: [
            CupertinoListSection.insetGrouped(
              hasLeading: false,
              children: [
                for (final field in group.fields)
                  _SelectorTile(
                    title: field.label,
                    selector:
                        config.selectors[field.key] ?? const SelectorRule(),
                    onlySelector: false,
                    onChanged: (value) => update(
                      config.copyWith(
                        selectors: {...config.selectors, field.key: value},
                      ),
                    ),
                  ),
                ImageTransformTile(
                  rules: transformers.values.toList(),
                  id: config.imageTransforms[group.key],
                  onChanged: (rule) {
                    final bindings = {...config.imageTransforms};
                    if (rule == null) {
                      bindings.remove(group.key);
                    } else {
                      transformers[rule.id] = rule;
                      bindings[group.key] = rule.id;
                    }
                    update(config.copyWith(imageTransforms: bindings));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectorTile extends StatelessWidget {
  const _SelectorTile({
    required this.title,
    required this.selector,
    required this.onChanged,
    required this.onlySelector,
  });

  final String title;
  final SelectorRule selector;
  final ValueChanged<SelectorRule> onChanged;
  final bool onlySelector;

  @override
  Widget build(BuildContext context) {
    return _SummaryTile(
      title: title,
      summary: _selectorSummary(selector),
      isEmpty: selector.isEmpty,
      onTap: () async {
        final result = await showCupertinoModalSheet<SelectorRule>(
          context: context,
          builder: (_) => _SelectorEditorPage(
            title: title,
            initialValue: selector,
            onlySelector: onlySelector,
          ),
        );
        if (result != null) onChanged(result);
      },
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.title,
    required this.summary,
    required this.isEmpty,
    required this.onTap,
  });

  final String title;
  final String summary;
  final bool isEmpty;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CupertinoListTile.notched(
      title: Text(title),
      additionalInfo: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 180),
        child: Text(
          summary,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isEmpty
                ? CupertinoColors.tertiaryLabel.resolveFrom(context)
                : CupertinoColors.secondaryLabel.resolveFrom(context),
          ),
        ),
      ),
      trailing: const CupertinoListTileChevron(),
      onTap: onTap,
    );
  }
}

String _selectorSummary(SelectorRule selector) {
  if (selector.isEmpty) return '未设置';
  if (selector.queryType == SelectorQueryType.self) return 'self';
  if (selector.selector.isNotEmpty) return selector.selector;
  if (selector.defaultValue.isNotEmpty) return selector.defaultValue;
  return '已设置';
}

class _SelectorEditorPage extends StatefulWidget {
  const _SelectorEditorPage({
    required this.title,
    required this.initialValue,
    this.onlySelector = false,
  });

  final String title;
  final SelectorRule initialValue;
  final bool onlySelector;

  @override
  State<_SelectorEditorPage> createState() => _SelectorEditorPageState();
}

class _SelectorEditorPageState extends State<_SelectorEditorPage> {
  late final TextEditingController sourceController;
  late final TextEditingController selectorController;
  late final TextEditingController parameterController;
  late final TextEditingController regexController;
  late final TextEditingController replaceController;
  late final TextEditingController defaultController;
  late final TextEditingController scriptController;
  late SelectorQueryType queryType;
  late SelectorFunctionType function;
  late _ScriptType scriptType;
  late Map<String, String> replacementValues;

  @override
  void initState() {
    super.initState();
    final value = widget.initialValue;
    sourceController = TextEditingController(text: value.source);
    selectorController = TextEditingController(text: value.selector);
    parameterController = TextEditingController(text: value.parameter);
    regexController = TextEditingController(text: value.regex);
    replaceController = TextEditingController(text: value.replace);
    defaultController = TextEditingController(text: value.defaultValue);
    queryType = value.queryType;
    function = value.function;
    switch (value.script) {
      case OutputSelectorScript():
        scriptType = _ScriptType.output;
        scriptController = TextEditingController();
        replacementValues = {};
      case ReplaceSelectorScript(:final values):
        scriptType = _ScriptType.replace;
        scriptController = TextEditingController();
        replacementValues = Map.of(values);
      case JavaScriptSelectorScript(:final source):
        scriptType = _ScriptType.javaScript;
        scriptController = TextEditingController(text: source);
        replacementValues = {};
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        automaticallyImplyLeading: false,
        middle: Text(widget.title),
        transitionBetweenRoutes: false,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          onPressed: _save,
          child: const Text(
            '完成',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      child: RuleFormPage(
        children: [
          RuleTextField(label: '来源名称', controller: sourceController),
          if (queryType != SelectorQueryType.self)
            RuleTextField(
              label: '选择器',
              controller: selectorController,
              minLines: 3,
              maxLines: 3,
            ),
          RuleSelectField(
            label: '类型',
            value: _queryTypeLabel(queryType),
            onPressed: _selectQueryType,
          ),
          if (!widget.onlySelector) ...[
            RuleSelectField(
              label: '函数',
              value: _functionLabel(function),
              onPressed: _selectFunction,
            ),
            if (function == SelectorFunctionType.attribute)
              RuleTextField(label: '参数', controller: parameterController),
            RuleTextField(label: '正则', controller: regexController),
            RuleTextField(label: '替换', controller: replaceController),
            RuleTextField(label: '默认值', controller: defaultController),
            RuleSelectField(
              label: '脚本',
              value: _scriptTypeLabel(scriptType),
              onPressed: _selectScriptType,
            ),
          ],
          if (!widget.onlySelector && scriptType == _ScriptType.javaScript)
            RuleSelectField(
              label: '编辑脚本',
              value: scriptController.text.isEmpty ? '未配置' : '已配置',
              onPressed: _openJavaScriptEditor,
            ),
          if (!widget.onlySelector && scriptType == _ScriptType.replace)
            _ReplacementEditor(
              initialValue: replacementValues,
              onChanged: (value) => replacementValues = value,
            ),
        ],
      ),
    );
  }

  Future<void> _selectQueryType() async {
    final value = await showCupertinoSelectDialog<SelectorQueryType>(
      context: context,
      selectedValue: queryType,
      items: SelectorQueryType.values.map(
        (value) => SelectTileItem(title: _queryTypeLabel(value), value: value),
      ),
    );
    if (value != null) setState(() => queryType = value);
  }

  Future<void> _selectFunction() async {
    final value = await showCupertinoSelectDialog<SelectorFunctionType>(
      context: context,
      selectedValue: function,
      items: SelectorFunctionType.values.map(
        (value) => SelectTileItem(title: _functionLabel(value), value: value),
      ),
    );
    if (value != null) setState(() => function = value);
  }

  Future<void> _selectScriptType() async {
    final value = await showCupertinoSelectDialog<_ScriptType>(
      context: context,
      selectedValue: scriptType,
      items: _ScriptType.values.map(
        (value) => SelectTileItem(title: _scriptTypeLabel(value), value: value),
      ),
    );
    if (value != null) setState(() => scriptType = value);
  }

  Future<void> _openJavaScriptEditor() async {
    final script = ValueNotifier(scriptController.text);
    await Navigator.of(context).push<void>(
      CupertinoPageRoute(builder: (_) => JavaScriptEditor(script: script)),
    );
    scriptController.text = script.value;
    script.dispose();
    if (mounted) setState(() {});
  }

  void _save() {
    final name = sourceController.text.trim();
    final script = switch (scriptType) {
      _ScriptType.output => const SelectorScript.output(),
      _ScriptType.replace => SelectorScript.replace(values: replacementValues),
      _ScriptType.javaScript => SelectorScript.javaScript(
        source: scriptController.text,
      ),
    };
    Navigator.of(context).pop(
      SelectorRule(
        source: name.isEmpty ? null : name,
        selector: queryType == SelectorQueryType.self
            ? ''
            : selectorController.text,
        queryType: queryType,
        function: function,
        parameter: parameterController.text,
        regex: regexController.text,
        replace: replaceController.text,
        defaultValue: defaultController.text,
        script: script,
      ),
    );
  }

  @override
  void dispose() {
    for (final controller in [
      sourceController,
      selectorController,
      parameterController,
      regexController,
      replaceController,
      defaultController,
      scriptController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }
}

class _ReplacementEditor extends HookWidget {
  const _ReplacementEditor({
    required this.initialValue,
    required this.onChanged,
  });

  final Map<String, String> initialValue;
  final ValueChanged<Map<String, String>> onChanged;

  @override
  Widget build(BuildContext context) {
    final initialValues = useMemoized(
      () => Map<String, String>.of(initialValue),
    );
    final values = useState(initialValues);
    final accent = CupertinoTheme.of(context).primaryColor;

    Future<void> add() async {
      final key = await showCupertinoInputDialog(context, title: '匹配值');
      if (key == null || key.isEmpty || !context.mounted) return;
      final value = await showCupertinoInputDialog(context, title: '替换值');
      if (value == null || !context.mounted) return;
      final next = {...values.value, key: value};
      values.value = next;
      onChanged(Map.of(next));
    }

    Future<void> edit(String key, String current) async {
      final value = await showCupertinoInputDialog(
        context,
        title: '替换值',
        initialValue: current,
      );
      if (value == null || !context.mounted) return;
      final next = {...values.value, key: value};
      values.value = next;
      onChanged(Map.of(next));
    }

    return CupertinoListSection.insetGrouped(
      hasLeading: false,
      header: const SettingGroupTitle(
        '替换表',
        inset: SettingGroupTitle.baseRowInset,
      ),
      children: [
        for (final entry in values.value.entries)
          CupertinoListTile(
            title: Text(entry.key),
            additionalInfo: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Text(
                entry.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            trailing: const CupertinoListTileChevron(),
            onTap: () => edit(entry.key, entry.value),
          ),
        CupertinoListTile(
          title: Text('添加', style: TextStyle(color: accent)),
          onTap: add,
        ),
      ],
    );
  }
}

class _ExtraSelectorEditor extends HookWidget {
  const _ExtraSelectorEditor({required this.extra});

  final ExtraSelectorRule extra;

  @override
  Widget build(BuildContext context) {
    final current = useState(extra);
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        middle: Text(current.value.id),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          onPressed: () => Navigator.of(context).pop(current.value),
          child: const Text('完成'),
        ),
      ),
      child: SafeArea(
        child: ListView(
          children: [
            CupertinoListSection.insetGrouped(
              hasLeading: false,
              children: [
                CupertinoListTile.notched(
                  title: const Text('保存范围'),
                  additionalInfo: Text(current.value.lifetime.label),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () async {
                    final lifetime =
                        await showCupertinoSelectDialog<VariableLifetime>(
                          context: context,
                          title: '保存范围',
                          selectedValue: current.value.lifetime,
                          items: VariableLifetime.values.map(
                            (value) => SelectTileItem(
                              title: value.label,
                              value: value,
                            ),
                          ),
                        );
                    if (lifetime != null) {
                      current.value = current.value.copyWith(
                        lifetime: lifetime,
                      );
                    }
                  },
                ),
                _SelectorTile(
                  title: '选择器',
                  selector: current.value.selector,
                  onlySelector: false,
                  onChanged: (value) =>
                      current.value = current.value.copyWith(selector: value),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _ScriptType { output, replace, javaScript }

class _SelectorSection {
  const _SelectorSection(this.title, this.fields);

  final String title;
  final List<_ParserField> fields;
}

sealed class _ParserField {
  const _ParserField(this.key, this.label);

  final String key;
  final String label;
}

class _ImageGroup extends _ParserField {
  const _ImageGroup(super.key, super.label);

  String get urlKey => '$key.url';

  List<_SelectorField> get fields => [
    _SelectorField(urlKey, '地址'),
    if (key != ParserSelectorKey.preview)
      _SelectorField('$key.cacheKey', '缓存键'),
    _SelectorField('$key.width', '宽度'),
    _SelectorField('$key.height', '高度'),
    _SelectorField('$key.x', 'X 偏移'),
    _SelectorField('$key.y', 'Y 偏移'),
    _SelectorField('$key.processingContext', '图片处理参数'),
  ];
}

class _SelectorField extends _ParserField {
  const _SelectorField(super.key, super.label, {this.onlySelector = false});

  final bool onlySelector;
}

List<_SelectorSection> _sectionsFor(EndpointKind kind) => switch (kind) {
  EndpointKind.list => _listSections,
  EndpointKind.gallery => _gallerySections,
  EndpointKind.reader => _readerSections,
  EndpointKind.autocomplete => _autocompleteSections,
};

const _listSections = [
  _SelectorSection('基础信息', [
    _SelectorField(ParserSelectorKey.item, '项目选择器'),
    _SelectorField(
      ParserSelectorKey.parentData,
      '传给子页面的数据',
      onlySelector: true,
    ),
  ]),
  _SelectorSection('信息设置', [
    _SelectorField(ParserSelectorKey.idCode, 'idCode'),
    _SelectorField(ParserSelectorKey.title, '标题'),
    _SelectorField(ParserSelectorKey.subtitle, '副标题'),
    _SelectorField(ParserSelectorKey.uploadTime, '上传时间'),
    _SelectorField(ParserSelectorKey.rating, '评分'),
    _SelectorField(ParserSelectorKey.imageCount, '面数'),
    _SelectorField(ParserSelectorKey.language, '语言'),
    _ImageGroup(ParserSelectorKey.preview, '封面'),
  ]),
  _SelectorSection('标签', [
    _SelectorField(ParserSelectorKey.tag, '标签选择器', onlySelector: true),
    _SelectorField(ParserSelectorKey.tagText, '标签文本'),
    _SelectorField(ParserSelectorKey.tagCategory, '标签类型'),
    _SelectorField(ParserSelectorKey.tagColor, '标签颜色'),
  ]),
  _SelectorSection('徽章', [
    _SelectorField(ParserSelectorKey.badge, '徽章选择器', onlySelector: true),
    _SelectorField(ParserSelectorKey.badgeText, '徽章文本'),
    _SelectorField(ParserSelectorKey.badgeCategory, '徽章类型'),
    _SelectorField(ParserSelectorKey.badgeColor, '徽章颜色'),
  ]),
  _SelectorSection('索引', [
    _SelectorField(ParserSelectorKey.nextPage, '下一页地址'),
    _SelectorField(ParserSelectorKey.totalCount, '总项目'),
    _SelectorField(ParserSelectorKey.countPerPage, '每页数量'),
    _SelectorField(ParserSelectorKey.pageCount, '总页数'),
  ]),
  _SelectorSection('标志位', [
    _SelectorField(ParserSelectorKey.success, '请求成功'),
    _SelectorField(ParserSelectorKey.failure, '请求失败'),
  ]),
];

const _gallerySections = [
  _SelectorSection('基础设置', [
    _SelectorField(ParserSelectorKey.title, '标题'),
    _SelectorField(ParserSelectorKey.subtitle, '副标题'),
    _SelectorField(ParserSelectorKey.uploadTime, '上传时间'),
    _SelectorField(ParserSelectorKey.rating, '评分'),
    _SelectorField(ParserSelectorKey.language, '语言'),
    _SelectorField(ParserSelectorKey.description, '描述'),
    _SelectorField(ParserSelectorKey.imageCount, '图片数量'),
    _SelectorField(ParserSelectorKey.pageCount, '总页数'),
    _SelectorField(ParserSelectorKey.countPerPage, '每页图片数'),
    _ImageGroup(ParserSelectorKey.cover, '封面'),
  ]),
  _SelectorSection('标签', [
    _SelectorField(ParserSelectorKey.tag, '标签选择器', onlySelector: true),
    _SelectorField(ParserSelectorKey.tagText, '标签内容'),
    _SelectorField(ParserSelectorKey.tagColor, '标签颜色'),
    _SelectorField(ParserSelectorKey.tagCategory, '标签分类'),
  ]),
  _SelectorSection('徽章', [
    _SelectorField(ParserSelectorKey.badge, '徽章选择器', onlySelector: true),
    _SelectorField(ParserSelectorKey.badgeText, '徽章文本'),
    _SelectorField(ParserSelectorKey.badgeCategory, '徽章分类'),
    _SelectorField(ParserSelectorKey.badgeColor, '徽章颜色'),
  ]),
  _SelectorSection('评论', [
    _SelectorField(ParserSelectorKey.comment, '评论项目', onlySelector: true),
    _SelectorField(ParserSelectorKey.commentContent, '评论内容'),
    _SelectorField(ParserSelectorKey.commentUsername, '用户名'),
    _SelectorField(ParserSelectorKey.commentTime, '评论时间'),
    _SelectorField(ParserSelectorKey.commentScore, '评论评分'),
    _ImageGroup('comment.avatar', '评论头像'),
  ]),
  _SelectorSection('缩略图', [
    _SelectorField(ParserSelectorKey.thumbnail, '缩略图选择器', onlySelector: true),
    _SelectorField(ParserSelectorKey.thumbnailTarget, '缩略图目标'),
    _SelectorField(
      ParserSelectorKey.thumbnailParentData,
      '传给子页面的数据',
      onlySelector: true,
    ),
    _ImageGroup(ParserSelectorKey.thumbnail, '缩略图设置'),
  ]),
  _SelectorSection('章节', [
    _SelectorField(ParserSelectorKey.group, '章节选择器', onlySelector: true),
    _SelectorField(ParserSelectorKey.groupTarget, '章节目标'),
    _SelectorField(ParserSelectorKey.groupTitle, '章节标题'),
    _SelectorField(ParserSelectorKey.groupImageCount, '章节张数'),
    _SelectorField(
      ParserSelectorKey.groupParentData,
      '传给子页面的数据',
      onlySelector: true,
    ),
    _ImageGroup(ParserSelectorKey.group, '章节封面'),
  ]),
  _SelectorSection('元数据', [
    _SelectorField(ParserSelectorKey.nextPage, '下一页'),
    _SelectorField(ParserSelectorKey.success, '成功标志'),
    _SelectorField(ParserSelectorKey.failure, '失败标志'),
  ]),
];

const _readerSections = [
  _SelectorSection('图片设置', [
    _ImageGroup(ParserSelectorKey.image, '图片'),
    _ImageGroup(ParserSelectorKey.largerImage, '大图'),
    _ImageGroup(ParserSelectorKey.rawImage, '原图'),
  ]),
  _SelectorSection('图片信息', [
    _SelectorField(ParserSelectorKey.rating, '级别'),
    _SelectorField(ParserSelectorKey.score, '评分'),
    _SelectorField(ParserSelectorKey.source, '来源'),
    _SelectorField(ParserSelectorKey.uploadTime, '上传时间'),
  ]),
  _SelectorSection('标签', [
    _SelectorField(ParserSelectorKey.tag, '标签选择器', onlySelector: true),
    _SelectorField(ParserSelectorKey.tagText, '标签内容'),
    _SelectorField(ParserSelectorKey.tagColor, '标签颜色'),
    _SelectorField(ParserSelectorKey.tagCategory, '标签分类'),
  ]),
  _SelectorSection('徽章', [
    _SelectorField(ParserSelectorKey.badge, '徽章选择器', onlySelector: true),
    _SelectorField(ParserSelectorKey.badgeText, '徽章文本'),
    _SelectorField(ParserSelectorKey.badgeCategory, '徽章分类'),
    _SelectorField(ParserSelectorKey.badgeColor, '徽章颜色'),
  ]),
  _SelectorSection('评论', [
    _SelectorField(ParserSelectorKey.comment, '评论项目', onlySelector: true),
    _SelectorField(ParserSelectorKey.commentContent, '评论内容'),
    _SelectorField(ParserSelectorKey.commentUsername, '用户名'),
    _SelectorField(ParserSelectorKey.commentTime, '评论时间'),
    _SelectorField(ParserSelectorKey.commentScore, '评论评分'),
    _ImageGroup('comment.avatar', '评论头像'),
  ]),
  _SelectorSection('标志位', [
    _SelectorField(ParserSelectorKey.success, '请求成功'),
    _SelectorField(ParserSelectorKey.failure, '请求失败'),
  ]),
];

const _autocompleteSections = [
  _SelectorSection('基础信息', [
    _SelectorField(ParserSelectorKey.item, '项目选择器'),
    _SelectorField(ParserSelectorKey.title, '标题'),
    _SelectorField(ParserSelectorKey.subtitle, '副标题'),
    _SelectorField(ParserSelectorKey.complete, '补全内容'),
    _SelectorField(ParserSelectorKey.success, '请求成功'),
    _SelectorField(ParserSelectorKey.failure, '请求失败'),
  ]),
];

String _kindLabel(EndpointKind kind) => switch (kind) {
  EndpointKind.list => '列表页',
  EndpointKind.gallery => '详情页',
  EndpointKind.reader => '图片页',
  EndpointKind.autocomplete => '补全页',
};

IconData _kindIcon(EndpointKind kind) => switch (kind) {
  EndpointKind.list => CupertinoIcons.list_bullet,
  EndpointKind.gallery => CupertinoIcons.photo,
  EndpointKind.reader => CupertinoIcons.book,
  EndpointKind.autocomplete => CupertinoIcons.search,
};

String _queryTypeLabel(SelectorQueryType type) => switch (type) {
  SelectorQueryType.self => 'self',
  SelectorQueryType.css => 'css',
  SelectorQueryType.xpath => 'xpath',
  SelectorQueryType.jsonPath => 'jsonPath',
};

String _functionLabel(SelectorFunctionType type) => switch (type) {
  SelectorFunctionType.text => 'text',
  SelectorFunctionType.attribute => 'attr',
  SelectorFunctionType.raw => 'raw',
};

String _scriptTypeLabel(_ScriptType type) => switch (type) {
  _ScriptType.output => '输出',
  _ScriptType.replace => '替换',
  _ScriptType.javaScript => 'Js脚本',
};
