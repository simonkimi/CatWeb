import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/controller/site.dart';
import 'package:catweb/data/database/tables/offline_cache.dart';
import 'package:catweb/data/offline/offline_cache_service.dart';
import 'package:catweb/data/offline/offline_manifest.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import '../view_page/image/controller/image_read_notifier.dart';
import 'offline_library.dart';

Future<ImageQuality?> chooseCacheQuality(
  BuildContext context,
  List<ImageQuality> options,
  int? total,
) {
  return showCupertinoSelectDialog<ImageQuality>(
    context: context,
    title: '缓存图片',
    cancelText: '取消',
    message: total == null
        ? null
        : ['共 $total 张', if (total > 1000) largeCacheWarning].join('\n\n'),
    items: [
      for (final quality in options)
        SelectTileItem(title: quality.label, value: quality),
    ],
  );
}

enum _Duplicate { view, resume, copy }

class CacheButton extends StatefulWidget {
  const CacheButton({super.key, this.bookTitle});
  final String? bookTitle;

  @override
  State<CacheButton> createState() => _CacheButtonState();
}

class _CacheButtonState extends State<CacheButton> {
  bool busy = false;
  @override
  Widget build(BuildContext context) => CupertinoButton(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    minimumSize: Size.zero,
    onPressed: _submit,
    child: const Icon(
      CupertinoIcons.arrow_down_to_line,
      color: CupertinoColors.white,
      semanticLabel: '缓存',
    ),
  );

  Future<void> _submit() async {
    if (busy) return;
    busy = true;
    try {
      final reader = context.read<ReaderNotifier>();
      final session = reader.imageLoadNotifier.session;
      final source = session.source;
      final site = context.read<SiteService>().currentSite;
      if (site == null ||
          site.session.executor != session.executor ||
          source is! PagedReaderSource) {
        BotToast.showText(text: '当前阅读来源不可用');
        return;
      }
      final service = context.read<OfflineCacheService>();
      final origin = OfflineSource.capture(source);
      final total =
          OfflineSource.knownCount(source) ??
          session.chapters?.currentImageCount;
      final chapter = session.chapters?.currentTitle;
      final title = [widget.bookTitle ?? site.name, ?chapter].join(' · ');
      final quality = await chooseCacheQuality(
        context,
        cacheQualities(site.session.site, source.endpoint),
        total,
      );
      if (!mounted || quality == null) return;
      final task = createOfflineTask(
        uuid: site.dbEntity.uuid,
        siteName: site.name,
        title: title,
        source: origin,
        quality: quality,
        layout: reader.layout,
        total: total,
      );
      final existing = await service.dao.find(task.identity);
      if (!mounted) return;
      if (existing != null) {
        final action = await showCupertinoSelectDialog<_Duplicate>(
          context: context,
          title: '已有相同画质的缓存',
          message: existing.title,
          cancelText: '取消',
          items: [
            const SelectTileItem(title: '查看已有缓存', value: _Duplicate.view),
            if (existing.status == OfflineStatus.paused ||
                existing.status == OfflineStatus.failed)
              const SelectTileItem(title: '继续缓存', value: _Duplicate.resume),
            const SelectTileItem(title: '另存一份', value: _Duplicate.copy),
          ],
        );
        if (!mounted || action == null) return;
        if (action == _Duplicate.view) {
          await showOfflineTask(context, service, existing);
          return;
        }
        if (action == _Duplicate.resume) {
          service.resume(existing);
          BotToast.showText(text: '已继续缓存');
          return;
        }
      }
      await service.submit(task);
      BotToast.showText(text: '已加入缓存任务，可在站点管理的「离线缓存」中查看');
    } catch (_) {
      BotToast.showText(text: '无法提交缓存任务，请重试');
    } finally {
      busy = false;
    }
  }
}
