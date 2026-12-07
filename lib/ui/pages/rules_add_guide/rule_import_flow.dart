import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/site_runtime/rule_import.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_import_preview_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rule_scanner_page.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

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

enum _RuleImportAction { scan, file }

Future<void> showRuleImportSheet(BuildContext context) async {
  final action = await showCupertinoSelectDialog<_RuleImportAction>(
    context: context,
    title: '导入规则',
    cancelText: '取消',
    items: const [
      SelectTileItem(title: '扫码', value: _RuleImportAction.scan),
      SelectTileItem(title: '选择文件', value: _RuleImportAction.file),
    ],
  );
  if (!context.mounted) return;
  switch (action) {
    case null:
      return;
    case _RuleImportAction.scan:
      await _scan(context);
    case _RuleImportAction.file:
      await importRuleFromFile(context);
  }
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
    await _openPreview(context, compiled);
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
    await _openPreview(context, compiled);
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

Future<void> _openPreview(BuildContext context, CompiledSite compiled) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    CupertinoPageRoute<void>(
      builder: (_) => RuleImportPreviewPage(compiled: compiled),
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
