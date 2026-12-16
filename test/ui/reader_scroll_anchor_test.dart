import 'package:catweb/ui/pages/view_page/image/layout/reader_scroll_anchor.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

void main() {
  Future<
    ({
      ItemScrollController controller,
      ValueNotifier<Map<int, double>> heights,
      ReaderScrollAnchor anchor,
    })
  >
  openList(
    WidgetTester tester, {
    double height = 200,
    bool keepFraction = true,
  }) async {
    final positions = ItemPositionsListener.create();
    final controller = ItemScrollController();
    final anchor = ReaderScrollAnchor(positions, keepFraction: keepFraction);
    final heights = ValueNotifier(<int, double>{});
    addTearDown(heights.dispose);
    await tester.pumpWidget(
      CupertinoApp(
        color: const Color(0xffffffff),
        home: ScrollablePositionedList.builder(
          itemCount: 200,
          physics: anchor.physics,
          itemPositionsListener: positions,
          itemScrollController: controller,
          itemBuilder: (_, index) => anchor.track(
            index,
            ValueListenableBuilder(
              valueListenable: heights,
              builder: (_, values, _) => SizedBox(
                key: ValueKey('image-$index'),
                height: values[index] ?? height,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (controller: controller, heights: heights, anchor: anchor);
  }

  testWidgets('纵向滚动和跳页回滚后，异步更新高度保持首张可见图的位置', (tester) async {
    final (:controller, :heights, anchor: _) = await openList(
      tester,
      keepFraction: false,
    );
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

  testWidgets('远跳后上方重排不移动落点，拖动中保持图内比例且不打断手势', (tester) async {
    final (:controller, :heights, anchor: _) = await openList(
      tester,
      height: 800,
    );
    controller.jumpTo(index: 99);
    await tester.pumpAndSettle();
    double top() =>
        tester.getTopLeft(find.byKey(const ValueKey('image-99'))).dy;
    heights.value = {98: 1777};
    await tester.pump();
    expect(top(), closeTo(0, 1));
    final finger = await tester.startGesture(const Offset(300, 480));
    await finger.moveBy(const Offset(0, -40));
    await finger.moveBy(const Offset(0, -200));
    await tester.pump();
    final before = top();
    expect(before, lessThan(-150));
    heights.value = {98: 1200, 99: 1200, 100: 400};
    await tester.pump();
    expect(top(), closeTo(before * 1.5, 1));
    await finger.moveBy(const Offset(0, -50));
    await tester.pump();
    expect(top(), closeTo(before * 1.5 - 50, 1));
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('惯性滚动时上下图片等量增减，画面持续向前且没有额外跳动', (tester) async {
    final (:heights, controller: _, anchor: _) = await openList(tester);
    final list = find.byType(Scrollable).first;
    await tester.drag(list, const Offset(0, -470));
    await tester.pumpAndSettle();
    await tester.fling(list, const Offset(0, -200), 1200);
    await tester.pump();
    const frame = Duration(milliseconds: 16);
    double top() => tester.getTopLeft(find.byKey(const ValueKey('image-3'))).dy;
    await tester.pump(frame);
    final before = top();
    expect(before, inExclusiveRange(-200, 0));
    heights.value = {2: 300, 5: 100};
    await tester.pump(frame);
    final after = top();
    expect(before - after, inExclusiveRange(0, 25));
    await tester.pump(frame);
    expect(after - top(), inExclusiveRange(0, 25));
    await tester.pumpAndSettle();
  });

  testWidgets('跳到末张后占位高度不足，真图到达仍定位顶部', (tester) async {
    final (:controller, :heights, :anchor) = await openList(tester);
    anchor.pinTarget();
    controller.jumpTo(index: 199);
    await tester.pumpAndSettle();
    double top() =>
        tester.getTopLeft(find.byKey(const ValueKey('image-199'))).dy;
    expect(top(), closeTo(400, 1));
    heights.value = {198: 1000, 199: 1500};
    await tester.pumpAndSettle();
    expect(top(), closeTo(0, 1));
  });
}
