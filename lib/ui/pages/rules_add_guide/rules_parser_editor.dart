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
    final result = await Navigator.of(context).push<ParserRule>(
      CupertinoPageRoute(builder: (_) => _ParserEditorPage(parser: parser)),
    );
    if (result != null) {
      editor.upsertParser(result, previousId: isNew ? null : parser.id);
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
    if (!editor.removeParser(parser)) {
      await showCupertinoConfirmDialog(
        context: context,
        content: '无法删除，仍有页面正在使用此解析器。',
        showCancel: false,
      );
    }
  }
}

enum _ParserAction { edit, delete }

class _ParserEditorPage extends StatefulWidget {
  const _ParserEditorPage({required this.parser});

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
        CupertinoListSection.insetGrouped(
          hasLeading: false,
          children: [
            CupertinoListTile.notched(
              title: const Text('文档格式'),
              additionalInfo: Text(parser.config.format.name.toUpperCase()),
              trailing: const CupertinoListTileChevron(),
              onTap: _selectFormat,
            ),
          ],
        ),
        for (final section in _sectionsFor(parser.kind))
          CupertinoListSection.insetGrouped(
            hasLeading: false,
            header: SettingGroupTitle(section.title),
            children: [
              for (final field in section.fields)
                _SelectorTile(
                  title: field.label,
                  selector:
                      parser.config.selectors[field.key] ??
                      parser.config.emptySelector,
                  format: parser.config.format,
                  onlySelector: field.onlySelector,
                  onChanged: (value) => _updateSelector(field.key, value),
                ),
            ],
          ),
      ],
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

  Future<void> _selectFormat() async {
    final format = await showCupertinoSelectDialog<DocumentFormat>(
      context: context,
      selectedValue: parser.config.format,
      items: DocumentFormat.values.map(
        (value) =>
            SelectTileItem(title: value.name.toUpperCase(), value: value),
      ),
    );
    if (format == null || format == parser.config.format || !mounted) return;
    final allowed = ParserConfig(format: format).allowedQueries;
    final incompatible = [
      ...parser.config.selectors.values,
      ...parser.config.extras.map((e) => e.selector),
    ].any((rule) => !rule.isEmpty && !allowed.contains(rule.queryType));
    setState(
      () => parser = parser.copyWith(config: parser.config.withFormat(format)),
    );
    if (incompatible) {
      await showCupertinoConfirmDialog(
        context: context,
        content: '不兼容的选择器已清空，请按新格式重新填写。',
        showCancel: false,
      );
    }
  }

  void _updateSelector(String key, SelectorRule value) {
    setState(() {
      parser = parser.copyWith(
        config: parser.config.copyWith(
          selectors: {...parser.config.selectors, key: value},
        ),
      );
    });
  }

  Future<void> _addExtra() async {
    final id = await showCupertinoInputDialog(context, title: '规则 ID');
    if (id == null || id.trim().isEmpty) return;
    setState(() {
      parser = parser.copyWith(
        config: parser.config.copyWith(
          extras: [
            ...parser.config.extras,
            ExtraSelectorRule(
              id: id.trim(),
              selector: parser.config.emptySelector,
            ),
          ],
        ),
      );
    });
  }

  Future<void> _editExtra(int index) async {
    final result = await Navigator.of(context).push<ExtraSelectorRule>(
      CupertinoPageRoute(
        builder: (_) => _ExtraSelectorEditor(
          extra: parser.config.extras[index],
          format: parser.config.format,
        ),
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

class _SelectorTile extends StatelessWidget {
  const _SelectorTile({
    required this.title,
    required this.selector,
    required this.onChanged,
    required this.onlySelector,
    required this.format,
  });

  final String title;
  final SelectorRule selector;
  final ValueChanged<SelectorRule> onChanged;
  final DocumentFormat format;
  final bool onlySelector;

  @override
  Widget build(BuildContext context) {
    final summary = _selectorSummary(selector);
    return CupertinoListTile.notched(
      title: Text(title),
      additionalInfo: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 180),
        child: Text(
          summary,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selector.isEmpty
                ? CupertinoColors.tertiaryLabel.resolveFrom(context)
                : CupertinoColors.secondaryLabel.resolveFrom(context),
          ),
        ),
      ),
      trailing: const CupertinoListTileChevron(),
      onTap: () async {
        final result = await showCupertinoModalSheet<SelectorRule>(
          context: context,
          builder: (_) => _SelectorEditorPage(
            title: title,
            initialValue: selector,
            onlySelector: onlySelector,
            format: format,
          ),
        );
        if (result != null) onChanged(result);
      },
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
    required this.format,
  });

  final String title;
  final SelectorRule initialValue;
  final DocumentFormat format;
  final bool onlySelector;

  @override
  State<_SelectorEditorPage> createState() => _SelectorEditorPageState();
}

class _SelectorEditorPageState extends State<_SelectorEditorPage> {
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
      items: ParserConfig(format: widget.format).allowedQueries.map(
        (value) => SelectTileItem(title: _queryTypeLabel(value), value: value),
      ),
    );
    if (value != null) setState(() => queryType = value);
  }

  Future<void> _selectFunction() async {
    final value = await showCupertinoSelectDialog<SelectorFunctionType>(
      context: context,
      selectedValue: function,
      items: SelectorFunctionType.values
          .where(
            (value) =>
                widget.format != DocumentFormat.json ||
                value != SelectorFunctionType.attribute,
          )
          .map(
            (value) =>
                SelectTileItem(title: _functionLabel(value), value: value),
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
    final script = switch (scriptType) {
      _ScriptType.output => const SelectorScript.output(),
      _ScriptType.replace => SelectorScript.replace(values: replacementValues),
      _ScriptType.javaScript => SelectorScript.javaScript(
        source: scriptController.text,
      ),
    };
    Navigator.of(context).pop(
      SelectorRule(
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
      header: Text(
        '替换表',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: CupertinoColors.secondaryLabel.resolveFrom(context),
        ),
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
  const _ExtraSelectorEditor({required this.extra, required this.format});

  final DocumentFormat format;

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
                  format: format,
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
  final List<_SelectorField> fields;
}

class _SelectorField {
  const _SelectorField(this.key, this.label, {this.onlySelector = false});

  final String key;
  final String label;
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
  ]),
  _SelectorSection('封面设置', [
    _SelectorField(ParserSelectorKey.previewUrl, '封面地址'),
    _SelectorField(ParserSelectorKey.previewWidth, '封面宽度'),
    _SelectorField(ParserSelectorKey.previewHeight, '封面高度'),
    _SelectorField(ParserSelectorKey.previewX, '封面 X 偏移'),
    _SelectorField(ParserSelectorKey.previewY, '封面 Y 偏移'),
    _SelectorField(ParserSelectorKey.previewProcessingContext, '图片处理参数（JSON）'),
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
  ]),
  _SelectorSection('封面', [
    _SelectorField(ParserSelectorKey.coverUrl, '封面图片'),
    _SelectorField(ParserSelectorKey.coverCacheKey, '封面缓存键'),
    _SelectorField(ParserSelectorKey.coverWidth, '封面宽度'),
    _SelectorField(ParserSelectorKey.coverHeight, '封面高度'),
    _SelectorField(ParserSelectorKey.coverX, '封面 X 偏移'),
    _SelectorField(ParserSelectorKey.coverY, '封面 Y 偏移'),
    _SelectorField(ParserSelectorKey.coverProcessingContext, '图片处理参数（JSON）'),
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
    _SelectorField(ParserSelectorKey.commentAvatarUrl, '评论头像'),
    _SelectorField(ParserSelectorKey.commentAvatarCacheKey, '头像缓存键'),
    _SelectorField(ParserSelectorKey.commentAvatarWidth, '头像宽度'),
    _SelectorField(ParserSelectorKey.commentAvatarHeight, '头像高度'),
    _SelectorField(ParserSelectorKey.commentAvatarX, '头像 X 偏移'),
    _SelectorField(ParserSelectorKey.commentAvatarY, '头像 Y 偏移'),
    _SelectorField(
      ParserSelectorKey.commentAvatarProcessingContext,
      '图片处理参数（JSON）',
    ),
  ]),
  _SelectorSection('缩略图', [
    _SelectorField(ParserSelectorKey.thumbnail, '缩略图选择器', onlySelector: true),
    _SelectorField(ParserSelectorKey.thumbnailTarget, '缩略图目标'),
    _SelectorField(
      ParserSelectorKey.thumbnailParentData,
      '传给子页面的数据',
      onlySelector: true,
    ),
    _SelectorField(ParserSelectorKey.thumbnailUrl, '缩略图地址'),
    _SelectorField(ParserSelectorKey.thumbnailCacheKey, '缩略图缓存键'),
    _SelectorField(ParserSelectorKey.thumbnailWidth, '缩略图宽度'),
    _SelectorField(ParserSelectorKey.thumbnailHeight, '缩略图高度'),
    _SelectorField(ParserSelectorKey.thumbnailX, '缩略图 X 偏移'),
    _SelectorField(ParserSelectorKey.thumbnailY, '缩略图 Y 偏移'),
    _SelectorField(
      ParserSelectorKey.thumbnailProcessingContext,
      '图片处理参数（JSON）',
    ),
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
    _SelectorField(ParserSelectorKey.groupUrl, '章节封面'),
    _SelectorField(ParserSelectorKey.groupCacheKey, '封面缓存键'),
    _SelectorField(ParserSelectorKey.groupWidth, '封面宽度'),
    _SelectorField(ParserSelectorKey.groupHeight, '封面高度'),
    _SelectorField(ParserSelectorKey.groupX, '封面 X 偏移'),
    _SelectorField(ParserSelectorKey.groupY, '封面 Y 偏移'),
    _SelectorField(ParserSelectorKey.groupProcessingContext, '图片处理参数（JSON）'),
  ]),
  _SelectorSection('元数据', [
    _SelectorField(ParserSelectorKey.nextPage, '下一页'),
    _SelectorField(ParserSelectorKey.success, '成功标志'),
    _SelectorField(ParserSelectorKey.failure, '失败标志'),
  ]),
];

const _readerSections = [
  _SelectorSection('图片', [
    _SelectorField(ParserSelectorKey.imageUrl, '图片地址'),
    _SelectorField(ParserSelectorKey.imageCacheKey, '图片缓存键'),
    _SelectorField(ParserSelectorKey.imageWidth, '图片宽度'),
    _SelectorField(ParserSelectorKey.imageHeight, '图片高度'),
    _SelectorField(ParserSelectorKey.imageX, '图片 X 偏移'),
    _SelectorField(ParserSelectorKey.imageY, '图片 Y 偏移'),
    _SelectorField(ParserSelectorKey.imageProcessingContext, '图片处理参数（JSON）'),
  ]),
  _SelectorSection('大图', [
    _SelectorField(ParserSelectorKey.largerImageUrl, '大图地址'),
    _SelectorField(ParserSelectorKey.largerImageCacheKey, '大图缓存键'),
    _SelectorField(ParserSelectorKey.largerImageWidth, '大图宽度'),
    _SelectorField(ParserSelectorKey.largerImageHeight, '大图高度'),
    _SelectorField(ParserSelectorKey.largerImageX, '大图 X 偏移'),
    _SelectorField(ParserSelectorKey.largerImageY, '大图 Y 偏移'),
    _SelectorField(
      ParserSelectorKey.largerImageProcessingContext,
      '图片处理参数（JSON）',
    ),
  ]),
  _SelectorSection('原图', [
    _SelectorField(ParserSelectorKey.rawImageUrl, '原图地址'),
    _SelectorField(ParserSelectorKey.rawImageCacheKey, '原图缓存键'),
    _SelectorField(ParserSelectorKey.rawImageWidth, '原图宽度'),
    _SelectorField(ParserSelectorKey.rawImageHeight, '原图高度'),
    _SelectorField(ParserSelectorKey.rawImageX, '原图 X 偏移'),
    _SelectorField(ParserSelectorKey.rawImageY, '原图 Y 偏移'),
    _SelectorField(ParserSelectorKey.rawImageProcessingContext, '图片处理参数（JSON）'),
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
    _SelectorField(ParserSelectorKey.commentAvatarUrl, '评论头像'),
    _SelectorField(ParserSelectorKey.commentAvatarCacheKey, '头像缓存键'),
    _SelectorField(ParserSelectorKey.commentAvatarWidth, '头像宽度'),
    _SelectorField(ParserSelectorKey.commentAvatarHeight, '头像高度'),
    _SelectorField(ParserSelectorKey.commentAvatarX, '头像 X 偏移'),
    _SelectorField(ParserSelectorKey.commentAvatarY, '头像 Y 偏移'),
    _SelectorField(
      ParserSelectorKey.commentAvatarProcessingContext,
      '图片处理参数（JSON）',
    ),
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
