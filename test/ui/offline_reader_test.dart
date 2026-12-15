import 'dart:async';
import 'dart:io';

import 'package:catweb/data/controller/settings.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/data/offline/offline_cache_service.dart';
import 'package:catweb/data/offline/offline_manifest.dart';
import 'package:catweb/data/offline/offline_reader.dart';
import 'package:catweb/data/reader/reader_layout.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/ui/pages/offline/cache_button.dart';
import 'package:catweb/ui/pages/view_page/image/controller/image_read_notifier.dart';
import 'package:catweb/ui/pages/view_page/image/image_reader.dart';
import 'package:catweb/ui/pages/view_page/image/image_viewer.dart';
import 'package:catweb/utils/void_image.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('无站点运行时仍使用离线布局，缺图保留位置，缓存完成时更新', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingService(await SharedPreferences.getInstance());
    addTearDown(settings.dispose);
    final dir = Directory.systemTemp.createTempSync();
    addTearDown(() => dir.deleteSync(recursive: true));
    final saved = StreamController<OfflinePage>.broadcast();
    addTearDown(saved.close);
    final task = createOfflineTask(
      uuid: 'gone',
      siteName: 'gone',
      title: '离线图集',
      source: OfflineSource('gallery', 'reader', RequestContext(), {}),
      layout: const ReaderLayout(ReaderDirection.ltr, ReaderDisplayType.double),
      quality: ImageQuality.original,
      total: 2,
    );
    final pages = [
      for (var i = 0; i < 2; i++)
        OfflinePage(
          taskId: task.id,
          position: i,
          path: '$i.img',
          geometry: '{}',
          quality: 'original',
        ),
    ];
    final session = OfflineReaderSource(
      dir.path,
      pages,
    ).session(task, saved.stream);
    await tester.pumpWidget(
      Provider.value(
        value: settings,
        child: CupertinoApp(home: ImageReader(session: session)),
      ),
    );
    await tester.pump();
    expect(find.byType(CacheButton), findsNothing);
    expect(find.byType(ImageViewer), findsNWidgets(2));
    final viewer = tester.element(find.byType(ImageViewer).first);
    final reader = viewer.read<ReaderNotifier>();
    settings.readerDirectory.value = ReaderDirection.ttb;
    await tester.pump();
    expect(reader.readerDirectory, ReaderDirection.ltr);
    expect(reader.layout.type, ReaderDisplayType.double);
    expect(find.text('离线图集'), findsOneWidget);
    Future<void> waitForMissing(int count) async {
      final placeholder = find.text('图片尚未缓存或文件缺失');
      for (var attempt = 0; attempt < 100; attempt++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
        if (placeholder.evaluate().length == count) break;
      }
      expect(placeholder, findsNWidgets(count));
    }

    await waitForMissing(2);
    File('${dir.path}/1.img').writeAsBytesSync(voidImageData);
    saved.add(pages.last);
    await tester.pump();
    await waitForMissing(1);
    await tester.pumpWidget(const SizedBox());
  });
}
