import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/database/tables/web_table.dart';
import 'package:drift/drift.dart';

part 'web_dao.g.dart';

@DriftAccessor(tables: [WebTable])
class WebDao extends DatabaseAccessor<AppDataBase> with _$WebDaoMixin {
  WebDao(super.attachedDatabase);

  Stream<List<WebTableData>> getAllStream() => select(webTable).watch();

  Future<List<WebTableData>> getAll() => select(webTable).get();

  Future<WebTableData?> get(int id) =>
      (select(webTable)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();

  Stream<WebTableData?> watch(int id) =>
      (select(webTable)..where((tbl) => tbl.id.equals(id))).watchSingleOrNull();

  Future<void> insert(WebTableCompanion entity) =>
      into(webTable).insert(entity);

  Future<void> replace(WebTableData entity) => update(webTable).replace(entity);

  /// 只替换用户确认过的规则，保留预览期间其他字段的更新。
  Future<bool> updateBlueprint(WebTableData expected, String blueprint) async {
    final count =
        await (update(webTable)..where(
              (t) =>
                  t.id.equals(expected.id) &
                  t.uuid.equals(expected.uuid) &
                  t.blueprint.equals(expected.blueprint),
            ))
            .write(WebTableCompanion(blueprint: Value(blueprint)));
    return count == 1;
  }

  Future<void> remove(WebTableData entity) => delete(webTable).delete(entity);
}
