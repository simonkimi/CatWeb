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

void main() {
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
