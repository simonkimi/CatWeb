import 'package:catweb/data/controller/image_save_settings_controller.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/media/image_save_backend.dart';
import 'package:catweb/data/media/image_save_service.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_base.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_selection.dart';
import 'package:catweb/ui/pages/setting_page/widgets/setting_tile.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/ui/widgets/setting_group.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

class DownloadSettingPage extends StatefulWidget {
  const DownloadSettingPage({super.key});
  @override
  State<DownloadSettingPage> createState() => _DownloadSettingPageState();
}

class _DownloadSettingPageState extends State<DownloadSettingPage>
    with WidgetsBindingObserver {
  late final ImageSaveSettingsController controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    controller = ImageSaveSettingsController(
      settings: context.read<SettingService>(),
      backend: context.read<ImageSaveBackend>(),
      service: context.read<ImageSaveService>(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) controller.refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final mode = controller.settings.imageSaveMode.value;
        final status = controller.readiness;
        final statusText = status == null
            ? '正在检查…'
            : switch (status.reason) {
                ImageSaveReason.ready => '已授权',
                ImageSaveReason.notConfigured ||
                ImageSaveReason.directoryNotSelected => '请选择',
                ImageSaveReason.notRequested => '未授权，点击申请',
                ImageSaveReason.denied ||
                ImageSaveReason.restricted => '权限受限，请前往系统设置允许访问',
                ImageSaveReason.authorizationExpired => '目录授权已失效，请重新选择',
                _ => '保存位置不可用，请检查权限或重新选择',
              };
        return SettingScaffold(
          title: '下载',
          children: [
            CupertinoListSection.insetGrouped(
              header: const SettingGroupTitle('离线缓存'),
              hasLeading: false,
              footer: const Text('每个站点独立限制同时下载的图片数，同站点的所有缓存任务共享此数量。'),
              children: [
                SettingSelectionTile.number(
                  title: '同时缓存数量',
                  previousPageTitle: '下载',
                  value: controller.settings.cacheConcurrency,
                  items: [for (var i = 1; i <= 10; i++) i],
                ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              header: const SettingGroupTitle('图片保存'),
              hasLeading: false,
              children: [
                SettingSelectionTile<ImageSaveMode>(
                  title: '图片保存方式',
                  previousPageTitle: '下载',
                  placeholder: '请选择',
                  value: controller.settings.imageSaveMode,
                  enabled: !controller.busy,
                  items: [
                    if (controller.supportsAlbum)
                      SelectTileItem(
                        value: ImageSaveMode.album,
                        title: '存储到相册',
                      ),
                    SelectTileItem(
                      value: ImageSaveMode.directory,
                      title: '存储到指定位置',
                    ),
                  ],
                ),
                if (mode == ImageSaveMode.directory)
                  SettingTile(
                    title: '保存目录',
                    trailingText: controller.directory?.displayName ?? '请选择',
                    onTap: controller.busy
                        ? null
                        : () => _perform(controller.selectDirectory),
                  ),
                if (mode == ImageSaveMode.album && controller.supportsAlbum)
                  SettingTile(
                    title: '相册授权',
                    trailingText: statusText,
                    autoImplyTrailing: status?.authorized != true,
                    onTap: controller.busy || status?.authorized == true
                        ? null
                        : () => _perform(controller.requestAlbumAuthorization),
                  ),
              ],
            ),
            if (status?.ready != true &&
                (mode == ImageSaveMode.directory ||
                    (mode == ImageSaveMode.album && controller.supportsAlbum)))
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 8,
                ),
                child: Text(
                  controller.busy ? '正在检查…' : statusText,
                  style: TextStyle(
                    fontSize: 13,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ),
            if (controller.busy)
              const Center(child: CupertinoActivityIndicator()),
          ],
        );
      },
    );
  }

  Future<void> _perform(Future<void> Function() action) async {
    await action();
    if (!mounted || controller.error == null) return;
    await showCupertinoConfirmDialog(
      context: context,
      title: '无法配置保存位置',
      content: '请确认保存位置可写并允许所需权限，然后重试。',
      showCancel: false,
    );
  }
}
