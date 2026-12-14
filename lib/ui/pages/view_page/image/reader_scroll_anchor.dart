import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

/// 在 viewport 布局时合并图片高度变化，避免 jumpTo 打断手势和惯性滚动。
class ReaderScrollAnchor {
  ReaderScrollAnchor(this.positions, {this.onResize});
  final VoidCallback? onResize;
  bool _scheduled = false;
  final ItemPositionsListener positions;
  double _delta = 0;

  void _resize(int index, double delta, GrowthDirection direction) {
    if (!_scheduled) {
      _scheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scheduled = false;
        _delta = 0;
        onResize?.call();
      });
    }
    final visible = positions.itemPositions.value;
    if (visible.isEmpty) return;
    final first = visible.reduce((a, b) => a.index < b.index ? a : b);
    // 跳页后，定位页之前的 sliver 从下往上排，改变高度会移动它自己的上边缘。
    if (direction == GrowthDirection.reverse) {
      if (index >= first.index) _delta -= delta;
    } else if (index < first.index) {
      _delta += delta;
    }
  }

  ScrollPhysics get physics => _AnchorPhysics(this);

  Widget track(int index, Widget child) =>
      _TrackedImage(index: index, anchor: this, child: child);
}

class _AnchorPhysics extends ScrollPhysics {
  const _AnchorPhysics(this.anchor, {super.parent});
  final ReaderScrollAnchor anchor;

  @override
  _AnchorPhysics applyTo(ScrollPhysics? ancestor) =>
      _AnchorPhysics(anchor, parent: buildParent(ancestor));

  @override
  double adjustPositionForNewDimensions({
    required ScrollMetrics oldPosition,
    required ScrollMetrics newPosition,
    required bool isScrolling,
    required double velocity,
  }) {
    final delta = anchor._delta;
    anchor._delta = 0;
    if (delta == 0 ||
        oldPosition.outOfRange ||
        oldPosition.viewportDimension != newPosition.viewportDimension) {
      return super.adjustPositionForNewDimensions(
        oldPosition: oldPosition,
        newPosition: newPosition,
        isScrolling: isScrolling,
        velocity: velocity,
      );
    }
    return (newPosition.pixels + delta)
        .clamp(newPosition.minScrollExtent, newPosition.maxScrollExtent)
        .toDouble();
  }
}

class _TrackedImage extends SingleChildRenderObjectWidget {
  const _TrackedImage({
    required this.index,
    required this.anchor,
    required super.child,
  });
  final int index;
  final ReaderScrollAnchor anchor;

  @override
  _ImageBox createRenderObject(BuildContext context) => _ImageBox(this);

  @override
  void updateRenderObject(BuildContext context, _ImageBox renderObject) {
    renderObject.widget = this;
  }
}

class _ImageBox extends RenderProxyBox {
  _ImageBox(this.widget);
  _TrackedImage widget;

  @override
  void performLayout() {
    final previous = hasSize ? size : null;
    super.performLayout();
    if (previous == null ||
        previous.width != size.width ||
        previous.height == size.height) {
      return;
    }
    RenderObject? sliver = parent;
    while (sliver != null && sliver is! RenderSliver) {
      sliver = sliver.parent;
    }
    if (sliver is RenderSliver) {
      widget.anchor._resize(
        widget.index,
        size.height - previous.height,
        sliver.constraints.growthDirection,
      );
    }
  }
}
