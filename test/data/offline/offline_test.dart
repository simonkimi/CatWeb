import 'dart:async';

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/database/tables/offline_cache.dart';
import 'package:catweb/data/demo_sites/safebooru_definition.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/offline/offline_cache_service.dart';
import 'package:catweb/data/offline/offline_manifest.dart';
import 'package:catweb/data/offline/site_cache_scheduler.dart';
import 'package:catweb/data/reader/reader_layout.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/offline/cache_button.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('两个站点各自并发 3，同站图库轮流获取名额，支持运行中调整', () async {
    final a = SiteCacheScheduler(3), b = SiteCacheScheduler(3);
    final scope = CancellationScope();
    final active = <String, Completer<void>>{};
    final starts = <String>[];
    final release = Completer<void>();
    Future<void> work(String key) async {
      starts.add(key);
      final gate = Completer<void>();
      active[key] = gate;
      await Future.any([gate.future, release.future]);
      active.remove(key);
    }

    final pending = [
      a.run(scope, 12, (i) => work('A1-$i')),
      a.run(scope, 12, (i) => work('A2-$i')),
      b.run(scope, 12, (i) => work('B-$i')),
    ];
    expect(active.keys, ['A1-0', 'A1-1', 'A1-2', 'B-0', 'B-1', 'B-2']);
    active['A1-0']!.complete();
    active['A1-1']!.complete();
    await Future<void>.delayed(Duration.zero);
    expect(active.keys.where((k) => k.startsWith('A')), hasLength(3));
    expect(active.containsKey('A2-0'), isTrue);
    a.limit = 1;
    active['A1-2']!.complete();
    await Future<void>.delayed(Duration.zero);
    expect(active.length, 5);
    a.limit = 4;
    expect(active.length, 7);
    expect(active.keys.where((k) => k.startsWith('B')), hasLength(3));
    release.complete();
    await Future.wait(pending);
    expect(starts.toSet(), hasLength(36));
  });

  test('取消活动任务或任务抛错后释放并发，其他图库继续', () async {
    final queue = SiteCacheScheduler(1);
    final cancel = CancellationScope();
    final gate = Completer<void>();
    final starts = <int>[];
    final first = queue.run(cancel, 8, (index) async {
      starts.add(index);
      await gate.future;
    });
    final second = queue.run(CancellationScope(), 2, (_) async {
      throw StateError('disk');
    });
    final last = queue.run(
      CancellationScope(),
      2,
      (i) async => starts.add(10 + i),
    );
    final errors = [
      expectLater(first, throwsA(isA<CancellationException>())),
      expectLater(second, throwsStateError),
    ];
    cancel.cancel();
    expect(starts, [0]);
    gate.complete();
    await Future.wait([...errors, last]);
    expect(starts, [0, 10, 11]);
  });

  test('v7 新库重启只暂停未完成任务，来源身份区分筛选、画质和站点', () async {
    final db = AppDataBase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    expect(databaseFileVersion, 7);
    expect(db.schemaVersion, 1);
    final dao = db.offlineCacheDao;
    OfflineTask create({
      String search = 'a',
      String site = 'A',
      ImageQuality quality = ImageQuality.original,
    }) => createOfflineTask(
      uuid: site,
      siteName: 'site',
      title: 'test',
      quality: quality,
      layout: const ReaderLayout(
        ReaderDirection.ltr,
        ReaderDisplayType.doubleCover,
      ),
      source: OfflineSource('list', 'image', RequestContext(), {
        'search': search,
        'tag': 1,
      }),
    );
    final task = create();
    expect(task.identity, create().identity);
    expect({
      task.identity,
      create(site: 'B').identity,
      create(search: 'b').identity,
      create(quality: ImageQuality.larger).identity,
    }, hasLength(4));
    final all = [
      for (final state in OfflineStatus.values)
        create().copyWith(status: state),
    ];
    for (final t in all) {
      await dao.add(t);
    }
    await dao.recover();
    for (final t in all) {
      expect(
        (await dao.task(t.id)).status,
        [OfflineStatus.failed, OfflineStatus.complete].contains(t.status)
            ? t.status
            : OfflineStatus.paused,
      );
    }
  });

  test('规则决定选择项，直连仅默认，脚本动态结果允许所有画质', () {
    final site = const SiteCompiler().compile(buildSafebooruDefinition('test'));
    final reader = site.endpoint('safebooru-reader');
    expect(cacheQualities(site, reader), [
      ImageQuality.defaultQ,
      ImageQuality.original,
    ]);
    expect(
      cacheQualities(
        site,
        reader.copyWith(source: const EndpointSource.directImage()),
      ),
      [ImageQuality.defaultQ],
    );
    expect(
      cacheQualities(
        site,
        reader.copyWith(
          source: const EndpointSource.script(source: 'return {}'),
        ),
      ),
      ImageQuality.values,
    );
  });

  for (final total in [null, 1000, 1001]) {
    testWidgets('单画质也要选择，数量和警告阈值 $total', (tester) async {
      ImageQuality? result;
      await tester.pumpWidget(
        CupertinoApp(
          home: Builder(
            builder: (context) => CupertinoButton(
              onPressed: () async {
                result = await chooseCacheQuality(context, [
                  ImageQuality.defaultQ,
                ], total);
              },
              child: const Text('缓存'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('缓存'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('共 '),
        total == null ? findsNothing : findsOneWidget,
      );
      expect(
        find.textContaining(largeCacheWarning),
        total == 1001 ? findsOneWidget : findsNothing,
      );
      await tester.tap(find.text('默认画质'));
      await tester.pumpAndSettle();
      expect(result, ImageQuality.defaultQ);
    });
  }
}
