import 'package:catweb/data/reader/reader_source.dart';

Future<void> loadPreviewWindow(
  ReaderSource info,
  int start,
  int end,
  int current,
  bool Function() active,
) async {
  for (final index in _windowOrder(start, end, current)) {
    if (!active() || info.snapshot.failure != null) {
      return;
    }
    await info.ensureIndex(index);
  }
}

Iterable<int> _windowOrder(int start, int end, int current) sync* {
  if (current >= start && current < end) {
    for (var index = current; index < end; index++) {
      yield index;
    }
    for (var index = current - 1; index >= start; index--) {
      yield index;
    }
    return;
  }
  for (var index = start; index < end; index++) {
    yield index;
  }
}
