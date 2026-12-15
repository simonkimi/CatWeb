import 'dart:ui';

import 'package:catweb/data/constant.dart';
import 'package:catweb/ui/theme/colors.dart';
import 'package:catweb/utils/context_helper.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/scheduler.dart';

class CupertinoBackLeading extends StatelessWidget {
  const CupertinoBackLeading({
    super.key,
    this.title,
    this.onPressed,
    this.color,
  });

  final String? title;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed ?? () => Navigator.of(context).pop(),
      minimumSize: Size(0, 0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Matches CupertinoNavigationBar's back chevron, which is 30pt.
          Icon(CupertinoIcons.back, size: 30, color: color),
          if (title != null) Text(title!),
        ],
      ),
    );
  }
}

class CupertinoAppBar extends StatefulWidget {
  const CupertinoAppBar({
    super.key,
    this.title,
    required this.child,
    this.leading,
    this.actions,
    this.backgroundColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 10),
    this.automaticallyImplyLeading = true,
    this.titleWidget,
    this.titleLeading,
    this.tabBar,
    this.tabBarHeight,
    this.canHide = true,
  });

  final String? title;
  final Widget? titleWidget;
  final Widget? titleLeading;
  final Widget? leading;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final Widget child;
  final EdgeInsets padding;
  final bool automaticallyImplyLeading;
  final Widget? tabBar;
  final double? tabBarHeight;
  final bool canHide;

  @override
  State<CupertinoAppBar> createState() => _CupertinoAppBarState();
}

class _CupertinoAppBarState extends State<CupertinoAppBar>
    with TickerProviderStateMixin {
  late final _translateController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  late final _translateAnimation = CurvedAnimation(
    parent: _translateController,
    curve: Curves.linear,
  );

  double _lastPixel = 0.0;
  bool _scrollApplyScheduled = false;
  AppBarScrollNotification? _pendingAppBarScroll;

  bool get _frameLocked =>
      SchedulerBinding.instance.schedulerPhase ==
      SchedulerPhase.persistentCallbacks;

  void _setTranslateCurve(Curve curve) {
    _translateAnimation.curve = curve;
  }

  void _fastReverse() {
    _setTranslateCurve(Curves.easeInOutCubic);
    _translateController.duration = const Duration(milliseconds: 200);
    _translateController.reverse();
    _translateController.duration = const Duration(seconds: 1);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [_buildChild(context), _buildAppBar(context)]);
  }

  SlideTransition _buildAppBar(BuildContext context) {
    return SlideTransition(
      position: Tween(
        begin: Offset.zero,
        end: const Offset(0.0, -1.0),
      ).animate(_translateAnimation),
      child: _buildBarGroup(context),
    );
  }

  void _handleAppBarScroll(AppBarScrollNotification notification) {
    final pixel = notification.metrics.pixels;
    final didReleasePointer = pixel == _lastPixel;
    final hide = pixel > 0.0 && _translateController.value > 0.5;

    if (!widget.canHide) {
      if (hide) _fastReverse();
      return;
    }

    if (didReleasePointer) {
      _setTranslateCurve(Curves.easeInOutCubic);
      hide ? _translateController.forward() : _translateController.reverse();
    } else {
      _setTranslateCurve(Curves.linear);
      final delta = pixel - _lastPixel;
      _translateController.value +=
          delta /
          (kCupertinoNavigatorBar +
              (widget.tabBar != null
                  ? widget.tabBarHeight ?? kCupertinoTabBarHeight
                  : 0.0) +
              MediaQuery.paddingOf(context).top);
      _lastPixel = pixel;
    }

    _lastPixel = pixel;
  }

  void _deferAppBarScroll(AppBarScrollNotification notification) {
    _pendingAppBarScroll = notification;
    if (_scrollApplyScheduled) return;
    _scrollApplyScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollApplyScheduled = false;
      final pending = _pendingAppBarScroll;
      _pendingAppBarScroll = null;
      if (!mounted || pending == null) return;
      _handleAppBarScroll(pending);
    });
  }

  Widget _buildChild(BuildContext context) {
    return NotificationListener<AppBarScrollNotification>(
      onNotification: (notification) {
        if (_frameLocked) {
          _deferAppBarScroll(notification);
        } else {
          _handleAppBarScroll(notification);
        }
        return false;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is AppBarScrollNotification) return false;
          if (_frameLocked) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _fastReverse();
            });
            return false;
          }
          _fastReverse();
          return false;
        },
        child: widget.child,
      ),
    );
  }

  Widget _buildBarGroup(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: context.isDarkMode
                    ? const Color(0xff2b2b2b)
                    : const Color(0x4d000000),
                width: 0.3,
              ),
            ),
            color:
                widget.backgroundColor ??
                CupertinoTheme.of(context).barBackgroundColor,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: MediaQuery.of(context).padding.top),
              _buildNavigatorBar(context),
              if (widget.tabBar != null) widget.tabBar!,
            ],
          ),
        ),
      ),
    );
  }

  SizedBox _buildNavigatorBar(BuildContext context) {
    var leading = widget.leading;
    if (widget.automaticallyImplyLeading) {
      leading ??= const CupertinoNavigationBarBackButton();
    }

    Widget? title = widget.titleWidget;
    if (title == null && widget.title != null) {
      title = Text(
        widget.title!,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: FixColor.title.resolveFrom(context),
        ),
      );
    }
    if (title != null && widget.titleLeading != null) {
      title = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          widget.titleLeading!,
          const SizedBox(width: 8),
          Flexible(child: title),
        ],
      );
    }

    return SizedBox(
      height: kCupertinoNavigatorBar,
      child: Padding(
        padding: widget.padding,
        child: Stack(
          children: [
            if (leading != null)
              Align(alignment: Alignment.centerLeft, child: leading),
            if (title != null) Align(alignment: Alignment.center, child: title),
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: widget.actions ?? <Widget>[],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppBarScrollNotifier extends StatelessWidget {
  const AppBarScrollNotifier({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      child: child,
      onNotification: (notification) {
        var metrics = notification.metrics;
        assert(metrics.axis == Axis.vertical);
        if (metrics.pixels < 0 || metrics.pixels > metrics.maxScrollExtent) {
          metrics = FixedScrollMetrics(
            pixels: metrics.pixels < 0 ? 0 : metrics.maxScrollExtent,
            axisDirection: metrics.axisDirection,
            maxScrollExtent: metrics.maxScrollExtent,
            minScrollExtent: metrics.minScrollExtent,
            viewportDimension: metrics.viewportDimension,
            devicePixelRatio: 1,
          );
        }
        AppBarScrollNotification(
          metrics: metrics,
          context: context,
        ).dispatch(context);
        return true;
      },
    );
  }
}

class AppBarScrollNotification extends ScrollNotification {
  AppBarScrollNotification({super.context, required super.metrics});
}

class OffsetCupertinoAppBar extends StatelessWidget
    implements ObstructingPreferredSizeWidget {
  const OffsetCupertinoAppBar({
    super.key,
    required this.child,
    required this.offset,
  });

  final ObstructingPreferredSizeWidget child;
  final Animation<Offset> offset;

  @override
  Widget build(BuildContext context) {
    return SlideTransition(position: offset, child: child);
  }

  @override
  Size get preferredSize => child.preferredSize;

  @override
  bool shouldFullyObstruct(BuildContext context) =>
      child.shouldFullyObstruct(context);
}
