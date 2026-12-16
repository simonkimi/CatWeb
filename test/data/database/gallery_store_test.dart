import 'dart:io';

import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/database/gallery_store.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/models/ffi/result/base.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

void main() {
  test('版本 2 的旧收藏可续读', () async {
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/gallery.sqlite');
    final old = AppDataBase.forTesting(NativeDatabase(file));
    final ctx = RequestContext({'idCode': 'book'});
    await GalleryStore(old).visit('a', 'test', 'g', ctx, null);
    await old.customStatement(
      "UPDATE local_galleries SET identity='old', saved=123",
    );
    for (final field in [
      'read_page',
      'read_total',
      'chapter_index',
      'chapter_id',
      'chapter_name',
    ]) {
      await old.customStatement(
        'ALTER TABLE local_galleries DROP COLUMN $field',
      );
    }
    await old.customStatement('PRAGMA user_version=2');
    await old.close();
    final db = AppDataBase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    final store = GalleryStore(db);
    final key = galleryKey('a', 'g', ctx);
    expect(await store.saved(key).first, isTrue);
    await store.progress(key, 34, 120, null, null, null);
    expect((await store.record(key).first)!.progressLabel, '第 35 / 120 页');
  });

  test('升级保留旧阅读进度，重启后收藏仍可用', () async {
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/data.sqlite');
    AppDataBase create() => AppDataBase.forTesting(NativeDatabase(file));
    final old = create();
    await old.readerHistoryDao.add(uuid: 'site', idCode: '1');
    await old.customStatement('DROP TABLE local_gallery_tags');
    await old.customStatement('DROP TABLE local_galleries');
    await old.customStatement('PRAGMA user_version=1');
    await old.close();
    final upgraded = create();
    expect(
      await upgraded.readerHistoryDao.get(uuid: 'site', idCode: '1'),
      isNotNull,
    );
    final store = GalleryStore(upgraded);
    final ctx = RequestContext({'idCode': '1'});
    final key = galleryKey('site', 'gallery', ctx);
    await store.visit('site', 'test', 'gallery', ctx, null);
    await store.favorite(key, true);
    await store.progress(key, 11, 42, 2, 'chapter', '第三话');
    await upgraded.close();
    final reopened = create();
    addTearDown(reopened.close);
    final library = GalleryStore(reopened);
    expect(await library.saved(key).first, isTrue);
    await library.visit('site', 'test', 'gallery', ctx, null);
    expect(
      (await library.record(key).first)!.progressLabel,
      '第三话 · 第 12 / 42 页',
    );
    await library.remove(null, false);
    expect((await library.record(key).first)!.readPage, isNull);
  });

  test('跨站去重、组合筛选、清空历史保留收藏', () async {
    final db = AppDataBase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final store = GalleryStore(db);
    final ctx = RequestContext({'idCode': '123'});
    for (final id in ['a', 'b', 'a']) {
      await store.visit(id, id, 'gallery', ctx, null);
    }
    final key = galleryKey('a', 'gallery', ctx);
    const tag = TagResult(
      text: StringResult(rawValue: '山'),
      category: StringResult(rawValue: '风景'),
    );
    await store.enrich(
      key,
      const DetailParserResult(tags: [tag, tag], envs: [], errors: []),
    );
    await store.favorite(key, true);
    final all = await store.watch(false, {}, {}, {}, 40).first;
    expect(all.length, 2);
    expect(all.first.identity, key);
    expect(restoreGallery(all.first.navigation).variables, ctx.variables);
    expect(await store.facets(false).first, hasLength(2));
    expect(
      await store.watch(false, {'a'}, {'风景'}, {'山'}, 40).first,
      hasLength(1),
    );
    expect(await store.watch(false, {'b'}, {'风景'}, {'山'}, 40).first, isEmpty);
    await store.remove(null, false);
    expect(await store.watch(false, {}, {}, {}, 40).first, isEmpty);
    expect(await store.watch(true, {}, {}, {}, 40).first, hasLength(1));
    await store.favorite(key, false);
    expect(await store.labels(key).first, isEmpty);
  });
}
