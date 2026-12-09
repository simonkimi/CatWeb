import 'package:catweb/ui/pages/rules_add_guide/rules_domain_value_page.dart';
import 'package:catweb/ui/pages/rules_add_guide/rules_editor_controller.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

class RulesHeaderPage extends StatelessWidget {
  const RulesHeaderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<RulesEditorController>();
    return DomainValueRulesPage(
      title: 'Headers',
      rules: editor.definition.options.headers,
      onChanged: (rules) => editor.updateOptions(
        editor.definition.options.copyWith(headers: rules),
      ),
    );
  }
}
