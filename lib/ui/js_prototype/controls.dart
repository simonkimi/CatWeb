part of 'app.dart';

String displayText(dynamic value) => value is Map
    ? (value['display'] ?? value['raw'] ?? value['text'] ?? '').toString()
    : value?.toString() ?? '';

class _Search extends StatefulWidget {
  const _Search(this.c, this.p);
  final JsRuntimeClient c;
  final JsPageStore p;
  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  Timer? timer;
  late final text = TextEditingController(text: widget.p.config['keyword']);
  @override
  void dispose() {
    timer?.cancel();
    text.dispose();
    super.dispose();
  }

  void submit(String keyword) {
    timer?.cancel();
    widget.c.send('query', {
      'instanceId': widget.p.id,
      'query': {'keyword': keyword},
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: TextField(
          controller: text,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: '搜索作品',
            suffixIcon: IconButton(
              icon: const Icon(Icons.arrow_forward),
              onPressed: () => submit(text.text),
            ),
          ),
          onSubmitted: submit,
          onChanged: (v) {
            timer?.cancel();
            widget.c.send('cancelSuggest', {'instanceId': widget.p.id});
            setState(() => widget.p.suggestions = []);
            timer = Timer(
              const Duration(milliseconds: 300),
              () => widget.c.send('suggest', {
                'keyword': v,
                'instanceId': widget.p.id,
              }),
            );
          },
        ),
      ),
      for (final hit in widget.p.suggestions.take(3))
        ListTile(
          dense: true,
          title: Text(hit['title']),
          subtitle: hit['subtitle'] == null ? null : Text(hit['subtitle']),
          onTap: () => submit(hit['complete'] ?? hit['title']),
        ),
    ],
  );
}

Future<RecordData?> editOptions(
  BuildContext context,
  String title,
  RecordData schema,
  RecordData previous,
) {
  final values = {
    for (final e in schema.entries)
      e.key: previous[e.key] ?? e.value['default'],
  };
  int version = 0;
  final invalid = <String>{};
  return showDialog<RecordData>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) {
        Widget field(String key, RecordData spec) {
          final value = values[key], label = spec['title'] as String;
          void change(dynamic next) => update(() => values[key] = next);
          final options = spec['options'] ?? [];
          switch (spec['type']) {
            case 'switch':
              return SwitchListTile(
                title: Text(label),
                value: value,
                onChanged: change,
              );
            case 'multi':
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label),
                  Wrap(
                    children: [
                      for (final option in options)
                        FilterChip(
                          label: Text(option['title']),
                          selected: value.contains(option['value']),
                          onSelected: (v) => change(
                            v
                                ? [...value, option['value']]
                                : (List.of(value)..remove(option['value'])),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            case 'select':
              return ListTile(
                title: Text(label),
                trailing: DropdownButton<dynamic>(
                  value: value,
                  onChanged: change,
                  items: [
                    for (final option in options)
                      DropdownMenuItem(
                        value: option['value'],
                        child: Text(option['title']),
                      ),
                  ],
                ),
              );
            case 'range':
              return Column(
                children: [
                  Text('$label  ${value[0]} – ${value[1]}'),
                  RangeSlider(
                    values: RangeValues(
                      value[0].toDouble(),
                      value[1].toDouble(),
                    ),
                    min: spec['min'].toDouble(),
                    max: spec['max'].toDouble(),
                    onChanged: (r) => change([r.start, r.end]),
                  ),
                ],
              );
            default:
              return TextFormField(
                key: ValueKey('$key-$version'),
                initialValue: '$value',
                decoration: InputDecoration(
                  labelText: label,
                  errorText: invalid.contains(key) ? '请输入有效数字' : null,
                ),
                onChanged: (v) {
                  if (spec['type'] != 'number') {
                    change(v);
                    return;
                  }
                  final n = num.tryParse(v);
                  update(() {
                    if (n == null ||
                        !n.isFinite ||
                        n < (spec['min'] ?? double.negativeInfinity) ||
                        n > (spec['max'] ?? double.infinity)) {
                      invalid.add(key);
                    } else {
                      invalid.remove(key);
                      values[key] = n;
                    }
                  });
                },
              );
          }
        }

        return AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final e in schema.entries) ...[
                    if (e.value['group'] != null) Text(e.value['group']),
                    field(e.key, e.value),
                    if (e.value['description'] != null)
                      Text(e.value['description']),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => update(() {
                version++;
                invalid.clear();
                for (final e in schema.entries) {
                  values[e.key] = e.value['default'];
                }
              }),
              child: const Text('重置'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: invalid.isEmpty
                  ? () => Navigator.pop(ctx, values)
                  : null,
              child: const Text('确定'),
            ),
          ],
        );
      },
    ),
  );
}

class _Interaction extends StatefulWidget {
  const _Interaction(this.client, this.event, {super.key});
  final JsRuntimeClient client;
  final RecordData event;
  @override
  State<_Interaction> createState() => _InteractionState();
}

class _InteractionState extends State<_Interaction> {
  String input = '';
  void finish(dynamic value) {
    final e = widget.event, c = widget.client;
    if (!c.dialogs.remove(e)) return;
    c.send('dialogResult', {
      'instanceId': e['instanceId'],
      'dialogId': e['dialogId'],
      'value': value,
    });
    c.changed();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.event, kind = e['kind'], data = e['data'];
    void cancel() => finish(kind == 'confirm' ? false : null);
    return Stack(
      children: [
        ModalBarrier(
          dismissible: true,
          onDismiss: cancel,
          color: Colors.black45,
        ),
        AlertDialog(
          title: Text(data['title']),
          content: kind == 'select'
              ? SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final option in data['options'])
                        ListTile(
                          title: Text(option['label']),
                          onTap: () => finish(option['value']),
                        ),
                    ],
                  ),
                )
              : kind == 'prompt'
              ? TextField(
                  autofocus: true,
                  decoration: InputDecoration(hintText: data['placeholder']),
                  onChanged: (v) => input = v,
                )
              : null,
          actions: [
            if (kind != 'alert')
              TextButton(onPressed: cancel, child: const Text('取消')),
            if (kind != 'select')
              FilledButton(
                onPressed: () => finish(kind == 'prompt' ? input : true),
                child: const Text('确定'),
              ),
          ],
        ),
      ],
    );
  }
}

class _Composer extends StatefulWidget {
  const _Composer(this.c, this.p, {super.key});
  final JsRuntimeClient c;
  final JsPageStore p;
  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final controller = TextEditingController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    decoration: InputDecoration(
      hintText: '写评论',
      suffixIcon: IconButton(
        icon: const Icon(Icons.send),
        onPressed: widget.p.busy.contains('submit')
            ? null
            : () {
                if (controller.text.trim().isNotEmpty) {
                  widget.c.send('submit', {
                    'text': controller.text,
                    'instanceId': widget.p.id,
                  });
                }
              },
      ),
    ),
  );
}

class _AnchoredList extends StatefulWidget {
  const _AnchoredList(this.page, this.layout, {required this.child});
  final JsPageStore page;
  final String layout;
  final Widget child;
  @override
  State<_AnchoredList> createState() => _AnchoredListState();
}

class _AnchoredListState extends State<_AnchoredList> {
  final controller = ScrollController();
  String? first;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.page;
    final next = p.items.firstOrNull?['itemKey'];
    if (widget.layout == 'list' && controller.hasClients) {
      final target = p.jumpPage;
      final offset = controller.offset;
      final pos = target != null
          ? p.pages.entries
                .where((e) => e.key < target)
                .fold<int>(0, (a, e) => a + e.value.length)
          : first != null && first != next
          ? p.items.indexWhere((i) => i['itemKey'] == first)
          : 0;
      if (target != null || pos > 0) {
        p.jumpPage = null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !controller.hasClients) return;
          controller.jumpTo(
            ((target == null ? offset : 0) + pos * 128.0).clamp(
              0,
              controller.position.maxScrollExtent,
            ),
          );
        });
      }
    }
    first = next;
    return PrimaryScrollController(controller: controller, child: widget.child);
  }
}
