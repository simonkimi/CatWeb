import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/database/tables/cookie_jar_table.dart';
import 'package:drift/drift.dart';

part 'cookie_jar_dao.g.dart';

@DriftAccessor(tables: [CookieJarTable])
class CookieJarDao extends DatabaseAccessor<AppDataBase>
    with _$CookieJarDaoMixin {
  CookieJarDao(super.attachedDatabase);

  Future<void> write(String uuid, String key, String value) =>
      into(cookieJarTable).insertOnConflictUpdate(
        CookieJarTableCompanion.insert(webUuid: uuid, key: key, value: value),
      );

  Stream<List<CookieJarTableData>> watchForSite(String uuid) => (select(
    cookieJarTable,
  )..where((tbl) => tbl.webUuid.equals(uuid))).watch();

  Future<List<CookieJarTableData>> listForSite(String uuid) =>
      (select(cookieJarTable)..where((tbl) => tbl.webUuid.equals(uuid))).get();

  Future<CookieJarTableData?> read(String uuid, String key) =>
      (select(cookieJarTable)
            ..where((tbl) => tbl.webUuid.equals(uuid) & tbl.key.equals(key)))
          .getSingleOrNull();

  Future<void> deleteAll(String uuid) =>
      (delete(cookieJarTable)..where((tbl) => tbl.webUuid.equals(uuid))).go();

  Future<void> remove(String uuid, String key) => (delete(
    cookieJarTable,
  )..where((tbl) => tbl.webUuid.equals(uuid) & tbl.key.equals(key))).go();
}
