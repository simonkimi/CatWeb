import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

const double _kWideSheetBreakpoint = 800;
const double _kWideSheetMaxWidth = 700;
const double _kWideSheetMaxHeight = 1000;
const double _kWideSheetHeightFactor = 0.9;

/// Narrow screens use [GlassModalSheet]. Wider screens use a centered window.
Future<T?> showAdaptiveGlassSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  GlassSheetState initialState = GlassSheetState.full,
}) {
  final width = MediaQuery.sizeOf(context).width;
  if (width <= _kWideSheetBreakpoint) {
    return GlassModalSheet.show<T>(
      context: context,
      initialState: initialState,
      builder: builder,
    );
  }
  return Navigator.of(context)
      .push<T>(_WideGlassSheetRoute<T>(builder: builder));
}

class _WideGlassSheetRoute<T> extends PopupRoute<T> {
  _WideGlassSheetRoute({required this.builder});

  final WidgetBuilder builder;

  @override
  Color get barrierColor => const Color(0x66000000);

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => '关闭';

  @override
  Duration get transitionDuration => const Duration(milliseconds: 280);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return _WideGlassSheet(builder: builder);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

class _WideGlassSheet extends StatefulWidget {
  const _WideGlassSheet({required this.builder});

  final WidgetBuilder builder;

  @override
  State<_WideGlassSheet> createState() => _WideGlassSheetState();
}

class _WideGlassSheetState extends State<_WideGlassSheet> {
  double _drag = 0;

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() => _drag = math.max(0, _drag + details.delta.dy));
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dy;
    if (_drag > 140 || velocity > 900) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _drag = 0);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final cardWidth = math.min(size.width - 48, _kWideSheetMaxWidth);
    final cardHeight = math.min(
      size.height * _kWideSheetHeightFactor,
      _kWideSheetMaxHeight,
    );
    return Center(
      child: Transform.translate(
        offset: Offset(0, _drag),
        child: GlassContainer.card(
          width: cardWidth,
          height: cardHeight,
          padding: EdgeInsets.zero,
          useOwnLayer: true,
          clipBehavior: Clip.antiAlias,
          shape: const LiquidRoundedSuperellipse(borderRadius: 20),
          child: Column(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragUpdate: _onDragUpdate,
                onVerticalDragEnd: _onDragEnd,
                child: const SizedBox(
                  height: 28,
                  child: Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemGrey3,
                        borderRadius: BorderRadius.all(Radius.circular(2.5)),
                      ),
                      child: SizedBox(width: 36, height: 5),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: widget.builder(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
