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
  int get schemaVersion => 1;
}
