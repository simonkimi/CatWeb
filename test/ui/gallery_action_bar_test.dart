import 'package:catweb/ui/pages/view_page/gallery/gallery_action_bar.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final width in [320.0, 800.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'gallery action layout at width $width and text scale $scale',
        (tester) async {
          await tester.binding.setSurfaceSize(Size(width, 600));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          var pressed = 0;
          await tester.pumpWidget(
            CupertinoApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: CupertinoPageScaffold(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: GalleryActionBar(
                    children: [
                      for (var i = 0; i < 7; i++)
                        GalleryActionButton(
                          title: i == 0 ? '收藏' : '这是一个很长的收藏夹名称 $i',
                          icon: const Icon(CupertinoIcons.heart),
                          onPressed: () => pressed++,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final buttons = find.byType(GalleryActionButton);
          final first = tester.getRect(buttons.first);
          for (final element in buttons.evaluate()) {
            final rect = tester.getRect(find.byWidget(element.widget));
            expect(rect.width, closeTo(first.width, 0.01));
            expect(rect.left, greaterThanOrEqualTo(0));
            expect(rect.right, lessThanOrEqualTo(width + 0.01));
          }
          final lastTop = tester.getTopLeft(buttons.last).dy;
          if (width == 800 && scale == 1) {
            expect(lastTop, first.top);
          } else {
            expect(lastTop, greaterThan(first.top));
          }
          expect(first.width, lessThanOrEqualTo(scale == 1 ? 100 : 150));
          await tester.tap(find.text('收藏'));
          expect(pressed, 1);
        },
      );
    }
  }
}
