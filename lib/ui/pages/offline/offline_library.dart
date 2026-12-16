import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/database/tables/offline_cache.dart';
import 'package:catweb/data/offline/offline_cache_service.dart';
import 'package:catweb/data/offline/offline_manifest.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:collection/collection.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:provider/provider.dart';

import '../view_page/image/image_reader.dart';

Future<void> showOfflineTask(
  BuildContext context,
  OfflineCacheService service,
  OfflineTask task,
) async {
  if (task.completed == 0) {
    await Navigator.of(context)
        .push(CupertinoPageRoute(builder: (_) => const OfflineLibrary()));
    return;
  }
  final session = await service.open(task);
  if (!context.mounted) {
    await session.dispose();
    return;
  }
  await Navigator.of(context)
      .push(CupertinoPageRoute(builder: (_) => ImageReader(session: session)));
}

class OfflineLibrary extends HookWidget {
  const OfflineLibrary({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.read<OfflineCacheService>();
    final tasks = useStream(useMemoized(service.dao.watchAll, [service]));
    final sites = useStream(
      useMemoized(service.sites.repository.watchAll, [service]),
    );
    Widget body() {
      if (tasks.hasError || sites.hasError) {
        return const Center(child: Text('无法读取缓存记录'));
      }
      if (!tasks.hasData || !sites.hasData) {
        return const Center(child: CupertinoActivityIndicator());
      }
      if (tasks.data!.isEmpty) {
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CupertinoIcons.tray,
                  size: 48,
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                ),
                const SizedBox(height: 16),
                Text(
                  '暂无离线缓存',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.label.resolveFrom(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '在图片浏览器中点击缓存按钮即可添加',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.4,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ],
            ),
          ),
        );
      }
      final ids = sites.data!.map((site) => site.uuid).toSet();
      final groups = groupBy(tasks.data!, (task) => task.siteUuid);
      return ListView(
        children: [
          for (final group in groups.entries)
            CupertinoListSection.insetGrouped(
              header: Text(
                '${group.value.first.siteName}${ids.contains(group.key) ? '' : ' · 原站点已删除'}',
              ),
              children: [
                for (final task in group.value)
                  _TaskRow(
                    key: ValueKey(task.id),
                    task: task,
                    removed: !ids.contains(group.key),
                  ),
              ],
            ),
        ],
      );
    }

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: const CupertinoNavigationBar(middle: Text('离线缓存')),
      child: SafeArea(child: body()),
    );
  }
}

enum _Action { read, pause, resume, delete }

class _TaskRow extends StatelessWidget {
  const _TaskRow({super.key, required this.task, required this.removed});
  final OfflineTask task;
  final bool removed;
  bool get running => switch (task.status) {
    OfflineStatus.queued ||
    OfflineStatus.scanning ||
    OfflineStatus.downloading => true,
    _ => false,
  };

  String get stateLabel => switch (task.status) {
    OfflineStatus.queued => '等待中',
    OfflineStatus.scanning => task.message ?? '正在解析',
    OfflineStatus.downloading => '正在缓存',
    OfflineStatus.paused => '已暂停',
    OfflineStatus.failed => task.message ?? '缓存失败',
    OfflineStatus.complete => '已完成',
  };

  @override
  Widget build(BuildContext context) {
    final service = context.read<OfflineCacheService>();
    final quality = ImageQuality.values.byName(task.quality).label;
    final count = task.total == null
        ? ''
        : ' · ${task.completed}/${task.total} 张';
    final size = task.bytes == 0
        ? ''
        : ' · ${(task.bytes / 1048576).toStringAsFixed(1)} MB';
    final placeholder = Center(
      child: Icon(
        CupertinoIcons.photo,
        color: CupertinoColors.secondaryLabel.resolveFrom(context),
      ),
    );
    return CupertinoListTile(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      leadingSize: 52,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: ColoredBox(
          color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
          child: task.cover == null
              ? placeholder
              : Image.file(
                  service.cover(task),
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                  cacheWidth: 144,
                  errorBuilder: (_, _, _) => placeholder,
                ),
        ),
      ),
      title: Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$quality$count$size',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            stateLabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: task.status == OfflineStatus.failed
                  ? CupertinoColors.systemRed.resolveFrom(context)
                  : null,
            ),
          ),
        ],
      ),
      trailing: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => _actions(context, service),
        child: const Icon(
          CupertinoIcons.ellipsis_circle,
          semanticLabel: '管理缓存',
        ),
      ),
      onTap: () => task.completed > 0
          ? _read(context, service)
          : _actions(context, service),
    );
  }

  Future<void> _read(BuildContext context, OfflineCacheService service) async {
    try {
      await showOfflineTask(context, service, task);
    } catch (_) {
      BotToast.showText(text: '无法打开本地图片');
    }
  }

  Future<void> _actions(
    BuildContext context,
    OfflineCacheService service,
  ) async {
    final action = await showCupertinoSelectDialog<_Action>(
      context: context,
      title: task.title,
      cancelText: '取消',
      items: [
        if (task.completed > 0)
          const SelectTileItem(title: '阅读', value: _Action.read),
        if (!removed && running)
          const SelectTileItem(title: '暂停', value: _Action.pause),
        if (!removed && !running && task.status != OfflineStatus.complete)
          SelectTileItem(
            title: task.status == OfflineStatus.failed ? '重试' : '继续',
            value: _Action.resume,
          ),
        SelectTileItem(
          title: running ? '取消并删除' : '删除缓存',
          value: _Action.delete,
          destructive: true,
        ),
      ],
    );
    if (!context.mounted || action == null) return;
    try {
      switch (action) {
        case _Action.read:
          await _read(context, service);
        case _Action.pause:
          await service.pause(task.id);
        case _Action.resume:
          service.resume(task);
        case _Action.delete:
          final confirmed = await showCupertinoConfirmDialog(
            context: context,
            title: '删除离线缓存',
            content: '将删除「${task.title}」的缓存记录及本地图片。',
            confineText: '删除',
            confineTextColor: CupertinoColors.systemRed,
          );
          if (confirmed == true) await service.delete(task.id);
      }
    } catch (_) {
      BotToast.showText(text: '操作失败，请重试');
    }
  }
}
