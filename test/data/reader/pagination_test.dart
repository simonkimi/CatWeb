import 'dart:typed_data';

import 'package:catweb/data/demo_sites/safebooru_definition.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/paged_loader.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/models/subpage_models.dart';
import 'package:catweb/data/reader/reader_source.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/data/site_runtime/site_page_source.dart';
import 'package:flutter_test/flutter_test.dart';

import 'static_source.dart';

class _Sequential extends StaticSource<ListItemModel> {
  _Sequential() : super([]);
  @override
  Future<PageChunk<ListItemModel>> load(
    PageRequest request,
    CancellationScope cancellation,
  ) async {
    final first = request is InitialPageRequest;
    return PageChunk(
      startIndex: first ? 0 : 1,
      items: [ListItemModel(ListParserResultItem(idCode: first ? 'a' : 'b'))],
      isLast: !first,
      nextCursor: first ? const PageCursor.token('next') : null,
    );
  }
}

void main() {
  test('顺序来源仅允许定位已加载条目，在最后一页确认总数', () async {
    final pages = PagedLoader(source: _Sequential());
    await pages.loadInitial();
    final reader = PagedReaderSource(
      pages,
      _Executor().site.endpoint('safebooru-reader'),
      RequestContext(),
    );
    addTearDown(reader.dispose);
    expect(reader.snapshot.length, 1);
    expect(reader.snapshot.totalCount, isNull);
    expect(reader.snapshot.indexed, isFalse);
    await reader.ensureIndex(1);
    expect(reader.snapshot.totalCount, 2);
    expect(reader.snapshot.length, 2);
    expect(reader.snapshot.hasNext, isFalse);
  });

  test('阅读副本复用条目、搜索输入和分页上下文，远页不回写列表', () async {
    final executor = _Executor();
    var notifications = 0;
    final source = MappedSitePageSource<ListParserResult, ListItemModel>(
      executor: executor,
      endpointId: 'safebooru-posts',
      inputs: {'search': 'cat'},
      onPayload: (_) => notifications++,
      itemsOf: (page, context) => [
        for (final item in page.items!) ListItemModel(item, context),
      ],
    );
    final parent = PagedLoader(source: source);
    await parent.loadInitial();
    final reader = PagedReaderSource(
      parent.fork(),
      executor.site.endpoint('safebooru-reader'),
      RequestContext(),
    );
    expect(
      identical(reader.loader.state.itemAt(0), parent.state.itemAt(0)),
      isTrue,
    );
    source.updateInputs({'search': 'dog'});
    await reader.ensureIndex(5000);
    expect(executor.requests, hasLength(2));
    expect(executor.requests.last.pageRequest, PageRequest.index(100));
    expect(executor.requests.last.inputs['search'], 'cat');
    expect(parent.state.itemAt(5000), isNull);
    expect(reader.snapshot.length, 1000000);
    expect(
      (reader.itemAt(5000)!.target as EndpointTarget)
          .context
          .variables['idcode'],
      '5000',
    );
    await reader.loadNext();
    expect(executor.requests.last.context.variables['page'], '0');
    expect(notifications, 1);
    await reader.dispose();
    await parent.loadNext();
    expect(executor.requests.last.inputs['search'], 'dog');
    expect(parent.state.itemAt(50)?.idCode, '50');
    await parent.dispose();
  });

  test('随机页失败后仍可访问另一页，重试只加载失败页', () async {
    final executor = _Executor();
    final loader = PagedLoader(
      source: MappedSitePageSource<ListParserResult, ListItemModel>(
        executor: executor,
        endpointId: 'safebooru-posts',
        itemsOf: (page, ctx) => [
          for (final item in page.items!) ListItemModel(item, ctx),
        ],
      ),
    );
    addTearDown(loader.dispose);
    await loader.loadInitial();
    executor.failingPage = 100;
    await loader.ensureIndex(5000);
    expect(loader.state.failure, isNotNull);
    await loader.ensureIndex(5001);
    expect(executor.requests, hasLength(2));
    await loader.ensureIndex(7000);
    expect(loader.state.itemAt(7000)?.idCode, '7000');
    await loader.ensureIndex(5000);
    executor.failingPage = null;
    await loader.retry();
    expect(loader.state.itemAt(5000)?.idCode, '5000');
    expect(executor.requests.last.pageRequest, PageRequest.index(100));
  });

  test('第 1 和 101 页按展示位置取回的仍是绝对下标', () {
    final snapshot = PagedSnapshot(
      items: {
        for (final start in [5000, 0])
          for (var i = start; i < start + 50; i++) i: 'post$i',
      },
      activity: PagedActivity.idle,
      hasNext: true,
      totalCount: 1000000,
    );
    expect(snapshot.orderedEntries, hasLength(100));
    expect(snapshot.orderedEntries[50].key, 5000);
    for (final entry in snapshot.orderedEntries) {
      expect(snapshot.itemAt(entry.key), entry.value);
    }
  });
}

class _Executor implements SiteExecutor {
  @override
  final site = const SiteCompiler().compile(buildSafebooruDefinition('test'));
  final requests = <SiteOperation>[];
  int? failingPage;
  @override
  Future<ExecutionResult<T>> execute<T>(
    SiteOperation<T> operation,
    CancellationScope cancellation,
  ) async {
    requests.add(operation);
    final page = switch (operation.pageRequest) {
      IndexedPageRequest(:final pageIndex) => pageIndex,
      NextPageRequest(cursor: NumberPageCursor(:final value)) => value,
      _ => 0,
    };
    if (page == failingPage) throw const SiteRuntimeException('offline');
    return ExecutionResult(
      data: ListParserResult(
        items: [
          for (var i = 0; i < 50; i++)
            ListParserResultItem(idCode: '${page * 50 + i}'),
        ],
        envs: [],
        errors: [],
      ) as T,
      context: RequestContext({'page': '$page'}),
      response: RawResponse(statusCode: 200, body: Uint8List(0)),
      isLast: false,
      totalCount: 1000000,
      countPerPage: 50,
      pageCount: 20000,
      nextCursor: PageCursor.number(page + 1),
    );
  }
}
