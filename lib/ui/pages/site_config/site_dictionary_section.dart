import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/dictionary/site_dictionary_service.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/setting_group.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';

class SiteDictionarySection extends StatefulWidget {
  const SiteDictionarySection({
    super.key,
    required this.uuid,
    required this.dictionaries,
    required this.onChanged,
    required this.onBusyChanged,
    this.enabled = true,
  });

  final String uuid;
  final SiteDictionaryService dictionaries;
  final VoidCallback onChanged;
  final ValueChanged<bool> onBusyChanged;
  final bool enabled;

  @override
  State<SiteDictionarySection> createState() => _SiteDictionarySectionState();
}

class _SiteDictionarySectionState extends State<SiteDictionarySection> {
  late Future<SiteDictionaryInfo?> _info = _readInfo();
  bool _busy = false;

  Future<SiteDictionaryInfo?> _readInfo() {
    final future = widget.dictionaries.info(widget.uuid);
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
        dialogTitle: '导入 JSON',
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (file == null || !mounted) return;
      if (file.extension?.toLowerCase() != 'json') {
        throw const FormatException('请选择 .json 文件');
      }
      await widget.dictionaries.importDictionary(
        widget.uuid,
        file.readAsByteStream(),
      );
      widget.onChanged();
      _refresh();
      if (mounted) BotToast.showText(text: 'JSON 导入完成');
    } catch (error) {
      if (mounted) BotToast.showText(text: 'JSON 导入失败：$error');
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
        title: '移除词典',
        content: '移除后，依赖此词典的显示内容和查询结果可能发生变化。',
        confineText: '移除',
        cancelText: '取消',
        confineTextColor: CupertinoColors.systemRed.resolveFrom(context),
      );
      if (confirmed != true || !mounted) return;
      await widget.dictionaries.remove(widget.uuid);
      widget.onChanged();
      _refresh();
    } catch (error) {
      if (mounted) {
        BotToast.showText(text: '词典移除失败：$error');
        _refresh();
      }
    } finally {
      _setBusy(false);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<SiteDictionaryInfo?>(
    future: _info,
    builder: (context, snapshot) {
      final loading = snapshot.connectionState != ConnectionState.done;
      final info = snapshot.data;
      return CupertinoListSection.insetGrouped(
        hasLeading: false,
        header: const SettingGroupTitle('词典'),
        children: [
          if (loading)
            const CupertinoListTile(
              title: Text('正在读取词典'),
              trailing: CupertinoActivityIndicator(),
            )
          else if (snapshot.hasError)
            CupertinoListTile(
              title: const Text('无法读取词典状态'),
              additionalInfo: const Text('重试'),
              onTap: _refresh,
            )
          else if (info == null)
            CupertinoListTile(
              title: const Text('导入 JSON'),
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
