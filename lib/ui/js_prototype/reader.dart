part of 'app.dart';

class _Reader extends StatefulWidget {
  const _Reader(this.page, this.index);
  final _Page page;
  final int index;
  @override
  State<_Reader> createState() => _ReaderState();
}

class _ReaderState extends State<_Reader> {
  bool controls = true;
  final neighbors = <String, ImageLease>{};

  @override
  void initState() {
    super.initState();
    preload();
  }

  // Only known addresses. Never invoke the Reader image provider here.
  void preload() {
    final service = c.downloads;
    if (service == null || service.closed) return;
    final wanted = <String>{};
    for (final i in [index - 1, index + 1]) {
      if (i < 0 || i >= p.items.length) continue;
      final row = p.items[i];
      if (p.suppliedImage[row] != true || row[quality(row)] == null) {
        continue;
      }
      final data = descriptor(row);
      final key = jsonEncode(data);
      wanted.add(key);
      neighbors.putIfAbsent(key, () {
        final lease = service.acquire(data, large: true, priority: 2);
        c.track(lease);
        return lease;
      });
    }
    for (final key in neighbors.keys.toSet().difference(wanted)) {
      unawaited(neighbors.remove(key)!.release());
    }
  }

  final transform = TransformationController();
  late final scroll = ScrollController(initialScrollOffset: 0);
  JsRuntimeClient get c => widget.page.c;
  JsPageStore get p => widget.page.p;
  int get index => widget.index;
  String get mode => c.display['direction'] ?? p.config['direction'] ?? 'ltr';
  double height = 0;
  void select(int i) {
    if (i < 0 || i >= p.items.length) return;
    widget.page.send('selectImage', {'index': i, 'instanceId': p.id});
  }

  void jump(int i) {
    if (mode == 'ttb' && scroll.hasClients) scroll.jumpTo(i * height);
    select(i);
  }

  @override
  void dispose() {
    for (final l in neighbors.values) {
      unawaited(l.release());
    }
    scroll.dispose();
    transform.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_Reader old) {
    super.didUpdateWidget(old);
    preload();
    if (old.index != index && mode != 'ttb') {
      transform.value = Matrix4.identity();
    }
  }

  String quality(RecordData row) {
    final requested = c.display['quality'] ?? 'image';
    return row[requested] != null ? requested : 'image';
  }

  RecordData descriptor(RecordData item) {
    final key = quality(item), data = item[key];
    return {
      if (data is String) 'url': data else ...data as RecordData,
      'quality': key,
    };
  }

  Widget image(int i) {
    final item = p.items[i], url = item[quality(item)];
    if (url == null) {
      return Center(
        child: TextButton(
          onPressed: () => select(i),
          child: Text(p.status['image:${item['itemKey']}'] ?? '加载中…'),
        ),
      );
    }
    return Center(
      child: KeyedSubtree(
        key: ValueKey('image-${url is Map ? url["url"] : url}'),
        child: widget.page.picture(
          descriptor(item),
          large: true,
          height: height,
          fit: switch (c.display['fit'] ?? p.config['fit']) {
            'width' => BoxFit.fitWidth,
            'cover' => BoxFit.cover,
            _ => BoxFit.contain,
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = p.items[index];
    final rtl = mode == 'rtl';
    return Column(
      children: [
        if (controls)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                TextButton(
                  key: const ValueKey('preview'),
                  onPressed: () =>
                      widget.page.send('selectImage', {'index': null}),
                  child: const Text('预览'),
                ),
                IconButton(
                  key: const ValueKey('prevImage'),
                  onPressed: index > 0 ? () => jump(index - 1) : null,
                  icon: const Icon(Icons.navigate_before),
                ),
                Text('${index + 1} / ${p.items.length}'),
                IconButton(
                  key: const ValueKey('nextImage'),
                  onPressed: index + 1 < p.items.length
                      ? () => jump(index + 1)
                      : null,
                  icon: const Icon(Icons.navigate_next),
                ),
                widget.page.next(),
                if (p.config['chapters'] != null)
                  PopupMenuButton<int>(
                    icon: const Icon(Icons.list),
                    onSelected: (i) =>
                        widget.page.send('switchChapter', {'index': i}),
                    itemBuilder: (_) => [
                      for (final (i, title)
                          in (p.config['chapters'] as List).indexed)
                        PopupMenuItem(value: i, child: Text(title)),
                    ],
                  ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.aspect_ratio),
                  onSelected: (v) => c.preference('fit', v),
                  itemBuilder: (_) => [
                    for (final e in {
                      'contain': '完整显示',
                      'width': '适应宽度',
                      'cover': '填充',
                    }.entries)
                      PopupMenuItem(value: e.key, child: Text(e.value)),
                  ],
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.swap_horiz),
                  onSelected: (v) => c.preference('direction', v),
                  itemBuilder: (_) => [
                    for (final e in {
                      'ltr': '向左翻页',
                      'rtl': '向右翻页',
                      'ttb': '连续阅读',
                    }.entries)
                      PopupMenuItem(value: e.key, child: Text(e.value)),
                  ],
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.high_quality),
                  onSelected: (v) => c.preference('quality', v),
                  itemBuilder: (_) => [
                    for (final e in {
                      'image': '默认',
                      'largerImage': '高清',
                      'rawImage': '原图',
                    }.entries)
                      PopupMenuItem(
                        value: e.key,
                        enabled: item[e.key] != null,
                        child: Text(e.value),
                      ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: item[quality(item)] == null
                      ? null
                      : () => c.refreshImage(descriptor(item)),
                ),
                IconButton(
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    builder: (_) => ListView(
                      padding: const EdgeInsets.all(18),
                      children: [
                        Text(displayText(item['title'])),
                        widget.page.metadata(item),
                        widget.page.badges(item),
                        Text(
                          [
                            item['source'],
                            item['rating'],
                            item['ratingClass'],
                          ].whereType<Object>().join(' · '),
                        ),
                        for (final row in item['comments'] ?? [])
                          ListTile(
                            title: Text(row['username']),
                            subtitle: Text(row['content']),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: LayoutBuilder(
            builder: (ctx, size) {
              final old = height;
              height = size.maxHeight;
              if (mode == 'ttb' && (!scroll.hasClients || height != old)) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && scroll.hasClients) {
                    scroll.jumpTo(index * height);
                  }
                });
              }
              final view = mode == 'ttb'
                  ? NotificationListener<ScrollEndNotification>(
                      onNotification: (event) {
                        final next = (event.metrics.pixels / height).round();
                        if (next != index) select(next);
                        return false;
                      },
                      child: ListView.builder(
                        controller: scroll,
                        itemExtent: height,
                        itemCount: p.items.length,
                        itemBuilder: (_, i) => image(i),
                      ),
                    )
                  : image(index);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => controls = !controls),
                onDoubleTap: () => setState(
                  () => transform.value = transform.value.isIdentity()
                      ? Matrix4.diagonal3Values(2, 2, 1)
                      : Matrix4.identity(),
                ),
                onHorizontalDragEnd: mode == 'ttb'
                    ? null
                    : (event) {
                        if (transform.value.isIdentity()) {
                          jump(
                            index +
                                ((event.primaryVelocity! < 0) != rtl ? 1 : -1),
                          );
                        }
                      },
                child: InteractiveViewer(
                  transformationController: transform,
                  panEnabled: !transform.value.isIdentity(),
                  onInteractionEnd: (_) => setState(() {}),
                  maxScale: 5,
                  child: SizedBox.expand(child: view),
                ),
              );
            },
          ),
        ),
        if (controls && p.items.length > 1)
          Slider(
            value: index.toDouble(),
            max: p.items.length - 1.0,
            divisions: p.items.length - 1,
            onChanged: (v) => jump(v.round()),
          ),
      ],
    );
  }
}
