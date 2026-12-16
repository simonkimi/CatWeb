import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/demo_sites/ehentai_debug_definition.dart';
import 'package:catweb/data/demo_sites/jmcomic_definition.dart';
import 'package:catweb/data/demo_sites/safebooru_definition.dart';
import 'package:catweb/data/site_runtime/rule_import.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_import_preview_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_install.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_scanner_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_add_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

final ruleImportNavigatorKey = GlobalKey<NavigatorState>();

bool get ruleScanSupported {
  if (kIsWeb) return false;
  return switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.macOS => true,
    _ => false,
  };
}

enum _RuleImportAction { empty, ehentai, jmcomic, safebooru, scan, file }

/// 内置模板。已发布模板使用固定规则 id 和命名空间，重复导入时可以认出同一个站点。
/// 空规则没有可识别的来源，每次仍生成新的 id。
SiteDefinition buildBuiltinRule(BuiltinRuleTemplate template) {
  return switch (template) {
    BuiltinRuleTemplate.empty => buildEmptySiteDefinition(
      'site-${DateTime.now().microsecondsSinceEpoch}',
    ),
    BuiltinRuleTemplate.ehentai => buildEhentaiDebugDefinition('ehentai'),
    BuiltinRuleTemplate.jmcomic => buildJmcomicDefinition('jmcomic'),
    BuiltinRuleTemplate.safebooru => buildSafebooruDefinition('safebooru'),
  };
}

enum BuiltinRuleTemplate { empty, ehentai, jmcomic, safebooru }

Future<void> showRuleImportSheet(BuildContext context) async {
  final action = await showCupertinoSelectDialog<_RuleImportAction>(
    context: context,
    title: '导入规则',
    cancelText: '取消',
    items: const [
      SelectTileItem(title: '空规则', value: _RuleImportAction.empty),
      SelectTileItem(title: 'E-Hentai', value: _RuleImportAction.ehentai),
      SelectTileItem(title: '禁漫天堂', value: _RuleImportAction.jmcomic),
      SelectTileItem(title: 'Safebooru', value: _RuleImportAction.safebooru),
      SelectTileItem(title: '扫码', value: _RuleImportAction.scan),
      SelectTileItem(title: '选择文件', value: _RuleImportAction.file),
    ],
  );
  if (!context.mounted) return;
  switch (action) {
    case null:
      return;
    case _RuleImportAction.empty:
      await _openBuiltin(context, BuiltinRuleTemplate.empty);
    case _RuleImportAction.ehentai:
      await _openBuiltin(context, BuiltinRuleTemplate.ehentai);
    case _RuleImportAction.jmcomic:
      await _openBuiltin(context, BuiltinRuleTemplate.jmcomic);
    case _RuleImportAction.safebooru:
      await _openBuiltin(context, BuiltinRuleTemplate.safebooru);
    case _RuleImportAction.scan:
      await _scan(context);
    case _RuleImportAction.file:
      await importRuleFromFile(context);
  }
}

Future<void> _openBuiltin(
  BuildContext context,
  BuiltinRuleTemplate template,
) async {
  final definition = buildBuiltinRule(template);
  if (template == BuiltinRuleTemplate.empty) {
    await Navigator.of(context, rootNavigator: true).push<void>(
      CupertinoPageRoute<void>(
        builder: (_) => RulesEditPage(initial: definition),
      ),
    );
    return;
  }
  await previewRuleImport(context, const SiteCompiler().compile(definition));
}

Future<void> _scan(BuildContext context) async {
  if (!ruleScanSupported) {
    BotToast.showText(text: '当前平台不支持扫码');
    return;
  }
  final raw = await Navigator.of(context, rootNavigator: true).push<String>(
    CupertinoPageRoute<String>(builder: (_) => const RuleScannerPage()),
  );
  if (raw == null || !context.mounted) return;
  await importRuleFromLink(context, raw);
}

Future<void> importRuleFromLink(BuildContext context, String link) async {
  final close = BotToast.showLoading();
  try {
    final client = RuleDocumentClient();
    final bytes = await client.downloadLink(link).whenComplete(client.close);
    final compiled = compileRuleDocument(bytes);
    close();
    if (!context.mounted) return;
    await previewRuleImport(context, compiled);
  } on RuleImportException catch (error) {
    close();
    if (!context.mounted) return;
    await _showFailure(context, error.message);
  } catch (_) {
    close();
    if (!context.mounted) return;
    await _showFailure(context, '无法下载规则');
  }
}

Future<void> importRuleFromFile(BuildContext context) async {
  final PlatformFile? file;
  try {
    file = await FilePicker.pickFile(
      dialogTitle: '导入规则',
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
  } catch (_) {
    if (context.mounted) await _showFailure(context, '无法选择文件');
    return;
  }
  if (file == null || !context.mounted) return;
  if (file.extension?.toLowerCase() != 'json') {
    await _showFailure(context, '请选择 .json 文件');
    return;
  }

  final close = BotToast.showLoading();
  try {
    final known = file.lengthSync() ?? await file.length();
    if (known != null && known > maxRuleImportBytes) {
      throw const RuleImportException(ruleTooLargeMessage);
    }
    final bytes = await readAtMost(file.readAsByteStream());
    final compiled = compileRuleDocument(bytes);
    close();
    if (!context.mounted) return;
    await previewRuleImport(context, compiled);
  } on RuleImportException catch (error) {
    close();
    if (!context.mounted) return;
    await _showFailure(context, error.message);
  } catch (_) {
    close();
    if (!context.mounted) return;
    await _showFailure(context, '无法读取规则');
  }
}

Future<void> previewRuleImport(
  BuildContext context,
  CompiledSite compiled,
) async {
  final RuleInstallChoice? choice;
  try {
    choice = await resolveRuleInstall(
      context,
      db: context.read<DbService>(),
      meta: compiled.definition.meta,
    );
  } catch (_) {
    if (context.mounted) await _showFailure(context, '无法读取已有站点');
    return;
  }
  if (!context.mounted || choice == null) return;
  final selected = choice;
  SiteDefinition? previous;
  if (choice case RuleInstallOverwrite(:final site)) {
    try {
      previous = const SiteCompiler()
          .compileJson(jsonDecode(site.blueprint))
          .definition;
    } catch (_) {
      await _showFailure(context, '无法加载所选站点的规则，请先在编辑器中修复或选择创建新配置。');
      return;
    }
  }
  await Navigator.of(context, rootNavigator: true).push<void>(
    CupertinoPageRoute<void>(
      builder: (_) => RuleImportPreviewPage(
        compiled: compiled,
        choice: selected,
        previous: previous,
      ),
    ),
  );
}

Future<void> _showFailure(BuildContext context, String message) {
  return showCupertinoConfirmDialog(
    context: context,
    title: '无法导入规则',
    content: message,
    showCancel: false,
  );
}
