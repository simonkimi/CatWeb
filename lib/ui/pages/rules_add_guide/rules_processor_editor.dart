import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/javascript_editor/editor.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import 'rules_editor_controller.dart';

class RulesProcessorEditor extends StatelessWidget {
  const RulesProcessorEditor({
    super.key,
    required this.editor,
    required this.response,
  });
  final RulesEditorController editor;
  final bool response;
  NetworkProcessorOptions get config => response
      ? editor.definition.options.responseProcessor
      : editor.definition.options.requestProcessor;
  void update(NetworkProcessorOptions value) => editor.updateOptions(
    response
        ? editor.definition.options.copyWith(responseProcessor: value)
        : editor.definition.options.copyWith(requestProcessor: value),
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: editor,
    builder: (context, _) => Column(
      children: [
        CupertinoListSection.insetGrouped(
          hasLeading: false,
          children: [
            CupertinoListTile(
              title: const Text('启用'),
              trailing: CupertinoSwitch(
                value: config.enabled,
                onChanged: (v) => update(config.copyWith(enabled: v)),
              ),
            ),
            for (final target in ProcessorTarget.values)
              CupertinoListTile(
                title: Text(switch (target) {
                  ProcessorTarget.document => '页面请求',
                  ProcessorTarget.fetch => '页面脚本请求',
                  ProcessorTarget.image => '图片请求',
                }),
                trailing: CupertinoSwitch(
                  value: config.targets.contains(target),
                  onChanged: (v) => update(
                    config.copyWith(
                      targets: [
                        for (final t in ProcessorTarget.values)
                          if (t == target ? v : config.targets.contains(t)) t,
                      ],
                    ),
                  ),
                ),
              ),
            if (!response)
              CupertinoListTile(
                title: const Text('允许缓存稳定结果'),
                trailing: CupertinoSwitch(
                  value: config.cacheable,
                  onChanged: (v) => update(config.copyWith(cacheable: v)),
                ),
              ),
            CupertinoListTile(
              title: const Text('脚本'),
              additionalInfo: Text(
                config.script.trim().isEmpty ? '未配置' : '已配置',
              ),
              trailing: const CupertinoListTileChevron(),
              onTap: () async {
                final script = ValueNotifier(config.script);
                await Navigator.of(context).push<void>(
                  CupertinoPageRoute(
                    builder: (_) => JavaScriptEditor(script: script),
                  ),
                );
                update(config.copyWith(script: script.value));
                script.dispose();
              },
            ),
          ],
        ),
      ],
    ),
  );
}
