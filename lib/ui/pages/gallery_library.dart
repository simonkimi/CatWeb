import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import '../../data/controller/db.dart';
import '../../data/controller/site.dart';
import '../../data/database/database.dart';
import '../../data/database/gallery_store.dart';
import '../../data/models/ffi/result/base.dart';
import '../../data/site_runtime/site_definition.dart';
import '../widgets/image_loader.dart';
import 'view_page/viewer_subpage_scaffold.dart';

class GalleryLibrary extends StatefulWidget {
  const GalleryLibrary({super.key, required this.favorites});
  final bool favorites;
  @override
  State<GalleryLibrary> createState() => _LibraryState();
}

class _LibraryState extends State<GalleryLibrary> {
  late final store = context.read<DbService>().galleries;
  late final service = context.read<SiteService>();
  late final facets = store.facets(widget.favorites);
  final sites = <String>{}, categories = <String>{}, labels = <String>{};
  final sessions = <String, Future<SiteService?>>{};
  int limit = 40;
  late Stream<List<LocalGallery>> results = query();
  Stream<List<LocalGallery>> query() =>
      store.watch(widget.favorites, sites, categories, labels, limit + 1);

  Future<SiteService?> session(String uuid) =>
      sessions.putIfAbsent(uuid, () async {
        final matches = (await service.repository.getAll()).where(
          (s) => s.uuid == uuid,
        );
        if (matches.isEmpty) return null;
        final local = SiteService(
          setting: service.setting,
          repository: service.repository,
          runtimeFactory: service.runtimeFactory,
        );
        await local.setNewSite(matches.first, false);
        return local;
      });
  @override
  void dispose() {
    for (final future in sessions.values) {
      future.then((s) => s?.dispose(), onError: (_) {});
    }
    super.dispose();
  }

  Future<void> open(LocalGallery item) async {
    try {
      final target = item.siteUuid == service.currentSite?.dbEntity.uuid
          ? service
          : await session(item.siteUuid);
      final site = target!.currentSite!;
      final endpoint = site.endpoint(item.endpoint);
      if (endpoint.kind != EndpointKind.gallery) {
        throw StateError('Invalid destination');
      }
      final request = restoreGallery(item.navigation);
      if (!mounted) return;
      final outer = Navigator.of(context);
      final inner = GlobalKey<NavigatorState>();
      await outer.push(
        CupertinoPageRoute<void>(
          builder: (_) => Provider<SiteService>.value(
            value: target,
            child: NavigatorPopHandler<void>(
              onPopWithResult: (_) => inner.currentState?.maybePop(),
              child: Navigator(
                key: inner,
                pages: [
                  CupertinoPage<void>(
                    child: ViewerPage(
                      endpoint: endpoint,
                      website: site,
                      requestContext: request,
                      pushed: true,
                    ),
                  ),
                ],
                onDidRemovePage: (_) => outer.pop(),
              ),
            ),
          ),
        ),
      );
    } catch (_) {
      if (mounted) BotToast.showText(text: '无法打开图集，请检查来源站点和页面规则');
    }
  }

  Future<void> remove(String? key) async {
    if (key == null &&
        await showCupertinoDialog<bool>(
              context: context,
              builder: (c) => CupertinoAlertDialog(
                title: const Text('清空所有站点的浏览历史？'),
                content: const Text('本地收藏将保留。'),
                actions: [
                  CupertinoDialogAction(
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text('取消'),
                  ),
                  CupertinoDialogAction(
                    isDestructiveAction: true,
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('清空'),
                  ),
                ],
              ),
            ) !=
            true) {
      return;
    }
    try {
      await store.remove(key, widget.favorites);
    } catch (_) {
      if (mounted) BotToast.showText(text: '移除失败');
    }
  }

  void refreshFilters() {
    setState(() {
      limit = 40;
      results = query();
    });
  }

  Widget filter(
    String name,
    Set<String> selected,
    Map<String, String> choices,
  ) {
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      onPressed: () async {
        final draft = {...selected};
        var search = '';
        final ok = await showCupertinoModalPopup<bool>(
          context: context,
          builder: (c) => StatefulBuilder(
            builder: (c, update) {
              final keys = choices.keys
                  .where((k) => choices[k]!.toLowerCase().contains(search))
                  .toList();
              return Container(
                height: MediaQuery.sizeOf(c).height * .68,
                color: CupertinoColors.systemBackground.resolveFrom(c),
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(c).bottom,
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CupertinoButton(
                            onPressed: () => update(draft.clear),
                            child: const Text('清除'),
                          ),
                          Text(name),
                          CupertinoButton(
                            onPressed: () => Navigator.pop(c, true),
                            child: const Text('完成'),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: CupertinoSearchTextField(
                          placeholder: '搜索$name',
                          onChanged: (s) =>
                              update(() => search = s.trim().toLowerCase()),
                        ),
                      ),
                      Expanded(
                        child: keys.isEmpty
                            ? const Center(child: Text('暂无选项'))
                            : ListView.builder(
                                itemCount: keys.length,
                                itemBuilder: (_, i) {
                                  final k = keys[i];
                                  return CupertinoListTile(
                                    title: Text(choices[k]!),
                                    trailing: draft.contains(k)
                                        ? const Icon(CupertinoIcons.check_mark)
                                        : null,
                                    onTap: () => update(() {
                                      if (!draft.add(k)) draft.remove(k);
                                    }),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
        if (ok != true || !mounted) return;
        selected
          ..clear()
          ..addAll(draft);
        if (selected == sites) categories.clear();
        if (selected != labels) labels.clear();
        refreshFilters();
      },
      child: Text(selected.isEmpty ? '全部$name' : '$name (${selected.length})'),
    );
  }

  Widget filters() => StreamBuilder(
    stream: facets,
    builder: (c, s) {
      final sources = <String, String>{},
          groups = <String, String>{},
          values = <String, String>{};
      for (final row in s.data ?? []) {
        final id = row.data['site_uuid'] as String;
        sources[id] = row.data['site_name'];
        if (sites.isNotEmpty && !sites.contains(id)) continue;
        final group = row.data['category'] as String?;
        if (group == null) continue;
        groups[group] = group.isEmpty ? '未分类' : group;
        if (categories.isEmpty || categories.contains(group)) {
          final label = row.data['label'] as String;
          values[label] = label;
        }
      }
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            filter('站点', sites, sources),
            filter('分类', categories, groups),
            filter('标签', labels, values),
            CupertinoButton(
              onPressed: () {
                sites.clear();
                categories.clear();
                labels.clear();
                refreshFilters();
              },
              child: const Text('重置'),
            ),
          ],
        ),
      );
    },
  );

  Widget cover(LocalGallery item) {
    const placeholder = Icon(
      CupertinoIcons.photo,
      color: CupertinoColors.systemGrey,
    );
    if (item.cover == null) return placeholder;
    return FutureBuilder(
      future: session(item.siteUuid),
      builder: (_, s) {
        final site = s.data?.currentSite;
        if (site == null) return placeholder;
        try {
          return ImageCover(
            repository: site.imageRepository,
            model: ImageResult.fromJson(jsonDecode(item.cover!)),
            enableHero: false,
          );
        } catch (_) {
          return placeholder;
        }
      },
    );
  }

  Widget tile(LocalGallery item) {
    final favorite = widget.favorites;
    final date = DateTime.fromMicrosecondsSinceEpoch(
      (favorite ? item.saved : item.visited)!,
    );
    final now = DateTime.now();
    final day = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    final stamp = date.toString();
    final prefix = day == today
        ? '今天'
        : day == DateTime(now.year, now.month, now.day - 1)
        ? '昨天'
        : stamp.substring(0, 10);
    final primary = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final large = MediaQuery.textScalerOf(context).scale(17) > 22;
    final action = favorite ? '取消本地收藏' : '删除历史';
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.title ?? '未命名图集',
          maxLines: large ? 4 : 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 17,
            height: 1.26,
            fontWeight: FontWeight.w600,
            color: primary,
          ),
        ),
        if (item.subtitle?.trim().isNotEmpty == true) ...[
          const SizedBox(height: 3),
          Text(
            item.subtitle!,
            maxLines: large ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 15, color: secondary),
          ),
        ],
        const SizedBox(height: 5),
        Text(
          '${item.siteName} · $prefix ${stamp.substring(11, 16)}',
          style: TextStyle(fontSize: 14, height: 1.3, color: secondary),
        ),
        if (item.readPage != null)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              item.progressLabel,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: primary,
              ),
            ),
          ),
        StreamBuilder(
          stream: store.labels(item.identity),
          builder: (_, s) {
            final tags = s.data ?? const <String>[];
            if (tags.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                tags.take(3).join(' · '),
                maxLines: large ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: secondary),
              ),
            );
          },
        ),
      ],
    );
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(7),
      child: SizedBox(width: 68, height: 92, child: Center(child: cover(item))),
    );
    final menu = CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(44, 44),
      onPressed: () async {
        final confirmed = await showCupertinoModalPopup<bool>(
          context: context,
          builder: (c) => CupertinoActionSheet(
            actions: [
              CupertinoActionSheetAction(
                isDestructiveAction: true,
                onPressed: () => Navigator.pop(c, true),
                child: Text(action),
              ),
            ],
            cancelButton: CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('取消'),
            ),
          ),
        );
        if (confirmed == true && mounted) await remove(item.identity);
      },
      child: Icon(
        CupertinoIcons.ellipsis_circle,
        size: 22,
        color: secondary,
        semanticLabel: '更多操作，$action',
      ),
    );
    return DecoratedBox(
      key: ValueKey(item.identity),
      decoration: BoxDecoration(
        color: CupertinoColors.systemBackground.resolveFrom(context),
        border: Border(
          bottom: BorderSide(
            width: 0,
            color: CupertinoColors.separator.resolveFrom(context),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => open(item),
                child: DefaultTextStyle.merge(
                  textAlign: TextAlign.start,
                  child: large
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            image,
                            const SizedBox(height: 10),
                            details,
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            image,
                            const SizedBox(width: 12),
                            Expanded(child: details),
                          ],
                        ),
                ),
              ),
            ),
            menu,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
    navigationBar: CupertinoNavigationBar(
      middle: Text(widget.favorites ? '本地收藏' : '浏览历史'),
      trailing: widget.favorites
          ? null
          : CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => remove(null),
              child: const Text('清空'),
            ),
    ),
    child: SafeArea(
      child: Column(
        children: [
          filters(),
          Expanded(
            child: StreamBuilder(
              stream: results,
              builder: (c, s) {
                if (s.hasError) return const Center(child: Text('无法读取本地记录'));
                final items = s.data;
                if (items == null) {
                  return const Center(child: CupertinoActivityIndicator());
                }
                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      sites.isNotEmpty ||
                              categories.isNotEmpty ||
                              labels.isNotEmpty
                          ? '没有符合筛选条件的图集'
                          : widget.favorites
                          ? '暂无本地收藏'
                          : '暂无浏览历史',
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) => i < limit
                      ? tile(items[i])
                      : CupertinoButton(
                          onPressed: () => setState(() {
                            limit += 40;
                            results = query();
                          }),
                          child: const Text('加载更多'),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
