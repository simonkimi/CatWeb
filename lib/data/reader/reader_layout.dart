import '../controller/settings.dart';

/// 图片使用绝对下标。横向分页控件使用展示页下标，纵向始终单列。
final class ReaderLayout {
  const ReaderLayout(this.direction, ReaderDisplayType type)
    : type =
          (direction == ReaderDirection.ttb ||
              direction == ReaderDirection.ttbPaged)
          ? ReaderDisplayType.single
          : type;
  final ReaderDirection direction;
  final ReaderDisplayType type;

  bool get continuous => direction == ReaderDirection.ttb;
  bool get vertical => continuous || direction == ReaderDirection.ttbPaged;

  int displayPageCount(int count) =>
      count == 0 ? 0 : displayIndexOf(count - 1) + 1;
  int displayIndexOf(int image) => switch (type) {
    ReaderDisplayType.single => image,
    ReaderDisplayType.double => image ~/ 2,
    ReaderDisplayType.doubleCover => (image + 1) ~/ 2,
  };

  List<int> imageIndicesOf(int page, int count) {
    if (page < 0 || page >= displayPageCount(count)) return const [];
    final first = switch (type) {
      ReaderDisplayType.single => page,
      ReaderDisplayType.double => page * 2,
      ReaderDisplayType.doubleCover => page == 0 ? 0 : page * 2 - 1,
    };
    return [
      first,
      if (first + 1 < count && displayIndexOf(first + 1) == page) first + 1,
    ];
  }
}
