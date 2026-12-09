import 'package:catweb/data/controller/db.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/i18n.dart';
import 'package:catweb/ui/pages/view_page/empty/empty.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('empty state opens site manager instead of creating a site', (
    tester,
  ) async {
    final db = DbService(
      database: AppDataBase.forTesting(NativeDatabase.memory()),
    );
    addTearDown(db.dispose);

    await tester.pumpWidget(
      Provider.value(
        value: db,
        child: CupertinoApp(
          locale: const Locale('zh'),
          localizationsDelegates: I.localizationsDelegates,
          supportedLocales: I.supportedLocales,
          home: const EmptyFragment(),
        ),
      ),
    );

    expect(find.text('添加站点'), findsNothing);
    expect(find.text('站点管理'), findsOneWidget);

    await tester.tap(find.text('站点管理'));
    await tester.pumpAndSettle();

    expect(find.text('没有找到站点'), findsOneWidget);
    expect(find.text('规则编辑'), findsNothing);
  });
}
