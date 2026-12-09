import 'package:catweb/ui/pages/rules_add_guide/rules_form_fields.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('minus reveals a trailing delete button before removing the row', (
    tester,
  ) async {
    final values = <Map<String, Object?>>[];
    await tester.pumpWidget(
      CupertinoApp(
        home: CupertinoPageScaffold(
          child: RuleKeyValueEditor(
            label: '请求头',
            initialValue: const {'User-Agent': 'catweb'},
            onChanged: values.add,
          ),
        ),
      ),
    );

    expect(find.byType(CupertinoTextField), findsNWidgets(2));
    expect(_deleteButtonWidth(tester), 0);

    await tester.tap(find.byIcon(CupertinoIcons.minus_circle_fill));
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoTextField), findsNWidgets(2));
    expect(values, isEmpty);
    expect(_deleteButtonWidth(tester), 76);

    await tester.tap(find.text('删除'));
    await tester.pump();
    expect(find.byType(CupertinoTextField), findsNWidgets(2));

    await tester.pumpAndSettle();

    expect(find.byType(CupertinoTextField), findsNothing);
    expect(values, [isEmpty]);
  });
}

double _deleteButtonWidth(WidgetTester tester) {
  final padding = tester.widget<Padding>(
    find.byWidgetPredicate((widget) {
      final padding = widget is Padding ? widget.padding : null;
      return widget is Padding &&
          widget.child is Row &&
          padding is EdgeInsets &&
          padding.left == 0 &&
          padding.top == 0 &&
          padding.bottom == 0;
    }),
  );
  return (padding.padding as EdgeInsets).right;
}
