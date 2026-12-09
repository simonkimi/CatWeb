import 'package:catweb/ui/widgets/side_navigation.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('expanded sidebar shows the current site name', (tester) async {
    var extended = true;
    await tester.pumpWidget(
      CupertinoApp(
        home: StatefulBuilder(
          builder: (context, setState) => Row(
            children: [
              SideNavigation(
                title: 'E-Hentai',
                extended: extended,
                onExtendedChanged: (value) => setState(() => extended = value),
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                destinations: const [
                  SideNavigationDestination(
                    label: '主页',
                    icon: CupertinoIcons.home,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('E-Hentai'), findsOneWidget);
    expect(find.text('主页'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('收起侧边栏'));
    await tester.pump();

    expect(extended, isFalse);
    expect(find.text('E-Hentai'), findsNothing);
    expect(find.text('主页'), findsOneWidget);
  });
}
