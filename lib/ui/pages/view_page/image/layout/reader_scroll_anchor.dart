import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

/// 在 viewport 布局时合并图片高度变化，避免 jumpTo 打断手势和惯性滚动。
class ReaderScrollAnchor {
  ReaderScrollAnchor(
    this.positions, {
    this.onResize,
    this.keepFraction = false,
  });
  final VoidCallback? onResize;
  bool _scheduled = false;
  bool _resized = false;
  bool _pinned = false;
  final ItemPositionsListener positions;
  final bool keepFraction;
  double _delta = 0;
  double? _focus;

  void zoomBy(double delta, double focus) {
    releaseTarget();
    _focus ??= focus;
    _delta += delta;
    _scheduleReset();
  }

  // positioned list 以跳转目标为坐标原点。末尾占位图不足一屏时先靠底，
  // 解码后如果有足够高度，仍能回到该图顶部。用户一旦移动就释放定位。
  void pinTarget() {
    _clearDelta();
    _pinned = true;
  }

  void releaseTarget() => _pinned = false;

  void _clearDelta() {
    _delta = 0;
    _focus = null;
  }

  void _scheduleReset() {
    if (!_scheduled) {
      _scheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scheduled = false;
        _clearDelta();
        if (_resized) onResize?.call();
        _resized = false;
      });
    }
  }

  void _resize(int index, double delta, GrowthDirection direction) {
    _resized = true;
    _scheduleReset();
    if (_pinned) return;
    final visible = positions.itemPositions.value;
    if (visible.isEmpty) return;
    final y = _focus ?? 0;
    final first = visible.firstWhere(
      (p) => p.itemLeadingEdge <= y && p.itemTrailingEdge > y,
      orElse: () => visible.reduce((a, b) => a.index < b.index ? a : b),
    );
    if (keepFraction && first.index == index) {
      final extent = first.itemTrailingEdge - first.itemLeadingEdge;
      if (extent > 0) {
        _delta +=
            delta * ((y - first.itemLeadingEdge) / extent).clamp(0.0, 1.0);
      }
    }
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
    if (anchor._pinned && !isScrolling) {
      return 0.0.clamp(
        newPosition.minScrollExtent,
        newPosition.maxScrollExtent,
      );
    }
    if (delta == 0 ||
        oldPosition.outOfRange ||
        (anchor._focus == null &&
            oldPosition.viewportDimension != newPosition.viewportDimension)) {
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
      // 上下两张图高度变化可能恰好抵消，仍需让视口在本次布局检查偏移。
      final viewport = RenderAbstractViewport.maybeOf(sliver);
      if (viewport is RenderViewportBase) viewport.offset.correctBy(0);
      widget.anchor._resize(
        widget.index,
        size.height - previous.height,
        sliver.constraints.growthDirection,
      );
    }
  }
}
