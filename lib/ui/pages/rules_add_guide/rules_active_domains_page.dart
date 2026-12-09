import 'package:catweb/data/site_runtime/active_request_hosts.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_form_fields.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class ActiveDomainsSection extends StatefulWidget {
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
  State<ActiveDomainsSection> createState() => _ActiveDomainsSectionState();
}

class _ActiveDomainsSectionState extends State<ActiveDomainsSection> {
  late final List<_HostDraft> drafts = [
    for (final domain in widget.domains) _HostDraft(domain),
  ];

  String? get _baseHost =>
      normalizeActiveDomain(Uri.tryParse(widget.baseUrl)?.host ?? '');

  @override
  Widget build(BuildContext context) {
    return RuleDeleteGroup(
      child: CupertinoListSection.insetGrouped(
        hasLeading: false,
        dividerMargin: 50,
        additionalDividerMargin: 0,
        footer: Text(
          '安全模式下，页面请求和 \$fetch 只能访问站点地址以及这里的域名。'
          '页面内容里指向外部的地址不受限制。关闭安全模式后不限制域名。',
          style: TextStyle(
            fontSize: 13,
            color: CupertinoColors.secondaryLabel.resolveFrom(context),
          ),
        ),
        children: [
          for (var index = 0; index < drafts.length; index++)
            _HostRow(
              key: ObjectKey(drafts[index]),
              draft: drafts[index],
              onChanged: _publish,
              onDelete: () {
                final removed = drafts.removeAt(index);
                _publish();
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => removed.dispose(),
                );
              },
            ),
          RuleAddRow(
            onTap: () {
              drafts.add(_HostDraft(''));
              _publish();
            },
          ),
        ],
      ),
    );
  }

  void _publish() {
    final seen = <String>{};
    final saved = <String>[];
    final baseHost = _baseHost;
    for (final draft in drafts) {
      final raw = draft.controller.text;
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
    widget.onChanged(saved);
    setState(() {});
  }

  @override
  void dispose() {
    for (final draft in drafts) {
      draft.dispose();
    }
    super.dispose();
  }
}

class _HostDraft {
  _HostDraft(String text)
    : controller = TextEditingController(text: text),
      error = null;

  final TextEditingController controller;
  String? error;

  void dispose() => controller.dispose();
}

class _HostRow extends StatelessWidget {
  const _HostRow({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onDelete,
  });

  final _HostDraft draft;
  final VoidCallback onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return RuleDeletableRow(
      id: draft,
      onDelete: onDelete,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CupertinoTextField.borderless(
            controller: draft.controller,
            placeholder: '',
            keyboardType: TextInputType.url,
            onChanged: (_) => onChanged(),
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
