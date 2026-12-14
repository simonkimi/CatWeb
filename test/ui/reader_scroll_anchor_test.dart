import 'package:catweb/ui/pages/view_page/image/reader_scroll_anchor.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

void main() {
  testWidgets('纵向滚动和跳页回滚后，异步更新高度保持首张可见图的位置', (tester) async {
    final positions = ItemPositionsListener.create();
    final controller = ItemScrollController();
    final anchor = ReaderScrollAnchor(positions);
    final heights = ValueNotifier(<int, double>{});
    addTearDown(heights.dispose);
    await tester.pumpWidget(
      CupertinoApp(
        color: const Color(0xffffffff),
        home: ScrollablePositionedList.builder(
          itemCount: 30,
          physics: anchor.physics,
          itemPositionsListener: positions,
          itemScrollController: controller,
          itemBuilder: (_, index) => anchor.track(
            index,
            ValueListenableBuilder(
              valueListenable: heights,
              builder: (_, values, _) => SizedBox(
                key: ValueKey('image-$index'),
                height: values[index] ?? 200,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> scroll(double dy) async {
      await tester.drag(find.byType(Scrollable).first, Offset(0, dy));
      await tester.pumpAndSettle();
    }

    double top(int index) =>
        tester.getTopLeft(find.byKey(ValueKey('image-$index'))).dy;
    await scroll(-470);
    final before = top(2);
    expect(before, inExclusiveRange(-200, 0));
    heights.value = {0: 270, 1: 230, 4: 300};
    await tester.pumpAndSettle();
    expect(top(2), closeTo(before, 0.01));
    controller.jumpTo(index: 15);
    await tester.pumpAndSettle();
    await scroll(470);
    final afterJump = top(12);
    expect(afterJump, inExclusiveRange(-200, 0));
    heights.value = {12: 240, 13: 250, 14: 260, 16: 350};
    await tester.pumpAndSettle();
    expect(top(12), closeTo(afterJump, 0.01));
  });
}
