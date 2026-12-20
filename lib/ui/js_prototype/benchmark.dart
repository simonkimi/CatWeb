part of 'acceptance.dart';

// One process per round. Keep only aggregate counters between actions.
Future<void> benchmark(
  String sdk,
  String site,
  String fixtures,
  String images,
  Future<void> Function() frame,
  Future<void> Function(Offset) tap,
) async {
  final timings = <List<int>>[];
  final binding = WidgetsBinding.instance;
  final hz = binding.platformDispatcher.views.first.display.refreshRate;
  void collect(List<ui.FrameTiming> frames) {
    for (final f in frames) {
      timings.add([
        f.frameNumber,
        f.buildDuration.inMicroseconds,
        f.rasterDuration.inMicroseconds,
        f.totalSpan.inMicroseconds,
      ]);
    }
  }

  binding.addTimingsCallback(collect);
  final wall = Stopwatch()..start();
  final baseline = ProcessInfo.currentRss;
  void record(String name, RecordData fields) {
    stdout.writeln(
      'SAMPLE ${jsonEncode({'name': name, 'atUs': wall.elapsedMicroseconds, 'rss': ProcessInfo.currentRss, 'peak': ProcessInfo.maxRss, 'delta': ProcessInfo.currentRss - baseline, ...fields})}',
    );
  }

  Future<JsRuntimeClient> create([bool large = false]) =>
      JsRuntimeClient.create(
        sdk,
        site,
        sample(fixtures, large),
        images,
        measure: true,
        performance: true,
      );
  Future<void> close(JsRuntimeClient c, String name) async {
    final sw = Stopwatch()..start();
    await c.close();
    record(name, {
      ...await c.terminal.future,
      'closeUs': sw.elapsedMicroseconds,
      'runtimeId': c.runtimeId,
    });
  }

  Future<void> stats(JsRuntimeClient c, String name, {bool gc = false}) async {
    await c.send('resources', {'gc': gc});
    final values = <String, dynamic>{};
    for (final e in c.events) {
      if (['hostStats', 'resources'].contains(e['type'])) values.addAll(e);
    }
    require(
      values.containsKey('nodes') && values.containsKey('subscriptions'),
      'missing stats',
    );
    values.remove('type');
    record(name, values);
    c.events.clear();
  }

  for (final id in ['small', 'long', 'comments', 'cycles', 'repeat']) {
    final sw = Stopwatch()..start();
    final c = await create(id == 'long');
    final key = GlobalKey();
    runApp(
      RepaintBoundary(
        key: key,
        child: PrototypeApp(c, key: UniqueKey()),
      ),
    );
    await frame();
    final replay = Replay(c, key, frame, (fn) => fn(), tap, (_) async {});
    void save(String step) {
      require(
        c.failure == null && !c.events.any((e) => e['type'] == 'diagnostic'),
        'failed $step',
      );
      final rows = c.events;
      int sum(String field) =>
          rows.fold(0, (n, e) => n + (e[field] as int? ?? 0));
      final sent = rows.where((e) => e['type'] == 'sent').toList();
      require(
        sent.length == rows.where((e) => e['type'] == 'applied').length,
        'missing batch',
      );
      record('$id.$step', {
        'runtimeId': c.runtimeId,
        'actionId': c.lastAction,
        'visibleUs': sw.elapsedMicroseconds,
        'frame': binding.platformDispatcher.frameData.frameNumber,
        'count': c.current!.items.length,
        'batches': sent.length,
        'bytes': sent.fold<int>(0, (n, e) => n + (e['bytes'] as int)),
        if (rows.any((e) => e['type'] == 'received'))
          'firstBatchUs': rows.firstWhere((e) => e['type'] == 'received')['at'],
        for (final field in [
          'workerUs',
          'contextUs',
          'sdkUs',
          'siteUs',
          'setupUs',
          'commandUs',
          'jobsUs',
          'parseUs',
          'snapshotUs',
          'serializationUs',
          'decodeUs',
          'applyUs',
        ])
          field: sum(field),
      });
      c.events.clear();
    }

    save('open');
    require(replay.textIs(id == 'long' ? '1000 项' : '星河'), 'first screen');
    await stats(c, '$id.initial');
    Future<void> click(String name, [String? label]) async {
      final e = replay.lookup(name);
      if (name != 'back') {
        await Scrollable.ensureVisible(
          e,
          duration: Duration.zero,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
        await frame();
      }
      final b = e.renderObject! as RenderBox;
      final pos = b.localToGlobal(b.size.center(Offset.zero));
      sw.reset();
      await replay.step(name, () => tap(pos));
      save(label ?? name);
    }

    switch (id) {
      case 'small':
        await click('category-0');
        require(replay.textIs('风景精选'), 'category');
        await click('category-null');
        await click('next');
        require(replay.textIs('5 项'), 'five');
        await click('row-1');
        await click('read');
        replay.picture('image', '102-1');
        await click('back', 'gallery');
        await click('back', 'list');
      case 'long':
        await replay.row(1000);
        await click('next');
        require(replay.textIs('1050 项'), 'append');
        await replay.row(1);
        await click('favorite');
        require(c.current!.items.first['favorite'] == true, 'favorite');
        sw.reset();
        await replay.row(1050);
        save('scroll');
      case 'comments':
        await click('row-1');
        final page = c.current!;
        final old = jsonEncode(page.fields);
        double offset() => replay.visible
            .whereType<StatefulElement>()
            .map((e) => e.state)
            .whereType<ScrollableState>()
            .first
            .position
            .pixels;
        final before = offset();
        sw.reset();
        await replay.release('comments');
        save('release');
        require(
          replay.textIs('星河的独立评论') &&
              offset() == before &&
              jsonEncode({...page.fields}..remove('comments')) == old,
          'comments',
        );
      case 'cycles':
      case 'repeat':
        final parent = c.current;
        for (int i = 1; i <= 50; i++) {
          if (id == 'cycles') {
            await click('row-1', 'gallery$i');
            await click('read', 'reader$i');
            replay.picture('image', '102-1');
            await click('back', 'return$i');
            await click('back', 'list$i');
          } else {
            sw.reset();
            await replay.cmd('repeatParse', 'repeatParse');
            save('parse$i');
          }
          require(
            c.current == parent && replay.textIs('星河') && c.pending.isEmpty,
            'cycle $i',
          );
          await stats(c, '$id.$i');
        }
    }
    await stats(c, '$id.natural');
    await stats(c, '$id.gc', gc: true);
    await c.send('dispose');
    await frame();
    await stats(c, '$id.disposed');
    await close(c, '$id.closed');
  }
  for (int i = 1; i <= 20; i++) {
    final sw = Stopwatch()..start();
    final c = await create();
    require(c.current?.items.length == 3, 'reload');
    record('new.$i', {
      'initUs': sw.elapsedMicroseconds,
      'runtimeId': c.runtimeId,
    });
    await close(c, 'close.$i');
  }
  final a = await create(), b = await create();
  require(
    a.runtimeId != b.runtimeId &&
        a.current!.items.first['id'] == b.current!.items.first['id'],
    'session',
  );
  await a.send('ruleAction');
  await b.send('loadNextPage');
  require(
    a.current!.items.first['favorite'] == true &&
        a.current!.items.length == 3 &&
        b.current!.items.first['favorite'] != true,
    'isolation',
  );
  await close(a, 'dual.a');
  await b.send('ruleAction');
  require(
    b.current!.items.length == 5 && b.current!.items.first['favorite'] == true,
    'survivor',
  );
  await close(b, 'dual.b');
  // Raster timings are batched. Wait for the last measured UI frame.
  final last = binding.platformDispatcher.frameData.frameNumber;
  final limit = Stopwatch()..start();
  while (timings.isEmpty || timings.last.first < last) {
    require(limit.elapsed.inSeconds < 10, 'FrameTiming unavailable');
    await frame();
  }
  binding.removeTimingsCallback(collect);
  record('frames', {'hz': hz, 'timings': timings});
  stdout.writeln('PHASE3_OK');
  await stdout.flush();
  exit(0);
}
