import 'dart:convert';

import 'package:catweb/data/js_runtime/client.dart';
import 'package:catweb/ui/js_prototype/demo.dart';
import 'package:catweb/ui/js_prototype/app.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:io';

import 'package:catweb/src/rust/frb_generated.dart';
import 'package:catweb/ui/js_prototype/front_checks.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

class _LocalIO extends HttpOverrides {
  HttpClient connect() => super.createHttpClient(null);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const path = String.fromEnvironment('PHASE5_DIR');
  if (path.isNotEmpty) {
    setUpAll(
      () => RustLib.init(
        externalLibrary: ExternalLibrary.open(
          const String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY'),
        ),
      ),
    );
    tearDownAll(RustLib.dispose);
  }
  test(
    '完整 EH、收藏写入与前台生命周期',
    () async {
      String read(String name) =>
          File('rules/phase0/dist/phase1/$name').readAsStringSync();
      await frontChecks(
        read('catweb.runtime.js'),
        read('full.site.js'),
        read('fixtures.json'),
        read('images.json'),
        File('$path/front.jsonl'),
        httpClient: _LocalIO().connect,
      );
    },
    skip: path.isEmpty ? 'use verify:phase5' : false,
    timeout: const Timeout(Duration(minutes: 2)),
  );
  testWidgets('原生收藏选择、翻译设置和会话重建', (tester) async {
    String read(String name) =>
        File('rules/phase0/dist/phase1/$name').readAsStringSync();
    final demo = (await tester.runAsync(
      () => DemoSession.open(
        read('catweb.runtime.js'),
        read('full.site.js'),
        read('fixtures.json'),
        read('images.json'),
        httpClient: _LocalIO().connect,
      ),
    ))!;
    final c = (await tester.runAsync(() => demo.reload()))!;
    Future<void> settle() async {
      await tester.runAsync(() async {
        while (!c.events.any(
          (e) => e['type'] == 'actionDone' && e['actionId'] == c.lastAction,
        )) {
          await Future<void>.delayed(const Duration(milliseconds: 2));
        }
        await c.idle;
        await c.painted;
      });
      await tester.pumpAndSettle();
    }

    RecordData? saved;
    try {
      await tester.pumpWidget(
        PrototypeApp(
          c,
          reload: (v) async {
            saved = v;
          },
        ),
      );
      await settle();
      await tester.tap(find.byKey(const ValueKey('row-1')));
      await settle();
      expect(find.text('中文'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('action-0')));
      await settle();
      expect(find.text('选择收藏夹'), findsOneWidget);
      await tester.tap(find.byType(ListTile).first);
      await settle();
      expect(c.current!.fields['favoriteIndex'], 0);
      expect(demo.records.where((r) => r['method'] == 'POST').length, 1);
      await tester.tap(find.byKey(const ValueKey('read')));
      await settle();
      expect(find.text('1 / 3'), findsOneWidget);
      final viewer = find.byType(InteractiveViewer);
      await tester.fling(viewer, const Offset(-280, 0), 800);
      await settle();
      expect(find.text('2 / 3'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.swap_horiz));
      await tester.pumpAndSettle();
      await tester.tap(find.text('连续阅读'));
      await tester.pumpAndSettle();
      expect(c.display['direction'], 'ttb');
      await tester.drag(viewer, const Offset(0, -350));
      await tester.pumpAndSettle();
      await settle();
      expect(find.text('3 / 3'), findsOneWidget);
      final readerIndex = c.current!.config['selected'];
      await tester.tap(find.byKey(const ValueKey('back')));
      await settle();
      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('站点设置'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('翻译标签'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('确定'));
      await tester.pumpAndSettle();
      expect(saved?['translateTags'], false);
      await tester.runAsync(c.close);
      await tester.pumpWidget(const SizedBox());
      final fresh = (await tester.runAsync(() => demo.reload(saved)))!;
      expect(fresh.runtimeId, isNot(c.runtimeId));
      expect(fresh.stores.length, 1);
      expect(fresh.display['direction'], 'ttb');
      expect(fresh.preferences['translateTags'], false);
      await tester.runAsync(() async {
        await File('$path/widget.json').writeAsString(
          jsonEncode({
            'favoriteIndex': 0,
            'readerIndex': readerIndex,
            'translateTags': fresh.preferences['translateTags'],
            'stack': fresh.stores.length,
          }),
        );
      });
    } finally {
      await tester.runAsync(demo.close);
    }
  }, skip: path.isEmpty);
}
