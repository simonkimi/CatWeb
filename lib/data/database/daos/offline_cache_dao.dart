import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/offline_cache.dart';

part 'offline_cache_dao.g.dart';

@DriftAccessor(tables: [OfflineCacheTable, OfflineCacheImageTable])
class OfflineCacheDao extends DatabaseAccessor<AppDataBase>
    with _$OfflineCacheDaoMixin {
  OfflineCacheDao(super.attachedDatabase);

  Future<void> recover() async {
    await (update(offlineCacheTable)..where(
          (t) => t.status.isInValues([
            OfflineStatus.queued,
            OfflineStatus.scanning,
            OfflineStatus.downloading,
          ]),
        ))
        .write(
          const OfflineCacheTableCompanion(status: Value(OfflineStatus.paused)),
        );
  }

  Stream<List<OfflineTask>> watchAll() => (select(
    offlineCacheTable,
  )..orderBy([(t) => OrderingTerm.desc(t.created)])).watch();

  Future<OfflineTask?> find(String identity) =>
      (select(offlineCacheTable)
            ..where((t) => t.identity.equals(identity))
            ..orderBy([(t) => OrderingTerm.desc(t.created)])
            ..limit(1))
          .getSingleOrNull();

  Future<OfflineTask> task(String id) =>
      (select(offlineCacheTable)..where((t) => t.id.equals(id))).getSingle();

  Future<void> add(OfflineTask task) => into(offlineCacheTable).insert(task);

  Future<void> status(String id, OfflineStatus status, [String? message]) =>
      (update(offlineCacheTable)..where((t) => t.id.equals(id))).write(
        OfflineCacheTableCompanion(
          status: Value(status),
          message: Value(message),
        ),
      );

  Future<List<OfflinePage>> pages(String id) =>
      (select(offlineCacheImageTable)
            ..where((t) => t.taskId.equals(id))
            ..orderBy([(t) => OrderingTerm.asc(t.position)]))
          .get();

  Future<void> manifest(String id, List<OfflinePage> pages) =>
      transaction(() async {
        await batch((b) => b.insertAll(offlineCacheImageTable, pages));
        await (update(offlineCacheTable)..where((t) => t.id.equals(id))).write(
          OfflineCacheTableCompanion(total: Value(pages.length)),
        );
      });

  Future<void> save(OfflinePage page) => transaction(() async {
    await update(offlineCacheImageTable).replace(page);
    if (page.size case final size?) {
      final t = offlineCacheTable;
      await (update(t)..where((t) => t.id.equals(page.taskId))).write(
        OfflineCacheTableCompanion.custom(
          completed: t.completed + const Constant(1),
          bytes: t.bytes + Constant(size),
          cover: coalesce([t.cover, Constant(page.position)]),
        ),
      );
    }
  });

  Future<void> repairProgress(
    String id,
    List<OfflinePage> missing,
    List<OfflinePage> retained,
  ) => transaction(() async {
    await batch((b) => b.replaceAll(offlineCacheImageTable, missing));
    await (update(offlineCacheTable)..where((t) => t.id.equals(id))).write(
      OfflineCacheTableCompanion(
        completed: Value(retained.length),
        bytes: Value(retained.fold<int>(0, (sum, p) => sum + p.size!)),
        cover: Value(retained.firstOrNull?.position),
      ),
    );
  });

  Future<void> finish(String id) => transaction(() async {
    await (update(
      offlineCacheImageTable,
    )..where((t) => t.taskId.equals(id))).write(
      const OfflineCacheImageTableCompanion(
        descriptor: Value(null),
        target: Value(null),
      ),
    );
    await (update(offlineCacheTable)..where((t) => t.id.equals(id))).write(
      const OfflineCacheTableCompanion(
        source: Value(null),
        status: Value(OfflineStatus.complete),
        message: Value(null),
      ),
    );
  });

  Future<void> remove(String id) => transaction(() async {
    await (delete(
      offlineCacheImageTable,
    )..where((t) => t.taskId.equals(id))).go();
    await (delete(offlineCacheTable)..where((t) => t.id.equals(id))).go();
  });
}
