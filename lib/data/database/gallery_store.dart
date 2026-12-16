import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../models/ffi/result/base.dart';
import '../models/ffi/result/result.dart';
import '../site_runtime/runtime_contracts.dart';
import '../site_runtime/site_definition.dart';
import 'database.dart';

String galleryKey(String uuid, String endpoint, RequestContext ctx) {
  final id = ctx.variables['idcode']?.toString();
  return sha256
      .convert(
        utf8.encode(
          jsonEncode([
            uuid,
            endpoint,
            if (id != null && id.isNotEmpty)
              id
            else
              ctx.parentData?.toJson() ?? ctx.variables,
          ]),
        ),
      )
      .toString();
}

RequestContext restoreGallery(String raw) {
  final data = jsonDecode(raw) as Map<String, dynamic>;
  return RequestContext(
    data['variables'],
    data['parent'] == null ? null : DocumentFragment.fromJson(data['parent']),
    data['environment'],
  );
}

class GalleryStore {
  GalleryStore(this.db);
  final AppDataBase db;

  late final rows = db.localGalleries;
  late final tags = db.localGalleryTags;

  Future<void> visit(
    String uuid,
    String name,
    String endpoint,
    RequestContext ctx,
    ListParserResultItem? seed,
  ) async {
    final key = galleryKey(uuid, endpoint, ctx);
    final nav = jsonEncode({
      'variables': ctx.variables,
      'parent': ctx.parentData?.toJson(),
      'environment': ctx.environment,
    });
    final time = DateTime.now().microsecondsSinceEpoch;
    await db
        .into(rows)
        .insert(
          LocalGalleriesCompanion.insert(
            identity: key,
            siteUuid: uuid,
            siteName: name,
            endpoint: endpoint,
            navigation: nav,
            title: Value(seed?.title?.display()),
            subtitle: Value(seed?.subtitle?.display()),
            cover: Value(
              seed?.previewImage == null
                  ? null
                  : jsonEncode(seed?.previewImage),
            ),
            visited: Value(time),
          ),
          onConflict: DoUpdate(
            (_) => LocalGalleriesCompanion(
              visited: Value(time),
              navigation: Value(nav),
              siteName: Value(name),
            ),
          ),
        );
  }

  Stream<LocalGallery?> record(String key) => (db.select(
    rows,
  )..where((r) => r.identity.equals(key))).watchSingleOrNull();
  Future<void> progress(
    String key,
    int page,
    int? total,
    int? chapter,
    String? id,
    String? name,
  ) async {
    await (db.update(
      rows,
    )..where((r) => r.identity.equals(key) & r.visited.isNotNull())).write(
      LocalGalleriesCompanion(
        readPage: Value(page),
        readTotal: Value(total),
        chapterIndex: Value(chapter),
        chapterId: Value(id),
        chapterName: Value(name),
      ),
    );
  }

  Stream<bool> saved(String key) =>
      (db.select(rows)..where((r) => r.identity.equals(key)))
          .watchSingleOrNull()
          .map((r) => r?.saved != null)
          .distinct();

  Future<void> enrich(String key, DetailParserResult page) =>
      db.transaction(() async {
        final existing = await (db.select(
          rows,
        )..where((r) => r.identity.equals(key))).getSingleOrNull();
        if (existing == null) return;

        await (db.update(rows)..where((r) => r.identity.equals(key))).write(
          LocalGalleriesCompanion(
            title: Value(page.title?.display() ?? existing.title),
            subtitle: Value.absentIfNull(page.subtitle?.display()),
            cover: Value.absentIfNull(
              page.coverImage == null ? null : jsonEncode(page.coverImage),
            ),
          ),
        );

        await (db.delete(tags)..where((t) => t.gallery.equals(key))).go();
        final values = <LocalGalleryTag>{};
        for (final tag in <TagResult>[...?page.tags, ...?page.badges]) {
          final label = tag.text?.display().trim() ?? '';
          if (label.isNotEmpty) {
            values.add(
              LocalGalleryTag(
                gallery: key,
                category: tag.category?.display().trim() ?? '',
                label: label,
              ),
            );
          }
        }
        await db.batch((b) => b.insertAll(tags, values));
      });

  Future<void> favorite(String key, bool save) async {
    if (!save) return remove(key, true);
    await (db.update(rows)..where((r) => r.identity.equals(key))).write(
      LocalGalleriesCompanion(
        saved: Value(DateTime.now().microsecondsSinceEpoch),
      ),
    );
  }

  Future<void> remove(String? key, bool favorites) => db.transaction(() async {
    if (key == null && favorites) throw ArgumentError.notNull('key');
    final query = db.update(rows);
    if (key != null) query.where((r) => r.identity.equals(key));
    await query.write(
      favorites
          ? const LocalGalleriesCompanion(saved: Value(null))
          : const LocalGalleriesCompanion(
              visited: Value(null),
              readPage: Value(null),
              readTotal: Value(null),
              chapterId: Value(null),
              chapterIndex: Value(null),
              chapterName: Value(null),
            ),
    );
    final unused = db.selectOnly(rows)
      ..addColumns([rows.identity])
      ..where(rows.saved.isNull() & rows.visited.isNull());
    await (db.delete(tags)..where((t) => t.gallery.isInQuery(unused))).go();
    await (db.delete(
      rows,
    )..where((r) => r.saved.isNull() & r.visited.isNull())).go();
  });

  Stream<List<QueryRow>> facets(bool favorites) => db
      .customSelect(
        'SELECT DISTINCT site_uuid,site_name,category,label FROM local_galleries LEFT JOIN local_gallery_tags ON gallery=identity WHERE ${favorites ? "saved" : "visited"} IS NOT NULL ORDER BY site_name,category,label',
        readsFrom: {rows, tags},
      )
      .watch();

  Stream<List<LocalGallery>> watch(
    bool favorites,
    Set<String> sites,
    Set<String> categories,
    Set<String> labels,
    int limit,
  ) {
    final time = favorites ? rows.saved : rows.visited;
    final q = db.select(rows)..where((r) => time.isNotNull());
    if (sites.isNotEmpty) q.where((r) => r.siteUuid.isIn(sites));
    if (categories.isNotEmpty || labels.isNotEmpty) {
      final sub = db.selectOnly(tags)..addColumns([tags.gallery]);
      if (categories.isNotEmpty) sub.where(tags.category.isIn(categories));
      if (labels.isNotEmpty) sub.where(tags.label.isIn(labels));
      q.where((r) => r.identity.isInQuery(sub));
    }
    return (q
          ..orderBy([
            (r) => OrderingTerm.desc(time),
            (r) => OrderingTerm.asc(r.identity),
          ])
          ..limit(limit))
        .watch();
  }

  Stream<List<String>> labels(String key) =>
      (db.select(tags)..where((t) => t.gallery.equals(key))).watch().map(
        (list) => list.map((e) => e.label).toList(),
      );
}

extension ProgressLabel on LocalGallery {
  String get progressLabel => [
    if (chapterIndex != null) chapterName ?? '第${chapterIndex! + 1}章',
    if (readPage != null)
      '第 ${readPage! + 1}${readTotal == null ? '' : ' / $readTotal'} 页',
  ].join(' · ');
}
