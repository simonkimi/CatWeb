import 'gallery_store.dart' show galleryKey, restoreGallery;

import 'dart:ffi';
import 'dart:io';

import 'package:catweb/data/database/daos/reader_history_dao.dart';
import 'package:catweb/data/database/tables/cookie_jar_table.dart';
import 'package:catweb/data/database/tables/reader_history_table.dart';
import 'package:catweb/data/database/tables/web_table.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'daos/cookie_jar_dao.dart';
import 'daos/offline_cache_dao.dart';
import 'daos/web_dao.dart';
import 'tables/offline_cache.dart';

part 'database.g.dart';

DynamicLibrary openOnWindows() {
  final exeDir = File(Platform.resolvedExecutable).parent;
  final libraryNextToExe = File(p.join(exeDir.path, 'libs', 'sqlite3.dll'));
  if (libraryNextToExe.existsSync()) {
    return DynamicLibrary.open(libraryNextToExe.path);
  }
  final scriptDir = File(Platform.script.toFilePath()).parent;
  final libraryNextToScript = File(p.join(scriptDir.path, 'sqlite3.dll'));
  return DynamicLibrary.open(libraryNextToScript.path);
}

/// 开发期换库用。改这个数字会打开一个新的 sqlite 文件。
const databaseFileVersion = 7;

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final file = File(
      p.join(
        (await getApplicationDocumentsDirectory()).path,
        'catweb.v$databaseFileVersion.sqlite',
      ),
    );
    return NativeDatabase(file);
  });
}

@DriftDatabase(
  tables: [
    LocalGalleries,
    LocalGalleryTags,
    WebTable,
    ReaderHistoryTable,
    CookieJarTable,
    OfflineCacheTable,
    OfflineCacheImageTable,
  ],
  daos: [WebDao, ReaderHistoryDao, CookieJarDao, OfflineCacheDao],
)
class AppDataBase extends _$AppDataBase {
  AppDataBase() : super(_openConnection());

  AppDataBase.forTesting(super.e);

  @override
  int get schemaVersion => 3;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(localGalleries);
        await m.createTable(localGalleryTags);
      } else if (from == 2) {
        await m.addColumn(localGalleries, localGalleries.readPage);
        await m.addColumn(localGalleries, localGalleries.readTotal);
        await m.addColumn(localGalleries, localGalleries.chapterIndex);
        await m.addColumn(localGalleries, localGalleries.chapterId);
        await m.addColumn(localGalleries, localGalleries.chapterName);
        final records = await select(localGalleries).get();
        for (final row in records) {
          final key = galleryKey(
            row.siteUuid,
            row.endpoint,
            restoreGallery(row.navigation),
          );
          if (key == row.identity) continue;
          await into(localGalleries).insert(
            row.copyWith(identity: key),
            mode: InsertMode.insertOrIgnore,
          );
          await customStatement(
            'UPDATE local_galleries SET saved=max(coalesce(saved,0),?), visited=max(coalesce(visited,0),?) WHERE identity=? AND saved IS NOT NULL AND visited IS NOT NULL',
            [row.saved ?? 0, row.visited ?? 0, key],
          );
          await customStatement(
            'UPDATE local_galleries SET saved=coalesce(saved,?),visited=coalesce(visited,?) WHERE identity=?',
            [row.saved, row.visited, key],
          );
          await customStatement(
            'UPDATE OR IGNORE local_gallery_tags SET gallery=? WHERE gallery=?',
            [key, row.identity],
          );
          await (delete(
            localGalleryTags,
          )..where((t) => t.gallery.equals(row.identity))).go();
          await (delete(
            localGalleries,
          )..where((t) => t.identity.equals(row.identity))).go();
        }
      }
    },
  );
}

@DataClassName('LocalGallery')
class LocalGalleries extends Table {
  TextColumn get identity => text()();
  TextColumn get siteUuid => text()();
  TextColumn get siteName => text()();
  TextColumn get endpoint => text()();
  TextColumn get navigation => text()();
  TextColumn get title => text().nullable()();
  TextColumn get subtitle => text().nullable()();
  TextColumn get cover => text().nullable()();
  IntColumn get readPage => integer().nullable()();
  IntColumn get readTotal => integer().nullable()();
  IntColumn get chapterIndex => integer().nullable()();
  TextColumn get chapterId => text().nullable()();
  TextColumn get chapterName => text().nullable()();
  IntColumn get visited => integer().nullable()();
  IntColumn get saved => integer().nullable()();
  @override
  Set<Column> get primaryKey => {identity};
}

class LocalGalleryTags extends Table {
  TextColumn get gallery => text()();
  TextColumn get category => text()();
  TextColumn get label => text()();
  @override
  Set<Column> get primaryKey => {gallery, category, label};
}
