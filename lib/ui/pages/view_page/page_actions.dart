import 'package:bot_toast/bot_toast.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/models/site_render_model.dart';
import 'package:catweb/data/site_runtime/request_resolver.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:catweb/utils/icons.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import 'viewer_subpage_scaffold.dart';

/// Route-local overrides survive recycling a card, but do not retain unloaded pages.
class ActionMemory {
  final _targets = Expando<_TargetState>();
  _TargetState _state(Object target) => _targets[target] ??= _TargetState();
}

class _TargetState {
  RequestContext? context;
  final selected = <String, bool>{};
  final busy = <String>{};
}

/// Key by the parsed object, so refreshing or changing images cancels old work.
class PageActions extends StatefulWidget {
  PageActions({
    required this.target,
    required this.website,
    required this.endpoint,
    required this.trigger,
    required this.requestContext,
    required this.refresh,
    this.page,
    this.item,
    this.image,
    this.tag,
    this.index,
    this.child,
  }) : super(key: ObjectKey(target));

  final Object target;
  final SiteRenderConfigModel website;
  final EndpointRule endpoint;
  final ActionTrigger trigger;
  final RequestContext requestContext;
  final VoidCallback refresh;
  final JsonMap Function()? page;
  final JsonMap Function()? item;
  final JsonMap Function()? image;
  final JsonMap Function()? tag;
  final int? index;
  final Widget? child;

  @override
  State<PageActions> createState() => _PageActionsState();
}

class _PageActionsState extends State<PageActions> {
  final _scope = CancellationScope();
  Set<String> get _busy => _target.busy;
  late final _target = context.read<ActionMemory>()._state(widget.target);
  RequestContext get _input => _target.context ?? widget.requestContext;
  ActionRule _rule(ActionBinding b) =>
      widget.website.session.site.actions[b.actionId]!;

  bool _selected(ActionBinding binding) =>
      _target.selected[binding.actionId] ??
      actionSelected(binding, _input, widget.website.session.variables.current);

  String _title(ActionBinding b) {
    final rule = _rule(b);
    final title = _selected(b) && rule.selectedTitle.isNotEmpty
        ? rule.selectedTitle
        : rule.title;
    if (!title.contains(r'${')) return title;
    try {
      final resolved = const RequestResolver().resolveText(
        title,
        _input.variables,
        environment: {
          ...widget.website.session.variables.current,
          ..._input.environment,
        },
        parent: _input.parent,
      );
      return resolved.trim().isEmpty ? rule.title : resolved;
    } on SiteRuntimeException {
      return rule.title;
    }
  }

  Widget _icon(ActionBinding b) {
    if (_busy.contains(b.actionId)) return const CupertinoActivityIndicator();
    final rule = _rule(b);
    final name = _selected(b) && rule.selectedIcon.isNotEmpty
        ? rule.selectedIcon
        : rule.icon;
    return Icon(cupertinoIcons[name] ?? CupertinoIcons.bolt, size: 20);
  }

  Future<void> _run(ActionBinding binding) async {
    if (!mounted || !_busy.add(binding.actionId)) return;
    setState(() {});
    try {
      final executor = widget.website.session.actions;
      final request = ActionRequest(
        endpointId: widget.endpoint.id,
        binding: binding,
        context: _input,
        selected: _selected(binding),
        index: widget.index,
        page: widget.page?.call(),
        item: widget.item?.call(),
        tag: widget.tag?.call(),
        image: widget.image?.call(),
      );
      var result = await executor.runAction(request, _scope);
      if (!mounted) return;
      if (result.select case final selection?) {
        if (ModalRoute.of(context)?.isCurrent == false) return;
        final choice = await showCupertinoSelectDialog<ActionChoice>(
          context: context,
          title: selection.title,
          cancelText: '取消',
          items: [
            for (final item in selection.items)
              SelectTileItem(
                title: item.title,
                value: item,
                destructive: item.destructive,
              ),
          ],
        );
        if (!mounted ||
            choice == null ||
            ModalRoute.of(context)?.isCurrent == false) {
          return;
        }
        result = await executor.runAction(
          request.resume(choice, result.context),
          _scope,
        );
        if (!mounted) return;
      }
      _target.context = result.context;
      if (result.selected case final value?) {
        _target.selected[binding.actionId] = value;
      }
      if (ModalRoute.of(context)?.isCurrent == false) return;
      if (result.toast case final text?) BotToast.showText(text: text);
      if (result.refresh) widget.refresh();
      if (result.destination case final target?) {
        final website = widget.website;
        Navigator.of(context).push<void>(
          CupertinoPageRoute(
            builder: (_) => ViewerPage(
              endpoint: target.endpoint,
              website: website,
              requestContext: target.context,
              pushed: true,
            ),
          ),
        );
      }
    } on CancellationException {
      // Page closed, site switched, or a different image is now visible.
    } catch (error) {
      if (mounted && ModalRoute.of(context)?.isCurrent != false) {
        BotToast.showText(text: '动作执行失败：$error');
      }
    } finally {
      _busy.remove(binding.actionId);
      if (mounted) setState(() {});
    }
  }

  Future<void> _menu(Iterable<ActionBinding> items) async {
    final selected = await showCupertinoModalPopup<ActionBinding>(
      context: context,
      builder: (sheet) => CupertinoActionSheet(
        actions: [
          for (final b in items)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(sheet, b),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _icon(b),
                  const SizedBox(width: 8),
                  Flexible(child: Text(_title(b))),
                ],
              ),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(sheet),
          child: const Text('取消'),
        ),
      ),
    );
    if (mounted && selected != null) await _run(selected);
  }

  Widget _button(ActionBinding binding, {bool label = false}) {
    final title = _title(binding);
    return Semantics(
      selected: _selected(binding),
      label: label ? null : title,
      child: CupertinoButton(
        minimumSize: const Size(36, 36),
        padding: EdgeInsets.symmetric(horizontal: label ? 10 : 4),
        foregroundColor: widget.trigger == ActionTrigger.readerToolbar
            ? CupertinoColors.white
            : CupertinoTheme.of(context).primaryColor,
        color: label
            ? CupertinoColors.tertiarySystemFill.resolveFrom(context)
            : null,
        onPressed: _busy.contains(binding.actionId)
            ? null
            : () => _run(binding),
        child: label
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _icon(binding),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                ],
              )
            : _icon(binding),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bindings = widget.endpoint.actionBindings
        .where((b) => b.trigger == widget.trigger)
        .toList();
    if (bindings.isEmpty) return widget.child ?? const SizedBox.shrink();
    switch (widget.trigger) {
      case ActionTrigger.galleryButton:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [for (final b in bindings) _button(b, label: true)],
          ),
        );
      case ActionTrigger.userTap:
      case ActionTrigger.tagTap:
      case ActionTrigger.listItem:
        final direct = widget.trigger.single;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: direct ? () => _run(bindings.single) : null,
          onLongPress: direct ? null : () => _menu(bindings),
          onSecondaryTap: direct ? null : () => _menu(bindings),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(opacity: _busy.isEmpty ? 1 : 0.55, child: widget.child!),
              if (_busy.isNotEmpty)
                const Positioned(child: CupertinoActivityIndicator()),
            ],
          ),
        );
      case ActionTrigger.listToolbar:
      case ActionTrigger.readerToolbar:
        final width = MediaQuery.sizeOf(context).width;
        final capacity = width >= 700
            ? 3
            : width >= 480
            ? 2
            : 1;
        final visible = bindings.length > capacity
            ? capacity - 1
            : bindings.length;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final binding in bindings.take(visible)) _button(binding),
            if (visible < bindings.length)
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size(36, 36),
                onPressed: () => _menu(bindings.skip(visible)),
                child:
                    bindings
                        .skip(visible)
                        .any((b) => _busy.contains(b.actionId))
                    ? const CupertinoActivityIndicator()
                    : Icon(
                        CupertinoIcons.ellipsis_circle,
                        color: widget.trigger == ActionTrigger.readerToolbar
                            ? CupertinoColors.white
                            : null,
                        semanticLabel: '更多动作',
                      ),
              ),
          ],
        );
    }
  }

  @override
  void dispose() {
    _scope.cancel();
    super.dispose();
  }
}
