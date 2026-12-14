import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/paged_loader.dart';

class StaticSource<T> implements PageSource<T> {
  StaticSource(this.items);
  final List<T> items;
  @override
  PaginationCapabilities get capabilities =>
      const PaginationCapabilities.sequential();
  @override
  int? pageForItem(int itemIndex) => null;
  @override
  bool get canResetToPage => false;
  @override
  void preparePageReset() => throw UnsupportedError('static');
  @override
  Future<PageChunk<T>> load(
    PageRequest request,
    CancellationScope cancellation,
  ) async => PageChunk(startIndex: 0, items: items, isLast: true);
}
