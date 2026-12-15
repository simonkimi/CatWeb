import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:catweb/ui/pages/javascript_editor/editor.dart';
import 'package:catweb/ui/widgets/dialog.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import 'rule_inset_list.dart';
import 'rules_editor_controller.dart';

Future<ImageTransformerRule?> _edit(
  BuildContext context, [
  ImageTransformerRule? rule,
]) async {
  final name = await showCupertinoInputDialog(
    context,
    title: '转换器名称',
    initialValue: rule?.name,
  );
  if (!context.mounted || name == null || name.trim().isEmpty) return null;
  final script = ValueNotifier(
    rule?.script ??
        r'''// $image.width、$image.height 是原图尺寸，$image.context 是图片处理参数。
// 返回 [{sx, sy, width, height, dx, dy}] 来搬移矩形，或返回 null 保留原图。
return null;''',
  );
  try {
    await Navigator.of(context).push<void>(
      CupertinoPageRoute(builder: (_) => JavaScriptEditor(script: script)),
    );
    if (!context.mounted) return null;
    if (script.value.trim().isEmpty) {
      await showCupertinoConfirmDialog(
        context: context,
        title: '脚本为空，未保存转换器',
        showCancel: false,
      );
      return null;
    }
    return ImageTransformerRule(
      id: rule?.id ?? 'image-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      script: script.value,
    );
  } finally {
    script.dispose();
  }
}

enum _Choice { none, create, edit }

class ImageTransformTile extends StatelessWidget {
  const ImageTransformTile({
    super.key,
    required this.rules,
    required this.id,
    required this.onChanged,
  });

  final List<ImageTransformerRule> rules;
  final String? id;
  final void Function(ImageTransformerRule?) onChanged;

  @override
  Widget build(BuildContext context) {
    final current = rules.where((r) => r.id == id).firstOrNull;
    return CupertinoListTile.notched(
      title: const Text('图片转换器'),
      additionalInfo: Text(
        current?.name ?? '无',
        style: TextStyle(
          color: current == null
              ? CupertinoColors.tertiaryLabel.resolveFrom(context)
              : CupertinoColors.secondaryLabel.resolveFrom(context),
        ),
      ),
      trailing: const CupertinoListTileChevron(),
      onTap: () async {
        final selected = await showCupertinoSelectDialog<Object>(
          context: context,
          title: '图片转换器',
          cancelText: '取消',
          selectedValue: current ?? _Choice.none,
          items: [
            const SelectTileItem(title: '无', value: _Choice.none),
            for (final rule in rules)
              SelectTileItem(title: rule.name, value: rule),
            const SelectTileItem(title: '新建转换器', value: _Choice.create),
            if (current != null)
              const SelectTileItem(
                title: '编辑当前转换器（所有引用生效）',
                value: _Choice.edit,
              ),
          ],
        );
        if (selected == null || !context.mounted) return;
        if (selected == _Choice.none) {
          onChanged(null);
        } else if (selected is ImageTransformerRule) {
          onChanged(selected);
        } else {
          final next = await _edit(
            context,
            selected == _Choice.edit ? current : null,
          );
          if (next != null && context.mounted) onChanged(next);
        }
      },
    );
  }
}

class ImageTransformerManager extends StatelessWidget {
  const ImageTransformerManager({super.key, required this.editor});
  final RulesEditorController editor;

  Future<void> _save(BuildContext context, [ImageTransformerRule? rule]) async {
    final next = await _edit(context, rule);
    if (next != null && context.mounted) editor.upsertTransformer(next);
  }

  Future<void> _delete(BuildContext context, ImageTransformerRule rule) async {
    final references = [
      for (final parser in editor.definition.parsers)
        for (final entry in parser.config.imageTransforms.entries)
          if (entry.value == rule.id) '${parser.name} / ${entry.key}',
    ];
    if (references.isNotEmpty) {
      await showCupertinoConfirmDialog(
        context: context,
        title: '请先解除以下绑定',
        content: references.join('\n'),
        showCancel: false,
      );
      return;
    }
    final confirmed = await showCupertinoConfirmDialog(
      context: context,
      title: '删除「${rule.name}」？',
      content: '如果页面脚本直接使用了该 ID，请同时更新脚本。',
    );
    if (confirmed == true && context.mounted) editor.removeTransformer(rule.id);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: editor,
    builder: (context, _) => RuleInsetSection(
      addLabel: '新建转换器',
      onAdd: () => _save(context),
      children: [
        for (final rule in editor.definition.imageTransformers)
          CupertinoListTile.notched(
            title: Text(rule.name),
            subtitle: Text(rule.id),
            onTap: () => _save(context, rule),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _delete(context, rule),
              child: const Icon(
                CupertinoIcons.delete,
                color: CupertinoColors.systemRed,
              ),
            ),
          ),
      ],
    ),
  );
}
