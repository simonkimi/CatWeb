import 'dart:async';
import 'dart:convert';

import 'package:catweb/data/js_runtime/client.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

Future<void> launchPrototype(
  String sdk,
  String site,
  String fixtures,
  String images,
) async {
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  final client = await JsRuntimeClient.create(sdk, site, fixtures, images);
  runApp(PrototypeApp(client));
}

class PrototypeApp extends StatefulWidget {
  const PrototypeApp(this.client, {super.key});
  final JsRuntimeClient client;
  @override
  State<PrototypeApp> createState() => _PrototypeState();
}

class _PrototypeState extends State<PrototypeApp> {
  JsRuntimeClient get c => widget.client;
  final drawerKey = GlobalKey<ScaffoldState>();
  @override
  void dispose() {
    unawaited(c.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff15665e)),
      scaffoldBackgroundColor: const Color(0xfff7f8f6),
    ),
    home: ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final p = c.current;
        return Scaffold(
          key: drawerKey,
          appBar: AppBar(
            leading: c.stores.length > 1
                ? BackButton(
                    key: const ValueKey('back'),
                    onPressed: () => c.send('dispose'),
                  )
                : null,
            title: Text(switch (p?.kind) {
              'gallery' => '画廊',
              'reader' => '阅读器',
              _ => '我的收藏',
            }),
            actions: [
              TextButton.icon(
                onPressed: () => drawerKey.currentState?.openEndDrawer(),
                icon: const Icon(Icons.tune),
                label: Text('调试 · ${c.pending.length}'),
              ),
              const SizedBox(width: 12),
            ],
          ),
          endDrawer: Drawer(width: 420, child: SafeArea(child: _Debug(c))),
          body: p == null
              ? Center(child: Text(c.failure ?? '正在打开收藏…'))
              : IndexedStack(
                  index: c.stores.length - 1,
                  children: [
                    for (final page in c.stores.values)
                      _Page(c, page, key: ValueKey(page.id)),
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
  Widget picture(dynamic image, {double height = 140}) {
    final bytes = c.picture(image);
    if (bytes == null && c.failedImage(image)) {
      return IconButton(
        icon: const Icon(Icons.refresh),
        onPressed: () => c.picture(image, refresh: true),
      );
    }
    if (bytes == null) {
      return SizedBox(
        height: height,
        width: height * .75,
        child: const Icon(Icons.photo_outlined),
      );
    }
    final crop = image['crop'];
    if (crop == null) {
      return Image.memory(bytes, height: height, fit: BoxFit.contain);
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
      onPressed: () => c.send('retry', {'kind': kind}),
      child: Text('$value · 重试'),
    );
  }

  Widget next() => p.config['hasNext'] == true
      ? TextButton(
          onPressed: () => c.send('loadNextPage'),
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
          onTap: () => c.send(
            p.kind == 'reader' ? 'selectImage' : 'openReader',
            {'index': i},
          ),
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
    if (p.kind == 'list') {
      return Column(
        children: [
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
                            onSelected: (_) => c.send('selectCategory', {
                              'value': cat['value'],
                            }),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              next(),
            ],
          ),
          Expanded(
            child: ListView.builder(
              key: PageStorageKey(p.id),
              itemExtent: 128,
              itemCount: items.length,
              itemBuilder: (context, i) {
                final item = items[i];
                return Card(
                  key: ValueKey(item['itemKey']),
                  elevation: 0,
                  color: Colors.white,
                  child: InkWell(
                    key: ValueKey('row-$i'),
                    onTap: () =>
                        c.send('tapItem', {'itemKey': item['itemKey']}),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: picture(item['cover'], height: 100),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Text(
                              item['title'],
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          if (c.measure && i == 0)
                            IconButton(
                              key: const ValueKey('favorite'),
                              onPressed: () => c.send('ruleAction'),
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
                        Text(f['subtitle'] ?? ''),
                        const SizedBox(height: 12),
                        if (p.status['main'] == 'ready')
                          FilledButton(
                            key: const ValueKey('read'),
                            onPressed: () => c.send('openReader', {'index': 0}),
                            child: const Text('阅读'),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              previews(f['thumbnails'] ?? []),
              if (f['thumbnails'] != null)
                TextButton(
                  key: const ValueKey('more'),
                  onPressed: () => c.send('openReader'),
                  child: const Text('加载更多'),
                ),
              if (c.measure)
                TextButton(
                  key: const ValueKey('batch'),
                  onPressed: () => c.send('ruleAction'),
                  child: const Text('测试合批'),
                ),
              const Divider(),
              const Text('评论'),
              status('comments'),
              for (final comment in f['comments'] ?? [])
                ListTile(
                  title: Text(comment['username']),
                  subtitle: Text(comment['content']),
                ),
            ] else if (selected == null || selected >= items.length) ...[
              if (p.config['lastPosition'] != null)
                TextButton(
                  key: const ValueKey('resume'),
                  onPressed: () => c.send('selectImage', {
                    'index': p.config['lastPosition'],
                  }),
                  child: Text('继续阅读第 ${p.config['lastPosition'] + 1} 张'),
                ),
              previews(items),
              next(),
            ] else ...[
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(
                    key: const ValueKey('preview'),
                    onPressed: () => c.send('selectImage', {'index': null}),
                    child: const Text('预览'),
                  ),
                  IconButton(
                    key: const ValueKey('prevImage'),
                    onPressed: selected > 0
                        ? () => c.send('selectImage', {'index': selected - 1})
                        : null,
                    icon: const Icon(Icons.navigate_before),
                  ),
                  Text('${selected + 1} / ${items.length}'),
                  IconButton(
                    key: const ValueKey('nextImage'),
                    onPressed: selected + 1 < items.length
                        ? () => c.send('selectImage', {'index': selected + 1})
                        : null,
                    icon: const Icon(Icons.navigate_next),
                  ),
                  next(),
                ],
              ),
              if (items[selected]['image'] != null)
                KeyedSubtree(
                  key: ValueKey('image-${items[selected]["image"]["url"]}'),
                  child: picture(
                    items[selected]['image'],
                    height: MediaQuery.sizeOf(context).height * .64,
                  ),
                )
              else
                TextButton(
                  onPressed: () => c.send('selectImage', {'index': selected}),
                  child: Text(
                    p.status['image:${items[selected]['itemKey']}'] ?? '加载中…',
                  ),
                ),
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
