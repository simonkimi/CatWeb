part of 'site_executor.dart';

abstract interface class ActionExecutor {
  Future<ActionResult> runAction(
    ActionRequest request,
    CancellationScope cancellation,
  );
}

final class ActionRequest {
  const ActionRequest({
    required this.endpointId,
    required this.binding,
    required this.context,
    required this.selected,
    this.page,
    this.item,
    this.image,
    this.tag,
    this.index,
    this.choice,
  });

  final String endpointId;
  final ActionBinding binding;
  final RequestContext context;
  final bool selected;
  final JsonMap? page;
  final JsonMap? item;
  final JsonMap? image;
  final JsonMap? tag;
  final int? index;
  final ActionChoice? choice;

  ActionRequest resume(ActionChoice value, RequestContext updated) =>
      ActionRequest(
        endpointId: endpointId,
        binding: binding,
        context: updated,
        selected: selected,
        page: page,
        item: item,
        image: image,
        tag: tag,
        index: index,
        choice: value,
      );

  JsonMap toEvent() => {
    'endpointId': endpointId,
    'actionId': binding.actionId,
    'trigger': binding.trigger.name,
    'idCode': context.variables['idcode'],
    'selected': selected,
    'page': page,
    'item': item,
    'image': image,
    'tag': tag,
    'user': binding.trigger == ActionTrigger.userTap
        ? (page?['subtitle'])
        : null,
    'index': index,
    'choice': choice?.value,
    'choiceTitle': choice?.title,
  };
}

bool actionSelected(
  ActionBinding binding,
  RequestContext context,
  JsonMap shared,
) {
  if (binding.selectedVariable.isEmpty) return false;
  final value = readVariable(
    binding.selectedVariable,
    defaults: context.variables,
    environment: {...shared, ...context.environment},
    parent: context.parent,
  ).value;
  if (binding.selectedValue.isNotEmpty) {
    return value?.toString() == binding.selectedValue;
  }
  return value == true || value == 1 || value == '1' || value == 'true';
}

typedef ActionDestination = ({EndpointRule endpoint, RequestContext context});

typedef ActionChoice = ({String title, String value, bool destructive});
typedef ActionSelection = ({String title, List<ActionChoice> items});

ActionSelection _decodeSelection(Object? input) {
  const invalid = SiteRuntimeException('动作选项无效');
  if (input is! JsonMap ||
      input['title'] is! String ||
      input['items'] is! List) {
    throw invalid;
  }
  final items = <ActionChoice>[];
  final seen = <String>{};
  for (final item in input['items'] as List) {
    if (item is! JsonMap) throw invalid;
    final title = item['title'];
    final value = item['value'];
    if (title is! String ||
        title.trim().isEmpty ||
        value is! String ||
        !seen.add(value) ||
        item['destructive'] is! bool?) {
      throw invalid;
    }
    items.add((
      title: title,
      value: value,
      destructive: item['destructive'] == true,
    ));
  }
  if (items.isEmpty) throw invalid;
  return (title: input['title'] as String, items: List.unmodifiable(items));
}

final class ActionResult {
  const ActionResult({
    required this.context,
    this.toast,
    this.selected,
    this.refresh = false,
    this.destination,
    this.select,
  });

  final String? toast;
  final bool? selected;
  final bool refresh;
  final RequestContext context;
  final ActionDestination? destination;
  final ActionSelection? select;
}

typedef _ActionEffects = ({
  String? toast,
  bool? selected,
  bool refresh,
  ActionDestination? destination,
  ActionSelection? select,
});

_ActionEffects _decodeEffects(
  String source,
  CompiledSite site, {
  required bool resumed,
}) {
  final data = jsonDecode(source);
  if (data is! JsonMap) throw const SiteRuntimeException('动作必须返回对象');
  if (data.containsKey('error')) {
    final message = data['error'];
    throw SiteRuntimeException(
      message is String && message.trim().isNotEmpty ? message : '动作失败',
    );
  }
  if (data.containsKey('select')) {
    if (resumed || data.length != 1) {
      throw const SiteRuntimeException('动作只能单独请求一次选择');
    }
    return (
      select: _decodeSelection(data['select']),
      toast: null,
      selected: null,
      refresh: false,
      destination: null,
    );
  }
  const fields = {'toast', 'selected', 'refresh', 'search', 'open'};
  for (final key in data.keys) {
    if (!fields.contains(key)) throw SiteRuntimeException('未知动作返回字段 $key');
  }
  if (data['toast'] is! String? ||
      data['selected'] is! bool? ||
      data['refresh'] is! bool?) {
    throw const SiteRuntimeException('动作 toast 应为文本，selected 和 refresh 应为布尔值');
  }
  final search = data.containsKey('search');
  if (search && data.containsKey('open')) {
    throw const SiteRuntimeException('动作不能同时返回 search 和 open');
  }
  ActionDestination? destination;
  if (search || data.containsKey('open')) {
    final target = data[search ? 'search' : 'open'];
    if (target is! JsonMap || target['endpointId'] is! String) {
      throw const SiteRuntimeException('动作缺少目标页面 ID');
    }
    final endpoint = site.endpoints[target['endpointId']];
    if (endpoint == null ||
        (endpoint.kind != EndpointKind.list &&
            endpoint.kind != EndpointKind.gallery)) {
      throw const SiteRuntimeException('只能打开本站列表或详情页');
    }
    RequestContext context;
    if (search) {
      final query = target['query'];
      if (!RequestResolver.supportsSearch(endpoint) ||
          query is! String ||
          query.trim().isEmpty) {
        throw const SiteRuntimeException('目标列表未启用搜索或搜索词为空');
      }
      context = RequestContext({'search': query.trim()});
    } else {
      final variables = target['variables'] ?? const <String, Object?>{};
      final parent = target['parentData'];
      if (variables is! JsonMap || parent is! JsonMap?) {
        throw const SiteRuntimeException('动作跳转参数格式错误');
      }
      try {
        context = RequestContext(
          variables,
          parent == null ? null : DocumentFragment.fromJson(parent),
        );
        if (context.parentData?.format == DocumentFormat.json) {
          jsonDecode(context.parentData!.content);
        }
      } catch (_) {
        throw const SiteRuntimeException('跳转变量或父数据无效');
      }
    }
    if (endpoint.source is ParentEndpointSource && context.parentData == null) {
      throw const SiteRuntimeException('目标页面需要父数据');
    }
    destination = (endpoint: endpoint, context: context);
  }
  return (
    select: null,
    toast: data['toast'] as String?,
    selected: data['selected'] as bool?,
    refresh: data['refresh'] as bool? ?? false,
    destination: destination,
  );
}

Future<ActionResult> _executeAction(
  DefaultSiteExecutor executor,
  ActionRequest request,
  CancellationScope cancellation,
) async {
  cancellation.throwIfCancelled();
  final endpoint = executor.site.endpoint(request.endpointId);
  final binding = request.binding;
  if (!endpoint.actionBindings.contains(binding)) {
    throw const SiteRuntimeException('当前页面未绑定此动作');
  }
  final rule = executor.site.actions[binding.actionId]!;
  final snapshot = await executor._environmentSnapshot();
  cancellation.throwIfCancelled();
  final context = request.context;
  final processor = ProcessorRequestContext(
    runtime: ParserRuntimeContext(
      global: snapshot.global,
      scope: snapshot.scope,
      local: context.environment,
      overrides: {
        ...context.variables,
        '__catweb_event': jsonEncode(request.toEvent()),
      },
      parent: context.parent,
      dark: executor.isDark(),
    ),
    onCommit: (patch) => executor.variables.commit(patch, cancellation),
  );
  // Only the rule's source is executable. All site content travels as a scalar.
  const prefix =
      r"const $event = JSON.parse($var.get('__catweb_event', 'default'));";
  final payload = await executor._runScript<_ActionEffects>(
    endpoint,
    '$prefix\n${rule.script}',
    processor,
    cancellation,
    decode: (json) =>
        _decodeEffects(json, executor.site, resumed: request.choice != null),
  );
  cancellation.throwIfCancelled();
  await executor.variables.commit(payload.environment, cancellation);
  cancellation.throwIfCancelled();
  final updated = context
      .applyEnvironment(processor.committed)
      .applyEnvironment(payload.environment);
  final effects = payload.data;
  final target = effects.destination;
  return ActionResult(
    context: updated,
    select: effects.select,
    toast: effects.toast,
    selected: effects.selected,
    refresh: effects.refresh,
    destination: target == null
        ? null
        : (
            endpoint: target.endpoint,
            context: RequestContext(
              target.context.variables,
              target.context.parentData,
              updated.environment,
            ),
          ),
  );
}
