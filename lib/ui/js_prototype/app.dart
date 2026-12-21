import 'dart:io';

import 'package:catweb/data/js_runtime/images.dart';

import 'dart:async';

import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:catweb/ui/widgets/badge.dart';

import 'dart:convert';

import 'package:catweb/data/js_runtime/client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

part 'controls.dart';
part 'reader.dart';

class PrototypeApp extends StatefulWidget {
  const PrototypeApp(
    this.client, {
    super.key,
    this.reload,
    this.toggleSession,
    this.offline,
  });
  final WidgetBuilder? offline;
  final JsRuntimeClient client;
  final Future<void> Function(RecordData?)? reload;
  final Future<void> Function()? toggleSession;
  @override
  State<PrototypeApp> createState() => _PrototypeState();
}

class _PrototypeState extends State<PrototypeApp> {
  JsRuntimeClient get c => widget.client;
  final drawerKey = GlobalKey<ScaffoldState>();
  final messenger = GlobalKey<ScaffoldMessengerState>();
  @override
  void dispose() {
    unawaited(c.close());
    super.dispose();
  }

  Future<void> menu(BuildContext context, String item) async {
    try {
      if (item == 'offline') {
        await Navigator.push(
          context,
          MaterialPageRoute<void>(builder: widget.offline!),
        );
      } else if (item == 'settings') {
        final values = await editOptions(
          context,
          '站点设置',
          c.siteInfo['settings'],
          c.preferences,
        );
        if (values != null && mounted) await widget.reload?.call(values);
      } else if (item == 'cookie') {
        final change = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Cookie 管理'),
            content: Text(
              c.siteInfo['loggedIn'] == true ? '样本会话已登录' : '样本会话未登录',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('切换样本会话并重载'),
              ),
            ],
          ),
        );
        if (change == true && mounted) await widget.toggleSession?.call();
      } else if (item == 'reload') {
        await widget.reload?.call(null);
      } else if (item == 'debug') {
        drawerKey.currentState?.openEndDrawer();
      } else if (item == 'refresh') {
        await c.send('refresh');
      } else if (item == 'filter') {
        final p = c.current!;
        final query = await editOptions(
          context,
          '筛选',
          p.config['filters'],
          p.config['query'] ?? {},
        );
        if (query != null && mounted) {
          await c.send('query', {'query': query, 'instanceId': p.id});
        }
      } else if (item.startsWith('layout:')) {
        await c.preference('layout', item.substring(7));
      } else {
        await c.send('openEntry', {'index': int.parse(item)});
      }
    } catch (e) {
      messenger.currentState?.showSnackBar(SnackBar(content: Text('操作失败 $e')));
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    scaffoldMessengerKey: messenger,
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xff1762ba)),
    darkTheme: ThemeData(
      brightness: Brightness.dark,
      colorSchemeSeed: const Color(0xff72a7ee),
    ),
    home: ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final p = c.current;
        final entries = c.siteInfo['entries'] as List? ?? [];
        if (c.notices.isNotEmpty) {
          final text = c.notices.removeAt(0);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && p == c.current) {
              messenger.currentState?.showSnackBar(
                SnackBar(content: Text(text)),
              );
            }
          });
        }
        return PopScope(
          canPop: c.stores.length <= 1 && c.dialogs.isEmpty,
          onPopInvokedWithResult: (popped, _) {
            if (popped) return;
            if (c.dialogs.isNotEmpty) {
              final e = c.dialogs.removeAt(0);
              c.send('dialogResult', {
                'dialogId': e['dialogId'],
                'value': e['kind'] == 'confirm' ? false : null,
              });
              c.changed();
            } else if (c.stores.length > 1) {
              c.send('dispose');
            }
          },
          child: Stack(
            children: [
              Scaffold(
                key: drawerKey,
                appBar: AppBar(
                  automaticallyImplyLeading: false,
                  leading: c.stores.length > 1
                      ? BackButton(
                          key: const ValueKey('back'),
                          onPressed: () => c.send('dispose'),
                        )
                      : null,
                  title: Text(
                    p?.config['title'] ??
                        switch (p?.kind) {
                          'gallery' => '画廊',
                          'reader' => '阅读器',
                          _ => 'E-Hentai',
                        },
                  ),
                  actions: [
                    if (p?.config['filters'] != null)
                      IconButton(
                        onPressed: () => menu(context, 'filter'),
                        icon: const Icon(Icons.tune),
                      ),
                    for (final (i, a)
                        in (p?.config['actions'] as List? ?? []).indexed)
                      if (a['position'] == 'toolbar')
                        TextButton(
                          onPressed: p!.busy.contains(i)
                              ? null
                              : () => c.send('ruleAction', {'index': i}),
                          child: Text(a['title']),
                        ),
                    PopupMenuButton<String>(
                      onSelected: (v) => menu(context, v),
                      itemBuilder: (_) => [
                        for (final (i, title) in entries.indexed)
                          PopupMenuItem(value: '$i', child: Text(title)),
                        const PopupMenuDivider(),
                        if (p?.kind == 'list')
                          for (final e in {
                            'grid': '网格',
                            'waterfall': '瀑布流',
                            'list': '图文列表',
                          }.entries)
                            PopupMenuItem(
                              value: 'layout:${e.key}',
                              child: Text(e.value),
                            ),
                        if (p != null)
                          const PopupMenuItem(
                            value: 'refresh',
                            child: Text('刷新'),
                          ),
                        if (widget.offline != null)
                          const PopupMenuItem(
                            value: 'offline',
                            child: Text('离线测试与切站'),
                          ),
                        if (widget.reload != null) ...[
                          const PopupMenuItem(
                            value: 'settings',
                            child: Text('站点设置'),
                          ),
                          const PopupMenuItem(
                            value: 'cookie',
                            child: Text('Cookie 管理'),
                          ),
                          const PopupMenuItem(
                            value: 'reload',
                            child: Text('重新加载'),
                          ),
                        ],
                        if (c.measure && widget.reload == null)
                          const PopupMenuItem(
                            value: 'debug',
                            child: Text('调试'),
                          ),
                      ],
                    ),
                  ],
                ),
                endDrawer: c.measure && widget.reload == null
                    ? Drawer(width: 420, child: SafeArea(child: _Debug(c)))
                    : null,
                body: p == null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              c.failure ??
                                  (c.runtimeId == null ? '正在加载…' : '当前没有可用入口'),
                            ),
                            if (widget.reload != null)
                              for (final e in {
                                'settings': '站点设置',
                                'cookie': 'Cookie 管理',
                                'reload': '重新加载',
                              }.entries)
                                TextButton(
                                  onPressed: () => menu(context, e.key),
                                  child: Text(e.value),
                                ),
                          ],
                        ),
                      )
                    : IndexedStack(
                        index: c.stores.length - 1,
                        children: [
                          for (final page in c.stores.values)
                            _Page(c, page, key: ValueKey(page.id)),
                        ],
                      ),
              ),
              if (c.dialogs.isNotEmpty)
                _Interaction(
                  c,
                  c.dialogs.first,
                  key: ValueKey(c.dialogs.first['dialogId']),
                ),
            ],
          ),
        );
      },
    ),
  );
}

class _Page extends StatelessWidget {
  const _Page(this.c, this.p, {super.key});
  final JsRuntimeClient c;
  final JsPageStore p;
  Future<void> send(String command, [RecordData args = const {}]) =>
      c.send(command, {...args, 'instanceId': p.id});

  Widget picture(
    dynamic image, {
    double height = 140,
    bool large = false,
    BoxFit fit = BoxFit.contain,
  }) {
    if (image is String) image = {'url': image};
    if (image == null || image['url'] == null) return SizedBox(height: height);
    if (c.downloads == null) {
      return _thumbnail(image, c.images[image['url']], height, fit);
    }
    if (!p.visible) return SizedBox(height: height, width: height * .75);
    final key = jsonEncode(image);
    return _NativePicture(
      c,
      image,
      height,
      fit,
      large,
      key: ValueKey((key, c.versions[key], large)),
    );
  }

  Widget metadata(RecordData item) => GestureDetector(
    onTap: () => send('user', {'itemKey': item['itemKey']}),
    child: Text(
      [
        item['uploader'] ?? item['subtitle'],
        item['language'],
        item['uploadTime'],
        if ((item['rating'] ?? 0) > 0) '★ ${item['rating']}',
        if ((item['imageCount'] ?? 0) > 0) '${item['imageCount']} 张',
      ].where((v) => v != null && v != '').join(' · '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );
  Widget badges(RecordData item) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final key in ['tags', 'badges'])
          for (final (i, b) in (item[key] as List? ?? []).indexed)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: GestureDetector(
                onTap: key == 'tags'
                    ? null
                    : () => send('badge', {
                        'itemKey': item['itemKey'],
                        'index': i,
                      }),
                child: SlimBadge(text: displayText(b), fontSize: 12),
              ),
            ),
      ],
    ),
  );
  Widget status(String kind) {
    final value = p.status[kind];
    if (value == null || value == 'ready') return const SizedBox.shrink();
    if (value == 'loading') {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(kind == 'comments' ? '评论等待放行…' : '加载中…'),
      );
    }
    return TextButton(
      onPressed: () => send('retry', {'kind': kind}),
      child: Text('$value · 重试'),
    );
  }

  Widget next() => p.config['hasNext'] == true
      ? TextButton(
          onPressed: () => send('loadNextPage'),
          key: const ValueKey('next'),
          child: const Text('下一页'),
        )
      : const SizedBox.shrink();
  Widget previews(List items) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      for (final (i, item) in items.indexed)
        InkWell(
          key: ValueKey('thumb-$i'),
          onTap: () => send(p.kind == 'reader' ? 'selectImage' : 'openReader', {
            'index': i,
            'preview': true,
          }),
          child: SizedBox(
            width: 87,
            height: 116,
            child: picture(item['cover'], height: 116),
          ),
        ),
    ],
  );
  @override
  Widget build(BuildContext context) {
    final items = p.items;
    final f = p.fields;
    final selected = p.config['selected'] as int?;
    if (p.kind == 'reader' && selected != null && selected < items.length) {
      return _Reader(this, selected);
    }
    if (p.kind == 'list') {
      final layout = c.display['layout'] ?? p.config['layout'] ?? 'list';
      return Column(
        children: [
          if (p.config['search'] == true) _Search(c, p),
          status('main'),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('${items.length} 项'),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final cat in p.config['tabs'] ?? [])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            key: ValueKey('category-${cat["value"]}'),
                            selected: p.config['category'] == cat['value'],
                            label: Text(cat['title']),
                            onSelected: (_) =>
                                send('selectCategory', {'value': cat['value']}),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (p.config['sort'] != null)
                PopupMenuButton(
                  onSelected: (v) => send('query', {
                    'query': {'sort': v},
                  }),
                  itemBuilder: (_) => [
                    for (final sort in p.config['sort'])
                      PopupMenuItem(
                        value: sort['value'],
                        child: Text(sort['title']),
                      ),
                  ],
                ),
              if (p.config['hasPrev'] == true)
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => send('loadPrevPage'),
                ),
              if (p.config['totalPages'] != null)
                PopupMenuButton<int>(
                  icon: const Icon(Icons.numbers),
                  onSelected: (v) => send('jump', {'page': v}),
                  itemBuilder: (_) => [
                    for (int i = 1; i <= p.config['totalPages']; i++)
                      PopupMenuItem(value: i, child: Text('第 $i 页')),
                  ],
                ),
              next(),
            ],
          ),
          Expanded(
            child: _AnchoredList(
              p,
              layout,
              child: RefreshIndicator(
                onRefresh: () => send('refresh'),
                child: layout != 'list'
                    ? WaterfallFlow.builder(
                        gridDelegate:
                            const SliverWaterfallFlowDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 210,
                            ),
                        itemCount: items.length,
                        itemBuilder: (ctx, i) {
                          final row = items[i], cover = row['cover'];
                          final ratio =
                              cover is Map && (cover['width'] ?? 0) > 0
                              ? cover['height'] / cover['width']
                              : 1.33;
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () =>
                                  send('tapItem', {'itemKey': row['itemKey']}),
                              child: Column(
                                children: [
                                  picture(
                                    cover,
                                    height: layout == 'grid'
                                        ? 210
                                        : (150.0 * ratio)
                                              .clamp(80.0, 380.0)
                                              .toDouble(),
                                  ),
                                  Text(displayText(row['title']), maxLines: 2),
                                  badges(row),
                                ],
                              ),
                            ),
                          );
                        },
                      )
                    : ListView.builder(
                        primary: true,
                        physics: const AlwaysScrollableScrollPhysics(),
                        key: PageStorageKey(p.id),
                        itemExtent: 128,
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final item = items[i];
                          return Card(
                            key: ValueKey(item['itemKey']),
                            elevation: 0,

                            child: InkWell(
                              key: ValueKey('row-$i'),
                              onTap: () =>
                                  send('tapItem', {'itemKey': item['itemKey']}),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: picture(
                                        item['cover'],
                                        height: 100,
                                      ),
                                    ),
                                    const SizedBox(width: 20),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            displayText(item['title']),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          metadata(item),
                                          badges(item),
                                        ],
                                      ),
                                    ),
                                    if (c.measure &&
                                        i == 0 &&
                                        p.config['actions']?.first?['title'] ==
                                            '收藏首项')
                                      IconButton(
                                        key: const ValueKey('favorite'),
                                        onPressed: () => send('ruleAction'),
                                        icon: Icon(
                                          item['favorite'] == true
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                        ),
                                      )
                                    else
                                      Icon(
                                        item['favorite'] == true
                                            ? Icons.favorite
                                            : Icons.chevron_right,
                                        key: ValueKey('marker-$i'),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),
        ],
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListView(
          key: PageStorageKey(p.id),
          padding: const EdgeInsets.all(20),
          children: [
            status('main'),
            if (p.kind == 'gallery') ...[
              Row(
                children: [
                  KeyedSubtree(
                    key: ValueKey("cover-${f['cover']?['url']}"),
                    child: picture(f['cover']),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          f['title'] ?? '',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        metadata(f),
                        const SizedBox(height: 12),
                        if (p.status['main'] == 'ready' &&
                            p.config['readable'] == true)
                          FilledButton(
                            key: const ValueKey('read'),
                            onPressed: () => send('openReader', {'index': 0}),
                            child: const Text('阅读'),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (f['favorite'] == true)
                Text('已收藏 · ${f['favoriteName'] ?? ''}'),
              badges(f),
              if (f['description']?.isNotEmpty == true) Text(f['description']),
              for (final entry in (f['info'] as Map? ?? {}).entries)
                Text('${entry.key}  ${entry.value}'),
              Wrap(
                children: [
                  for (final (i, a)
                      in (p.config['actions'] as List? ?? []).indexed)
                    if (a['position'] == 'primary' && a['title'] != '合批测试')
                      TextButton(
                        key: ValueKey('action-$i'),
                        onPressed: p.busy.contains(i)
                            ? null
                            : () => send('ruleAction', {'index': i}),
                        child: Text(a['title']),
                      ),
                  for (final (i, ch) in (f['chapters'] as List? ?? []).indexed)
                    ActionChip(
                      label: Text(ch['title']),
                      onPressed: () => send('chapter', {'index': i}),
                    ),
                ],
              ),
              previews(f['previews'] ?? []),
              if (f['previews']?.isNotEmpty == true)
                TextButton(
                  key: const ValueKey('more'),
                  onPressed: () => send('openReader'),
                  child: const Text('加载更多'),
                ),
              if (c.measure && p.config['actions']?.first?['title'] == '合批测试')
                TextButton(
                  key: const ValueKey('batch'),
                  onPressed: () => send('ruleAction'),
                  child: const Text('测试合批'),
                ),
              const Divider(),
              const Text('评论'),
              for (final kind in p.status.keys.where((k) => k != 'main'))
                status(kind),
              for (final comment in f['comments'] ?? [])
                ListTile(
                  title: Text(comment['username']),
                  subtitle: Text(comment['content']),
                ),
              if (p.config['submit'] == true)
                _Composer(c, p, key: ValueKey(p.submitted)),
              for (final (i, r)
                  in (f['recommendations'] as List? ?? []).indexed)
                ListTile(
                  leading: picture(r['cover'], height: 48),
                  title: Text(displayText(r['title'])),
                  onTap: () => send('recommendation', {'index': i}),
                ),
            ] else ...[
              if (p.config['lastPosition'] != null)
                TextButton(
                  key: const ValueKey('resume'),
                  onPressed: () =>
                      send('selectImage', {'index': p.config['lastPosition']}),
                  child: Text('继续阅读第 ${p.config['lastPosition'] + 1} 张'),
                ),
              previews(items),
              next(),
            ],
          ],
        ),
      ),
    );
  }
}

class _Debug extends StatelessWidget {
  const _Debug(this.c);
  final JsRuntimeClient c;
  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 4,
    child: Column(
      children: [
        ListTile(
          title: const Text('EH · 本地样本'),
          trailing: TextButton(
            onPressed: () => c.send('reset'),
            child: const Text('重置'),
          ),
        ),
        const TabBar(
          tabs: [
            Tab(text: '请求'),
            Tab(text: '实例'),
            Tab(text: '更新'),
            Tab(text: '错误'),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              ListView(
                children: [
                  for (final kind in [
                    '*',
                    'list',
                    'gallery',
                    'comments',
                    'reader',
                    'image',
                  ])
                    SwitchListTile(
                      title: Text('暂停 ${kind == '*' ? '全部' : kind}'),
                      value: c.held.contains(kind),
                      onChanged: (v) =>
                          c.control(v ? 'hold' : 'auto', kind: kind),
                    ),
                  for (final r in c.pending.values)
                    ListTile(
                      title: Text("#${r['requestId']} ${r['kind']}"),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r['url']),
                          Wrap(
                            children: [
                              for (final a in ['release', 'fail'])
                                TextButton(
                                  onPressed: () =>
                                      c.control(a, requestId: r['requestId']),
                                  child: Text(a == 'fail' ? '失败' : '放行'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ...records(['requestTrace', 'read', 'parse', 'discarded']),
                ],
              ),
              ListView(
                children: [
                  for (final p in c.stores.values)
                    ListTile(
                      title: Text('#${p.id} ${p.kind}'),
                      subtitle: Text(p.visible ? '显示' : '隐藏'),
                    ),
                  ...records(['navigation']),
                ],
              ),
              ListView(
                children: [
                  SelectableText(jsonEncode(c.summary)),
                  ...records([
                    'generated',
                    'sent',
                    'received',
                    'applied',
                    'frame',
                    'updateBatch',
                  ]),
                ],
              ),
              ListView(children: records(['diagnostic'])),
            ],
          ),
        ),
        Wrap(
          children: [
            for (final log in [true, false])
              TextButton(
                onPressed: () => Clipboard.setData(
                  ClipboardData(
                    text: log ? c.jsonLines : jsonEncode(c.summary),
                  ),
                ),
                child: Text(log ? '复制 JSONL' : '复制汇总'),
              ),
          ],
        ),
      ],
    ),
  );
  List<Widget> records(List<String> types) => [
    for (final e in c.events.reversed.where((e) => types.contains(e['type'])))
      ExpansionTile(
        title: Text(
          "${e['type']} · ${e['instanceId'] ?? '-'} / ${e['batchId'] ?? e['state'] ?? '-'}",
        ),
        children: [
          SelectableText(const JsonEncoder.withIndent('  ').convert(e)),
        ],
      ),
  ];
}

class _NativePicture extends StatefulWidget {
  const _NativePicture(
    this.client,
    this.data,
    this.height,
    this.fit,
    this.large, {
    super.key,
  });
  final JsRuntimeClient client;
  final RecordData data;
  final double height;
  final BoxFit fit;
  final bool large;
  @override
  State<_NativePicture> createState() => _NativePictureState();
}

class _NativePictureState extends State<_NativePicture> {
  late final ImageLease lease;
  @override
  void initState() {
    super.initState();
    final c = widget.client;
    lease = c.downloads!.acquire(
      widget.data,
      large: widget.large,
      priority: widget.large ? 0 : 1,
      refresh: c.refreshes.remove(jsonEncode(widget.data)),
    );
    c.track(lease);
  }

  @override
  void dispose() {
    unawaited(lease.release());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (lease.failure != null) {
      return IconButton(
        icon: const Icon(Icons.refresh),
        onPressed: () => widget.client.refreshImage(widget.data),
      );
    }
    final path = lease.path;
    if (path != null) {
      return Image.file(File(path), height: widget.height, fit: widget.fit);
    }
    return _thumbnail(widget.data, lease.bytes, widget.height, widget.fit);
  }
}

Widget _thumbnail(
  RecordData image,
  Uint8List? bytes,
  double height,
  BoxFit fit,
) {
  if (bytes == null) {
    return SizedBox(
      height: height,
      width: height * .75,
      child: const Icon(Icons.photo_outlined),
    );
  }
  final crop = image['crop'];
  if (crop == null) {
    return Image.memory(
      bytes,
      width: fit == BoxFit.contain ? null : double.infinity,
      height: height,
      fit: fit,
    );
  }
  return SizedBox(
    height: height,
    width: height * .75,
    child: FittedBox(
      child: ClipRect(
        child: SizedBox(
          width: (crop['width'] as num).toDouble(),
          height: (crop['height'] as num).toDouble(),
          child: Stack(
            children: [
              Positioned(
                left: -(crop['x'] as num).toDouble(),
                top: -(crop['y'] as num).toDouble(),
                child: Image.memory(bytes),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
