import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../controller/image_read_notifier.dart';
import '../image_viewer.dart';

/// 保持图片布局宽度不变，只缩短逻辑视口并放大绘制结果。
class StripReader extends StatefulWidget {
  const StripReader({super.key, required this.reader, required this.onTapUp});

  final ReaderNotifier reader;
  final GestureTapUpCallback onTapUp;

  @override
  State<StripReader> createState() => _StripReaderState();
}

class _StripReaderState extends State<StripReader> {
  double _scale = 1;
  double _left = 0;
  double _startScale = 1;
  Offset _focus = Offset.zero;
  Offset _doubleTap = Offset.zero;
  ScrollPosition? _position;
  Drag? _drag;
  ScrollHoldController? _hold;

  void _start(ScaleStartDetails details) {
    widget.reader.scrollAnchor.releaseTarget();
    _startScale = _scale;
    _focus = details.localFocalPoint;
    if (details.pointerCount == 1) {
      _drag = _position?.drag(
        DragStartDetails(globalPosition: details.focalPoint),
        () => _drag = null,
      );
    }
  }

  void _transform(double next, Offset focus) {
    final width = context.size!.width;
    final left = (_left + _focus.dx) * next / _scale - focus.dx;
    final dy = _focus.dy / _scale - focus.dy / next;
    if (next != _scale) {
      widget.reader.scrollAnchor.zoomBy(dy, _focus.dy / context.size!.height);
    } else if (_drag == null && dy != 0) {
      _position?.pointerScroll(dy);
    }
    final x = left.clamp(0.0, width * (next - 1));
    if (x != _left || next != _scale) {
      setState(() {
        _scale = next;
        _left = x;
      });
    }
    _focus = focus;
  }

  void _update(ScaleUpdateDetails details) {
    if (details.pointerCount == 1) {
      final delta = (details.localFocalPoint.dy - _focus.dy) / _scale;
      _drag?.update(
        DragUpdateDetails(
          globalPosition: details.focalPoint,
          delta: Offset(0, delta),
          primaryDelta: delta,
        ),
      );
      _transform(_scale, details.localFocalPoint);
    } else {
      _transform(
        (_startScale * details.scale).clamp(1.0, 5.0),
        details.localFocalPoint,
      );
    }
  }

  void _end(ScaleEndDetails details) {
    final velocity = details.pointerCount == 0
        ? details.velocity.pixelsPerSecond.dy / _scale
        : 0.0;
    _drag?.end(
      DragEndDetails(
        primaryVelocity: velocity,
        velocity: Velocity(pixelsPerSecond: Offset(0, velocity)),
      ),
    );
    _drag = null;
  }

  void _zoom() {
    _focus = _doubleTap;
    _transform(
      _scale < 2
          ? 2
          : _scale < 3
          ? 3
          : 1,
      _focus,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reader = widget.reader;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final overflow = width * (_scale - 1);
        final x = overflow == 0
            ? -1.0
            : 2 * (_left / overflow).clamp(0.0, 1.0) - 1;
        return Listener(
          onPointerSignal: (_) => reader.scrollAnchor.releaseTarget(),
          onPointerDown: (_) {
            if (_drag == null && _hold == null) {
              _hold = _position?.hold(() => _hold = null);
            }
          },
          onPointerUp: (_) => _hold?.cancel(),
          onPointerCancel: (_) => _hold?.cancel(),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: widget.onTapUp,
            onDoubleTapDown: (details) => _doubleTap = details.localPosition,
            onDoubleTap: _zoom,
            onScaleStart: _start,
            onScaleUpdate: _update,
            onScaleEnd: _end,
            child: FittedBox(
              alignment: Alignment(x, -1),
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: width,
                height: constraints.maxHeight / _scale,
                // 一指和双指共用识别器。纵向拖动仍走列表的原生惯性和边界处理。
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(dragDevices: const {}, scrollbars: false),
                  child: ScrollablePositionedList.builder(
                    physics: reader.scrollAnchor.physics,
                    itemScrollController: reader.listController,
                    itemCount: reader.displayPageCount,
                    itemPositionsListener: reader.listPositionsListener,
                    initialScrollIndex: reader.currentPage,
                    itemBuilder: (_, index) => Builder(
                      builder: (context) {
                        _position = Scrollable.of(context).position;
                        return reader.scrollAnchor.track(
                          index,
                          ImageViewer(index: index, strip: true),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
