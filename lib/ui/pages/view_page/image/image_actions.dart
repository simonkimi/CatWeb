import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/media/image_save_service.dart';
import 'package:catweb/ui/pages/setting_page/setting_subpage/download_setting.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:mime/mime.dart';
import 'package:provider/provider.dart';

enum _ImageAction { refresh, larger, original, save, saveAs }

// Claim modified clicks before nested retry/zoom gestures can consume them.
class _CommandTapRecognizer extends TapGestureRecognizer {
  _CommandTapRecognizer()
    : super(
        allowedButtonsFilter: (buttons) =>
            buttons == kPrimaryButton &&
            HardwareKeyboard.instance.isMetaPressed,
      );

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class ImageActions extends StatefulWidget {
  const ImageActions({
    super.key,
    required this.child,
    required this.index,
    this.onRefresh,
    this.onLoadLarger,
    this.onLoadOriginal,
    this.bytes,
    this.url,
    this.loadImage,
  });

  final Widget child;
  final int index;
  final VoidCallback? onRefresh;
  final VoidCallback? onLoadLarger;
  final VoidCallback? onLoadOriginal;
  final Uint8List? bytes;
  final String? url;
  final Future<({Uint8List bytes, String? url})> Function()? loadImage;

  @override
  State<ImageActions> createState() => _ImageActionsState();
}

class _ImageActionsState extends State<ImageActions> {
  bool _menuOpen = false;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: _showMenu,
      onSecondaryTap: _showMenu,
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        gestures: {
          _CommandTapRecognizer:
              GestureRecognizerFactoryWithHandlers<_CommandTapRecognizer>(
                _CommandTapRecognizer.new,
                (recognizer) => recognizer.onTap = _showMenu,
              ),
        },
        child: widget.child,
      ),
    );
  }

  Future<void> _showMenu() async {
    if (_menuOpen || _saving) return;
    _menuOpen = true;
    // Capture the displayed image so asynchronous actions save this exact quality.
    final bytes = widget.bytes;
    final url = widget.url;
    final loadImage = widget.loadImage;
    final refresh = widget.onRefresh;
    final larger = widget.onLoadLarger;
    final original = widget.onLoadOriginal;
    try {
      final action = await showCupertinoSelectDialog<_ImageAction>(
        context: context,
        cancelText: '取消',
        items: [
          if (refresh != null)
            const SelectTileItem(title: '刷新', value: _ImageAction.refresh),
          if (larger != null)
            const SelectTileItem(title: '加载大图', value: _ImageAction.larger),
          if (original != null)
            const SelectTileItem(title: '加载原图', value: _ImageAction.original),
          const SelectTileItem(title: '保存当前图片', value: _ImageAction.save),
          const SelectTileItem(title: '保存到...', value: _ImageAction.saveAs),
        ],
      );
      if (!mounted) return;
      switch (action) {
        case _ImageAction.refresh:
          refresh?.call();
        case _ImageAction.larger:
          larger?.call();
        case _ImageAction.original:
          original?.call();
        case _ImageAction.save || _ImageAction.saveAs:
          await _save(
            bytes,
            url,
            loadImage: loadImage,
            chooseLocation: action == _ImageAction.saveAs,
          );
        case null:
          break;
      }
    } finally {
      _menuOpen = false;
    }
  }

  Future<void> _save(
    Uint8List? bytes,
    String? url, {
    Future<({Uint8List bytes, String? url})> Function()? loadImage,
    required bool chooseLocation,
  }) async {
    if (_saving) return;
    _saving = true;
    try {
      // Keep everything needed to save after this page leaves the widget tree.
      final saveService = chooseLocation
          ? null
          : context.read<ImageSaveService>();
      final index = widget.index;
      if (bytes == null) {
        if (loadImage == null) {
          BotToast.showText(text: '图片尚未加载完成，请稍后重试');
          return;
        }
        final loaded = await loadImage();
        bytes = loaded.bytes;
        url = loaded.url;
      }
      final uri = Uri.tryParse(url ?? '');
      final sourceName = uri?.pathSegments.lastOrNull ?? '';
      final mimeType = lookupMimeType(sourceName, headerBytes: bytes);
      if (mimeType == null || !mimeType.startsWith('image/')) {
        BotToast.showText(text: '无法识别图片格式');
        return;
      }
      final extension = extensionFromMime(mimeType);
      final stem = sourceName
          .replaceFirst(RegExp(r'\.[^.]*$'), '')
          .replaceAll(RegExp(r'[^\w\u4e00-\u9fff-]'), '_');
      final shortStem = stem.length > 80 ? stem.substring(0, 80) : stem;
      final fileName =
          'image-${index + 1}'
          '${shortStem.isEmpty ? '' : '-$shortStem'}.$extension';
      if (chooseLocation) {
        final saved = await FilePicker.saveFile(
          fileName: fileName,
          bytes: bytes,
          mimeType: mimeType,
          dialogTitle: '保存图片',
        );
        if (saved != null) BotToast.showText(text: '图片已保存');
        return;
      }
      final result = await saveService!.saveImage(
        bytes: bytes,
        fileName: fileName,
        mimeType: mimeType,
      );
      if (result.success) {
        BotToast.showText(text: '图片已保存');
      } else if ({
        ImageSaveReason.notConfigured,
        ImageSaveReason.directoryNotSelected,
        ImageSaveReason.notRequested,
        ImageSaveReason.denied,
        ImageSaveReason.restricted,
        ImageSaveReason.authorizationExpired,
        ImageSaveReason.targetUnavailable,
      }.contains(result.reason)) {
        if (!mounted) {
          BotToast.showText(text: '请在下载设置中配置图片保存位置和权限后重试');
          return;
        }
        final configure = await showCupertinoConfirmDialog(
          context: context,
          title: '请设置图片保存位置',
          content: '选择保存方式和位置，并允许所需权限后重试。',
          confineText: '前往设置',
        );
        if (configure == true && mounted) {
          await Navigator.of(context).push(
            CupertinoPageRoute<void>(
              builder: (_) => const DownloadSettingPage(),
            ),
          );
        }
      } else {
        BotToast.showText(
          text: result.reason == ImageSaveReason.noSpace
              ? '存储空间不足，无法保存图片'
              : '图片保存失败，请重试',
        );
      }
    } catch (_) {
      BotToast.showText(text: '图片保存失败，请重试');
    } finally {
      _saving = false;
    }
  }
}
