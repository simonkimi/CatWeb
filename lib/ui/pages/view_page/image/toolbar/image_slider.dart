import 'dart:math' as math;

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/ui/pages/view_page/image/controller/image_read_notifier.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:provider/provider.dart';

class CupertinoImageSlider extends HookWidget {
  const CupertinoImageSlider({super.key, required this.onScrub});
  final void Function(int? index, double fraction, String caption) onScrub;

  @override
  Widget build(BuildContext context) {
    final isChanging = useState(false);
    final changeValue = useState(0);
    final ReaderNotifier controller = context.watch();

    final reverse = controller.readerDirectory == ReaderDirection.rtl;
    final pageCount = controller.count;
    final snapshot = controller.snapshot;
    final total = snapshot.totalCount;
    final label = total == null
        ? '已加载 ${_grouped(pageCount)}'
        : _grouped(total);
    final currentDisplay = isChanging.value
        ? changeValue.value
        : controller.currentPage;
    final fraction = pageCount > 1
        ? currentDisplay.clamp(0, pageCount - 1) / (pageCount - 1)
        : 0.0;

    int indexFor(double next) {
      if (pageCount <= 1) return 0;
      return ((reverse ? 1 - next : next) * (pageCount - 1))
          .round()
          .clamp(0, pageCount - 1)
          .toInt();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(11, 2, 11, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (snapshot.failure != null)
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () async {
                final loader = controller.imageLoadNotifier;
                await loader.retryPage();
                if (context.mounted) controller.reloadVisible();
              },
              child: const Text('分页加载失败，点击重试'),
            ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${_grouped(currentDisplay + 1)} / $label',
              style: TextStyle(
                color: CupertinoColors.white.withValues(
                  alpha: isChanging.value ? 0.92 : 0.6,
                ),
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.1,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 2),
          _ReaderScrubber(
            fraction: reverse ? 1 - fraction : fraction,
            reverse: reverse,
            enabled: pageCount > 1,
            onPreview: (value) {
              changeValue.value = indexFor(value);
              isChanging.value = true;
              onScrub(
                changeValue.value,
                value,
                '${_grouped(changeValue.value + 1)} / $label',
              );
            },
            onCommit: (value) {
              final index = indexFor(value);
              changeValue.value = index;
              onScrub(null, 0, '');
              controller.jumpToPage(index);
              isChanging.value = false;
            },
            onCancel: () {
              isChanging.value = false;
              onScrub(null, 0, '');
            },
          ),
        ],
      ),
    );
  }
}

String _grouped(int value) {
  final digits = value.abs().toString();
  final groups = <String>[];
  for (var end = digits.length; end > 0; end -= 3) {
    groups.add(digits.substring(math.max(0, end - 3), end));
  }
  final text = groups.reversed.join(',');
  return value < 0 ? '-$text' : text;
}

class _ReaderScrubber extends StatefulWidget {
  const _ReaderScrubber({
    required this.fraction,
    required this.reverse,
    required this.enabled,
    required this.onPreview,
    required this.onCommit,
    required this.onCancel,
  });

  final double fraction;
  final bool reverse;
  final bool enabled;
  final ValueChanged<double> onPreview;
  final ValueChanged<double> onCommit;
  final VoidCallback onCancel;

  @override
  State<_ReaderScrubber> createState() => _ReaderScrubberState();
}

class _ReaderScrubberState extends State<_ReaderScrubber> {
  static const _slot = 20.0;
  static const _hit = 22.0;
  static const _trackCenter = 8.0;
  static const _maxTrack = 10.0;
  static const _motion = Duration(milliseconds: 180);

  var _pressed = false;
  // 已被识别的拖动收到 PointerCancel 时也可能回调 onHorizontalDragEnd。
  bool _cancelled = false;
  var _latest = 0.0;

  @override
  void initState() {
    super.initState();
    _latest = widget.fraction;
  }

  double _fractionAt(double dx, double width) {
    final travel = math.max(1.0, width - _slot);
    return ((dx - _slot / 2) / travel).clamp(0.0, 1.0);
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  void _preview(double value) {
    _latest = value;
    widget.onPreview(value);
  }

  @override
  Widget build(BuildContext context) {
    final thumb = _pressed ? 20.0 : 14.0;
    final track = _pressed ? 10.0 : 6.0;
    final fraction = widget.fraction.clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final left = math.max(0.0, width - _slot) * fraction;
        return Listener(
          onPointerDown: widget.enabled
              ? (_) {
                  _cancelled = false;
                  _setPressed(true);
                }
              : null,
          onPointerUp: widget.enabled ? (_) => _setPressed(false) : null,
          onPointerCancel: widget.enabled
              ? (_) {
                  _cancelled = true;
                  _setPressed(false);
                }
              : null,
          child: MouseRegion(
            cursor: !widget.enabled
                ? SystemMouseCursors.basic
                : _pressed
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: widget.enabled
                  ? (details) {
                      final value = _fractionAt(
                        details.localPosition.dx,
                        width,
                      );
                      widget.onCommit(value);
                    }
                  : null,
              onHorizontalDragStart: widget.enabled
                  ? (details) =>
                        _preview(_fractionAt(details.localPosition.dx, width))
                  : null,
              onHorizontalDragUpdate: widget.enabled
                  ? (details) =>
                        _preview(_fractionAt(details.localPosition.dx, width))
                  : null,
              onHorizontalDragEnd: widget.enabled
                  ? (_) {
                      if (_cancelled) {
                        widget.onCancel();
                      } else {
                        widget.onCommit(_latest);
                      }
                    }
                  : null,
              onHorizontalDragCancel: widget.enabled
                  ? () => widget.onCancel()
                  : null,
              child: SizedBox(
                height: _hit,
                width: width,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      top: _trackCenter - _maxTrack / 2,
                      height: _maxTrack,
                      child: Center(child: _bar(width, track, false)),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: _trackCenter - _maxTrack / 2,
                      height: _maxTrack,
                      child: Center(
                        child: Align(
                          alignment: widget.reverse
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: _bar(
                            (widget.reverse ? width - left - _slot : left) +
                                _slot / 2,
                            track,
                            true,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: left,
                      top: _trackCenter - _slot / 2,
                      width: _slot,
                      height: _slot,
                      child: Center(child: _knob(thumb)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _bar(double width, double height, bool active) {
    return SizedBox(
      width: math.max(0, width),
      child: AnimatedContainer(
        duration: _motion,
        curve: Curves.easeOutCubic,
        height: height,
        decoration: BoxDecoration(
          color: CupertinoColors.white.withValues(alpha: active ? 0.95 : 0.28),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }

  Widget _knob(double size) {
    return AnimatedContainer(
      duration: _motion,
      curve: Curves.easeOutCubic,
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: CupertinoColors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
    );
  }
}
