import 'dart:async';
import 'dart:convert';

import '../controller/settings.dart';
import '../database/database.dart';
import '../loading/cancellation.dart';
import '../loading/paged_loader.dart';
import '../models/ffi/result/base.dart';
import '../models/ffi/result/result.dart';
import '../models/gallery_models.dart';
import '../models/image_with_preview.dart';
import '../models/subpage_models.dart';
import '../reader/image_resolver.dart';
import '../reader/reader_quality_selector.dart';
import '../reader/reader_source.dart';
import '../site_runtime/runtime_contracts.dart';
import '../site_runtime/site_compiler.dart';
import '../site_runtime/site_definition.dart';
import '../site_runtime/site_executor.dart';
import '../site_runtime/site_page_source.dart';

extension OfflineQuality on ImageQuality {
  String get label => switch (this) {
    ImageQuality.defaultQ => '默认画质',
    ImageQuality.larger => '大图',
    ImageQuality.original => '原图',
  };
}

List<ImageQuality> cacheQualities(CompiledSite site, EndpointRule reader) {
  final String parserId;
  switch (reader.source) {
    case DirectImageEndpointSource():
      return [ImageQuality.defaultQ];
    case ScriptEndpointSource():
      return ImageQuality.values;
    case FetchEndpointSource source:
      parserId = source.parserId;
    case ParentEndpointSource source:
      parserId = source.parserId;
  }
  final config = site.parser(parserId).config;
  if (config.postProcessScript.trim().isNotEmpty) return ImageQuality.values;
  bool has(String key) => config.selectors[key]?.isEmpty == false;
  final options = [
    if (has(ParserSelectorKey.imageUrl)) ImageQuality.defaultQ,
    if (has(ParserSelectorKey.largerImageUrl)) ImageQuality.larger,
    if (has(ParserSelectorKey.rawImageUrl)) ImageQuality.original,
  ];
  return options.isEmpty ? ImageQuality.values : options;
}

Map<String, dynamic> _context(RequestContext ctx) => {
  'variables': ctx.variables,
  'parent': ctx.parentData?.toJson(),
  'environment': ctx.environment,
};
RequestContext _restore(Map<String, dynamic> data) => RequestContext(
  data['variables'],
  data['parent'] == null ? null : DocumentFragment.fromJson(data['parent']),
  data['environment'],
);

/// Only initial inputs are replayed. A forked UI window can begin mid-list.
final class OfflineSource {
  OfflineSource(this.endpoint, this.reader, this.context, this.inputs);
  static int? knownCount(PagedReaderSource source) {
    final state = source.loader.state;
    final parent = source.loader.source as MappedSitePageSource;
    return state.totalCount ??
        (parent.startsAtFirstPage && !state.hasNext
            ? state.visibleLength
            : null);
  }

  factory OfflineSource.capture(PagedReaderSource source) {
    final parent = source.loader.source as MappedSitePageSource;
    return OfflineSource(
      parent.endpointId,
      source.endpoint.id,
      parent.initialContext,
      parent.inputs,
    );
  }
  factory OfflineSource.decode(String value) {
    final data = jsonDecode(value);
    return OfflineSource(
      data['endpoint'],
      data['reader'],
      _restore(data['context']),
      data['inputs'],
    );
  }
  final String endpoint, reader;
  final RequestContext context;
  final Map<String, Object?> inputs;
  Map<String, dynamic> toJson() => {
    'endpoint': endpoint,
    'reader': reader,
    'context': _context(context),
    'inputs': inputs,
  };

  PagedReaderSource open(SiteExecutor executor) {
    MappedSitePageSource<P, ImageWithPreviewModel> mapped<P>(
      PageItemsDecoder<P, ImageWithPreviewModel> itemsOf,
    ) => MappedSitePageSource(
      executor: executor,
      endpointId: endpoint,
      context: context,
      inputs: inputs,
      itemsOf: itemsOf,
    );
    final source = executor.site.endpoint(endpoint).kind == EndpointKind.list
        ? mapped<ListParserResult>(
            (data, ctx) => [
              for (final item in data.items ?? const <ListParserResultItem>[])
                ListItemModel(item, ctx),
            ],
          )
        : mapped<DetailParserResult>(
            (data, ctx) => GalleryPageModel(data, ctx).items,
          );
    return PagedReaderSource(
      PagedLoader(source: source),
      executor.site.endpoint(reader),
      context,
    );
  }

  Future<List<OfflinePage>> scan(
    SiteExecutor executor,
    OfflineTask task,
    CancellationScope scope,
    Future<void> Function(int found, int? total, int? resolved) progress,
  ) async {
    final source = open(executor);
    final unlink = scope.onCancel((_) {
      unawaited(source.dispose());
    });
    try {
      do {
        scope.throwIfCancelled();
        await source.loadNext();
        scope.throwIfCancelled();
        final state = source.snapshot;
        if (state.failure != null) throw const SiteRuntimeException('分页加载失败');
        await progress(state.loadedCount, state.totalCount, null);
      } while (source.snapshot.hasNext);
      final count = source.snapshot.totalCount ?? source.snapshot.length;
      if (count == 0 || count != source.snapshot.loadedCount) {
        throw const SiteRuntimeException('图片数量不完整');
      }
      final pages = <OfflinePage>[];
      final timer = Stopwatch()..start();
      await progress(count, count, 0);
      for (int i = 0; i < count; i++) {
        scope.throwIfCancelled();
        final item = source.itemAt(i);
        if (item == null) throw const SiteRuntimeException('缺少图片条目');
        pages.add(
          await _resolvePage(
            executor,
            task,
            i,
            item.target,
            scope,
            itemId: source.loader.state.itemAt(i)?.idCode,
          ),
        );
        if (timer.elapsedMilliseconds >= 300) {
          await progress(count, count, pages.length);
          timer.reset();
        }
      }
      return pages;
    } finally {
      unlink();
      await source.dispose();
    }
  }

  Future<OfflinePage> refresh(
    SiteExecutor executor,
    OfflineTask task,
    OfflinePage page,
    CancellationScope scope,
  ) async {
    final endpoint = executor.site.endpoint(reader);
    final stored = jsonDecode(page.target!) as Map<String, dynamic>;
    // A parent fragment or direct URL is itself a snapshot, so resolving the
    // same target again would keep returning the expired URL.
    if (endpoint.source is ParentEndpointSource ||
        endpoint.source is DirectImageEndpointSource) {
      final source = open(executor);
      final unlink = scope.onCancel((_) {
        unawaited(source.dispose());
      });
      try {
        await source.loader.refresh();
        scope.throwIfCancelled();
        if (source.snapshot.failure != null) {
          throw const SiteRuntimeException('刷新分页失败');
        }
        await source.ensureIndex(page.position);
        scope.throwIfCancelled();
        final item = source.itemAt(page.position);
        final currentId = source.loader.state.itemAt(page.position)?.idCode;
        if (item == null || stored['id'] != currentId) {
          throw const SiteRuntimeException('原条目已变更');
        }
        return await _resolvePage(
          executor,
          task,
          page.position,
          item.target,
          scope,
          itemId: currentId,
          refresh: true,
        );
      } finally {
        unlink();
        await source.dispose();
      }
    }
    return _resolvePage(
      executor,
      task,
      page.position,
      EndpointTarget(endpoint, _restore(stored['context'])),
      scope,
      itemId: stored['id'],
      refresh: true,
    );
  }
}

String pagePath(String taskId, int index) =>
    '$taskId/${(index + 1).toString().padLeft(6, '0')}.img';

Future<OfflinePage> _resolvePage(
  SiteExecutor executor,
  OfflineTask task,
  int index,
  ReaderTarget target,
  CancellationScope scope, {
  required String? itemId,
  bool refresh = false,
}) async {
  final result = await ImageResolver(executor)
      .resolve(target, scope, refresh: refresh);
  final image = ReaderQualitySelector(
    result,
    ImageQuality.values.byName(task.quality),
  ).image;
  if (image.url?.trim().isNotEmpty != true) {
    throw SiteRuntimeException('第 ${index + 1} 张图片缺少地址');
  }
  final actual = identical(image, result.image)
      ? ImageQuality.defaultQ
      : identical(image, result.largerImage)
      ? ImageQuality.larger
      : ImageQuality.original;
  return OfflinePage(
    taskId: task.id,
    position: index,
    path: pagePath(task.id, index),
    quality: actual.name,
    descriptor: jsonEncode(image.toJson()),
    target: jsonEncode({
      'id': itemId,
      if (target is EndpointTarget &&
          target.endpoint.source is! ParentEndpointSource)
        'context': _context(target.context),
    }),
    geometry: jsonEncode(
      ImageResult(
        width: image.width,
        height: image.height,
        x: image.x,
        y: image.y,
      ).toJson(),
    ),
  );
}
