// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_cache_dao.dart';

// ignore_for_file: type=lint
mixin _$OfflineCacheDaoMixin on DatabaseAccessor<AppDataBase> {
  $OfflineCacheTableTable get offlineCacheTable =>
      attachedDatabase.offlineCacheTable;
  $OfflineCacheImageTableTable get offlineCacheImageTable =>
      attachedDatabase.offlineCacheImageTable;
  OfflineCacheDaoManager get managers => OfflineCacheDaoManager(this);
}

class OfflineCacheDaoManager {
  final _$OfflineCacheDaoMixin _db;
  OfflineCacheDaoManager(this._db);
  $$OfflineCacheTableTableTableManager get offlineCacheTable =>
      $$OfflineCacheTableTableTableManager(
        _db.attachedDatabase,
        _db.offlineCacheTable,
      );
  $$OfflineCacheImageTableTableTableManager get offlineCacheImageTable =>
      $$OfflineCacheImageTableTableTableManager(
        _db.attachedDatabase,
        _db.offlineCacheImageTable,
      );
}
