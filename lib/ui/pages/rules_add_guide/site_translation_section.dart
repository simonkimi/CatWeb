import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/translation/site_translation_service.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/setting_group.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';

class SiteTranslationSection extends StatefulWidget {
  const SiteTranslationSection({
    super.key,
    required this.uuid,
    required this.translations,
    required this.onChanged,
    required this.onBusyChanged,
    this.enabled = true,
  });

  final String uuid;
  final SiteTranslationService translations;
  final VoidCallback onChanged;
  final ValueChanged<bool> onBusyChanged;
  final bool enabled;

  @override
  State<SiteTranslationSection> createState() => _SiteTranslationSectionState();
}

class _SiteTranslationSectionState extends State<SiteTranslationSection> {
  late Future<SiteTranslationInfo?> _info = _readInfo();
  bool _busy = false;

  Future<SiteTranslationInfo?> _readInfo() {
    final future = widget.translations.info(widget.uuid);
    future.ignore();
    return future;
  }

  void _setBusy(bool busy) {
    if (!mounted) return;
    setState(() => _busy = busy);
    widget.onBusyChanged(busy);
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {
      _info = _readInfo();
    });
  }

  Future<void> _import() async {
    if (_busy || !widget.enabled) return;
    _setBusy(true);
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: '导入 MDX',
        type: FileType.custom,
        allowedExtensions: ['mdx'],
      );
      if (file == null || !mounted) return;
      if (file.extension?.toLowerCase() != 'mdx') {
        throw const FormatException('请选择 .mdx 文件');
      }
      await widget.translations.importDictionary(
        widget.uuid,
        file.readAsByteStream(),
      );
      widget.onChanged();
      _refresh();
      if (mounted) BotToast.showText(text: 'MDX 导入完成');
    } catch (error) {
      if (mounted) BotToast.showText(text: 'MDX 导入失败：$error');
    } finally {
      _setBusy(false);
    }
  }

  Future<void> _remove() async {
    if (_busy || !widget.enabled) return;
    _setBusy(true);
    try {
      final confirmed = await showCupertinoConfirmDialog(
        context: context,
        title: '移除 MDX',
        content: '移除后，使用此词典的翻译将恢复为原文。',
        confineText: '移除',
        cancelText: '取消',
        confineTextColor: CupertinoColors.systemRed.resolveFrom(context),
      );
      if (confirmed != true || !mounted) return;
      await widget.translations.remove(widget.uuid);
      widget.onChanged();
      _refresh();
    } catch (error) {
      if (mounted) {
        BotToast.showText(text: 'MDX 移除失败：$error');
        _refresh();
      }
    } finally {
      _setBusy(false);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<SiteTranslationInfo?>(
    future: _info,
    builder: (context, snapshot) {
      final loading = snapshot.connectionState != ConnectionState.done;
      final info = snapshot.data;
      return CupertinoListSection.insetGrouped(
        hasLeading: false,
        header: const SettingGroupTitle('翻译'),
        children: [
          if (loading)
            const CupertinoListTile(
              title: Text('正在读取 MDX'),
              trailing: CupertinoActivityIndicator(),
            )
          else if (snapshot.hasError)
            CupertinoListTile(
              title: const Text('无法读取 MDX 状态'),
              additionalInfo: const Text('重试'),
              onTap: _refresh,
            )
          else if (info == null)
            CupertinoListTile(
              title: const Text('导入 MDX'),
              trailing: _busy
                  ? const CupertinoActivityIndicator()
                  : const CupertinoListTileChevron(),
              onTap: _busy || !widget.enabled ? null : _import,
            )
          else ...[
            CupertinoListTile(
              title: Text(
                info.entryCount == null ? '词典不可用' : '词典条目：${info.entryCount}',
              ),
              subtitle: info.error == null ? null : Text(info.error!),
            ),
            CupertinoListTile(
              title: Text(
                '移除',
                style: TextStyle(
                  color: CupertinoColors.systemRed.resolveFrom(context),
                ),
              ),
              trailing: _busy ? const CupertinoActivityIndicator() : null,
              onTap: _busy || !widget.enabled ? null : _remove,
            ),
          ],
        ],
      );
    },
  );
}
