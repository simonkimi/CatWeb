import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/database/tables/web_table.dart';
import 'package:catweb/data/models/site_settings.dart';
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

  /// 从最新设置合并，避免预览或设置页的旧快照覆盖其他站点数据。
  Future<void> editSettings(
    WebTableData expected,
    SiteSettings Function(SiteSettings) edit,
  ) => transaction(() async {
    final row = await get(expected.id);
    if (row == null ||
        row.uuid != expected.uuid ||
        row.blueprint != expected.blueprint) {
      throw StateError('站点已删除或规则已变化');
    }
    final encoded = edit(SiteSettings.parse(row.settings)).encode();
    if (encoded == row.settings) return;
    await (update(webTable)..where((t) => t.id.equals(row.id))).write(
      WebTableCompanion(settings: Value(encoded)),
    );
  });

  Future<void> remove(WebTableData entity) => delete(webTable).delete(entity);
}
