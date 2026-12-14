import 'package:catweb/data/loading/paged_loader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
