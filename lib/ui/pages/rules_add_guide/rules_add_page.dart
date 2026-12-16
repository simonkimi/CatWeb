import 'dart:convert';

import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/models/site_settings.dart';
import 'package:catweb/data/site_runtime/selector_sources.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_install.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_advanced_editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_endpoint_editor.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_form_fields.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_parser_editor.dart';
import 'package:catweb/ui/widgets/cupertino_app_bar.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/tab_bar.dart';
import 'package:catweb/utils/context_helper.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

class RulesEditPage extends StatefulWidget {
  const RulesEditPage({
    super.key,
    this.db,
    this.initial,
    this.importAsNew = false,
  }) : assert(!importAsNew || db == null);

  final bool importAsNew;

  final WebTableData? db;
  final SiteDefinition? initial;

  @override
  State<RulesEditPage> createState() => _RulesEditPageState();
}

class _RulesEditPageState extends State<RulesEditPage> {
  late final RulesEditorController editor;
  late final TextEditingController idController;
  late final TextEditingController nameController;
  late final TextEditingController iconController;
  late final TextEditingController namespaceController;
  late final TextEditingController baseUrlController;
  late final TextEditingController versionController;
  late final TextEditingController descriptionController;
  late final TextEditingController authorController;
  late final TextEditingController supportUrlController;
  late final TextEditingController downloadUrlController;
  late final TextEditingController updateUrlController;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    editor = initial != null
        ? RulesEditorController.fromDefinition(initial)
        : RulesEditorController.fromDatabase(widget.db);
    final meta = editor.definition.meta;
    idController = TextEditingController(text: meta.id);
    nameController = TextEditingController(text: meta.name);
    iconController = TextEditingController(
      text: editor.definition.options.icon,
    );
    namespaceController = TextEditingController(text: meta.namespace);
    baseUrlController = TextEditingController(text: meta.baseUrl);
    versionController = TextEditingController(text: meta.version);
    descriptionController = TextEditingController(text: meta.description);
    authorController = TextEditingController(text: meta.author);
    final update = editor.definition.update;
    supportUrlController = TextEditingController(text: meta.supportUrl);
    downloadUrlController = TextEditingController(text: update.downloadURL);
    updateUrlController = TextEditingController(text: update.updateURL);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: editor,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          if (await _confirmExit() && context.mounted) context.pop();
        },
        child: CupertinoPageScaffold(
          backgroundColor: CupertinoColors.systemGroupedBackground,
          navigationBar: CupertinoNavigationBar(
            leading: CupertinoBackLeading(
              onPressed: () async {
                if (await _confirmExit() && context.mounted) context.pop();
              },
            ),
            middle: Text(I.of(context).rule_edit),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              onPressed: saving ? null : _save,
              child: saving
                  ? const CupertinoActivityIndicator()
                  : Text(I.of(context).save),
            ),
          ),
          child: CupertinoTabBarView(
            tabs: [
              CupertinoTab(
                I.of(context).basic_setting,
                icon: CupertinoIcons.gear,
              ),
              CupertinoTab(
                I.of(context).page_manager,
                icon: CupertinoIcons.square_grid_2x2,
              ),
              const CupertinoTab(
                '解析器',
                icon: CupertinoIcons.chevron_left_slash_chevron_right,
              ),
              const CupertinoTab(
                '高级',
                icon: CupertinoIcons.slider_horizontal_3,
              ),
            ],
            children: [
              _buildBasicForm(),
              const RulesEndpointList(),
              const RulesParserList(),
              const RulesAdvancedEditor(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicForm() {
    return RuleFormPage(
      children: [
        if (editor.replacedInvalidRule)
          Container(
            margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: CupertinoColors.systemOrange.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              '原规则无法加载，保存将覆盖原记录。',
              style: TextStyle(fontSize: 13),
            ),
          ),
        RuleSectionTitle('站点'),
        RuleTextField(label: I.of(context).name, controller: nameController),
        RuleTextField(
          label: '图标',
          controller: iconController,
          placeholder: '图片 URL 或 data:image/...;base64,...',
          keyboardType: TextInputType.url,
        ),
        RuleTextField(label: '命名空间', controller: namespaceController),
        RuleTextField(
          label: I.of(context).base_url,
          controller: baseUrlController,
          keyboardType: TextInputType.url,
        ),
        RuleTextField(
          label: '版本',
          controller: versionController,
          placeholder: 'x.y.z，留空视为 0.0.0',
        ),
        RuleTextField(
          label: I.of(context).description,
          controller: descriptionController,
          minLines: 3,
          maxLines: 3,
        ),
        const RuleSectionTitle('发布'),
        RuleTextField(label: '作者', controller: authorController),
        RuleTextField(
          label: '支持 URL',
          controller: supportUrlController,
          keyboardType: TextInputType.url,
        ),
        RuleTextField(
          label: '下载 URL',
          controller: downloadUrlController,
          keyboardType: TextInputType.url,
        ),
        RuleTextField(
          label: '更新 URL',
          controller: updateUrlController,
          keyboardType: TextInputType.url,
        ),
      ],
    );
  }

  Future<bool> _confirmExit() async =>
      (await showCupertinoConfirmDialog(
        context: context,
        title: I.of(context).exit,
        content: I.of(context).exit_not_save,
        showCancel: true,
      )) ==
      true;

  Future<void> _save() async {
    try {
      editor.updateBasic(
        id: idController.text.trim(),
        name: nameController.text.trim(),
        namespace: namespaceController.text.trim(),
        baseUrl: baseUrlController.text.trim(),
        version: versionController.text.trim(),
        description: descriptionController.text.trim(),
        author: authorController.text.trim(),
        supportUrl: supportUrlController.text.trim(),
      );
      editor.updateOptions(
        editor.definition.options.copyWith(icon: iconController.text.trim()),
      );
      editor.updateSource(
        downloadURL: downloadUrlController.text.trim(),
        updateURL: updateUrlController.text.trim(),
      );
      final definition = const SiteCompiler()
          .compile(editor.definition)
          .definition;
      final serialized = const JsonEncoder.withIndent('  ')
          .convert(definition.toJson());

      setState(() => saving = true);
      final dbService = context.read<DbService>();
      final old = widget.db;
      final RuleInstallChoice? choice;
      if (old != null) {
        choice = RuleInstallOverwrite(old);
      } else if (widget.importAsNew) {
        choice = const RuleInstallCopy();
      } else {
        choice = await resolveRuleInstall(
          context,
          db: dbService,
          meta: definition.meta,
        );
      }
      if (choice == null || !mounted) return;
      await applyRuleInstall(
        db: dbService,
        choice: choice,
        serialized: serialized,
        settings: widget.importAsNew
            ? SiteSettings.forImportedRule(
                disableSafeMode: definition.options.disableSafeMode,
              )
            : null,
      );
      if (!mounted) return;
      final warnings = selectorWarnings(definition);
      if (warnings.isNotEmpty) {
        await showCupertinoConfirmDialog(
          context: context,
          title: '规则已保存',
          content: warnings.join('\n'),
          showCancel: false,
        );
      }
      if (mounted) context.pop();
    } catch (error) {
      if (!mounted) return;
      await showCupertinoConfirmDialog(
        context: context,
        title: error is RuleInstallConflict ? '无法保存规则' : '规则校验失败',
        content: error.toString(),
        showCancel: false,
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    editor.dispose();
    idController.dispose();
    nameController.dispose();
    iconController.dispose();
    namespaceController.dispose();
    baseUrlController.dispose();
    versionController.dispose();
    descriptionController.dispose();
    authorController.dispose();
    supportUrlController.dispose();
    downloadUrlController.dispose();
    updateUrlController.dispose();
    super.dispose();
  }
}
