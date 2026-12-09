import 'package:catweb/ui/pages/rules_add_guide/rules_domain_value_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

class RulesCookiesPage extends StatelessWidget {
  const RulesCookiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<RulesEditorController>();
    return DomainValueRulesPage(
      title: 'Cookies',
      rules: editor.definition.options.cookies,
      onChanged: (rules) => editor.updateOptions(
        editor.definition.options.copyWith(cookies: rules),
      ),
    );
  }
}
