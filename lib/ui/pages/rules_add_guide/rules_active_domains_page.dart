import 'package:catweb/data/site_runtime/active_request_hosts.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_form_fields.dart';
import 'package:catweb/ui/widgets/setting_group.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class ActiveDomainsSection extends HookWidget {
  const ActiveDomainsSection({
    super.key,
    required this.domains,
    required this.baseUrl,
    required this.onChanged,
  });

  final List<String> domains;
  final String baseUrl;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    final initialDrafts = useMemoized(
      () => domains.map((domain) => _HostDraft(domain)).toList(),
    );
    final drafts = useState(initialDrafts);

    void publish(List<_HostDraft> items) {
      final seen = <String>{};
      final saved = <String>[];
      final baseHost = normalizeActiveDomain(Uri.tryParse(baseUrl)?.host ?? '');
      for (final draft in items) {
        final raw = draft.text;
        final host = normalizeActiveDomain(raw);
        if (raw.trim().isEmpty) {
          draft.error = null;
        } else if (host == null) {
          draft.error = '请输入域名或 http(s) 地址';
        } else if (host == baseHost) {
          draft.error = '站点地址已默认允许';
        } else if (!seen.add(host)) {
          draft.error = '该域名已在白名单中';
        } else {
          draft.error = null;
          saved.add(host);
        }
      }
      onChanged(saved);
      drafts.value = [...items];
    }

    return RuleDeleteGroup(
      child: CupertinoListSection.insetGrouped(
        hasLeading: false,
        footer: const SettingGroupTitle(
          '站点地址和所有镜像组中的域名已默认允许，无需重复添加。',
          inset: SettingGroupTitle.baseRowInset,
        ),
        dividerMargin: 50,
        additionalDividerMargin: 0,
        children: [
          for (final draft in drafts.value)
            _HostRow(
              key: ObjectKey(draft),
              draft: draft,
              onChanged: (text) {
                draft.text = text;
                publish(drafts.value);
              },
              onDelete: () => publish([...drafts.value]..remove(draft)),
            ),
          RuleAddRow(onTap: () => publish([...drafts.value, _HostDraft('')])),
        ],
      ),
    );
  }
}

class _HostDraft {
  _HostDraft(this.text);

  String text;
  String? error;
}

class _HostRow extends HookWidget {
  const _HostRow({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onDelete,
  });

  final _HostDraft draft;
  final ValueChanged<String> onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController(text: draft.text);
    return RuleDeletableRow(
      id: draft,
      onDelete: onDelete,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CupertinoTextField.borderless(
            controller: controller,
            placeholder: '',
            keyboardType: TextInputType.url,
            onChanged: onChanged,
            padding: const EdgeInsets.symmetric(vertical: 6),
          ),
          if (draft.error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                error,
                style: TextStyle(
                  color: CupertinoColors.systemRed.resolveFrom(context),
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
