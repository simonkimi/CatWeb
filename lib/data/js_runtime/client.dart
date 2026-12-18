import 'dart:async';
import 'dart:convert';

import 'package:catweb/src/rust/api/js_runtime.dart' as native;
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

typedef RecordData = Map<String, dynamic>;

class JsPageStore {
  JsPageStore(this.id, this.kind);
  final int id;
  final String kind;
  final fields = <String, dynamic>{},
      config = <String, dynamic>{},
      status = <String, dynamic>{};
  final pages = <int, List<RecordData>>{};
  final index = <String, RecordData>{};
  bool visible = false;
  List<RecordData> get items => pages.values.expand((p) => p).toList();
  void apply(RecordData change) {
    switch (change['type']) {
      case 'pageInit':
        break;
      case 'pageFields':
        fields.addAll(change['fields'] as RecordData);
      case 'sourceState':
        status.addAll(change['fields'] as RecordData);
      case 'configFields':
        config.addAll(change['fields'] as RecordData);
      case 'appendPage':
      case 'replacePage':
        final number = change['page'] as int;
        for (final item in pages[number] ?? <RecordData>[]) {
          index.remove(item['itemKey']);
        }
        final items = (change['items'] as List).cast<RecordData>();
        pages[number] = items;
        for (final item in items) {
          index[item['itemKey'] as String] = item;
        }
      case 'itemFields':
        index[change['itemKey']]?.addAll(change['fields'] as RecordData);
      default:
        throw FormatException('未知更新 ${change['type']}');
    }
  }
}

class JsRuntimeClient extends ChangeNotifier {
  JsRuntimeClient._(this._runtime, this.images);
  final native.JsRuntime _runtime;
  final Map<String, Uint8List> images;
  final stores = <int, JsPageStore>{};
  final pending = <int, RecordData>{};
  final events = <RecordData>[];
  final held = {'comments'};
  final clock = Stopwatch()..start();
  final _listening = Completer<void>();
  late final StreamSubscription<Uint8List> _subscription;
  bool _closed = false;
  String? failure;
  JsPageStore? get current => stores.isEmpty ? null : stores.values.last;

  static Future<JsRuntimeClient> create(
    String sdk,
    String site,
    String fixtures,
    String images,
  ) async {
    final runtime = await native.createJsRuntime(
      sdk: sdk,
      site: site,
      fixtures: fixtures,
    );
    final c = JsRuntimeClient._(
      runtime,
      (jsonDecode(images) as RecordData).map(
        (k, v) => MapEntry(k, base64Decode(v as String)),
      ),
    );
    c._subscription = native
        .subscribeJsRuntime(runtime: runtime)
        .listen(
          c._receive,
          onError: c._error,
          onDone: () {
            if (!c._closed) c._error(StateError('JS 工作线程已退出'));
          },
        );
    try {
      await c._listening.future.timeout(const Duration(seconds: 10));
      await c.send('start');
      return c;
    } catch (_) {
      await c.close();
      rethrow;
    }
  }

  void _error(Object error) {
    failure = error.toString();
    if (!_listening.isCompleted) _listening.completeError(error);
    if (!_closed) notifyListeners();
  }

  Future<void> send(String type, [RecordData args = const {}]) async {
    if (_closed) return;
    await native.dispatchJsRuntime(
      runtime: _runtime,
      command: jsonEncode({'type': type, 'instanceId': current?.id, ...args}),
    );
  }

  Future<void> control(String action, {String? kind, int? requestId}) async {
    if (kind != null) {
      if (action == 'hold') {
        held.add(kind);
      } else {
        held.remove(kind);
      }
      notifyListeners();
    }
    await send('fixtureControl', {
      'action': action,
      'kind': kind,
      'requestId': requestId,
    });
  }

  void _receive(Uint8List bytes) {
    if (_closed) return;
    final at = clock.elapsedMicroseconds;
    try {
      final event = jsonDecode(utf8.decode(bytes)) as RecordData;
      final type = event['type'], id = event['instanceId'];
      if (type == 'listening') {
        _listening.complete();
        return;
      }
      events.add(event);
      switch (type) {
        case 'runtimeReady':
          stores.clear();
          pending.clear();
          held
            ..clear()
            ..add('comments');
          failure = null;
          unawaited(send('openEntry'));
        case 'diagnostic':
          if (stores.isEmpty) failure = event['message'] as String;
        case 'requestTrace':
          final key = event['requestId'] as int;
          if (event['state'] == 'pending') {
            pending[key] = event;
          }
          if (['cancelled', 'completed', 'failed'].contains(event['state'])) {
            pending.remove(key);
          }
        case 'navigation':
          if (event['action'] == 'dispose') {
            stores.remove(id);
          } else {
            final store = stores.putIfAbsent(
              id as int,
              () => JsPageStore(id, event['kind'] as String),
            );
            store.visible = event['action'] == 'show';
          }
        case 'updateBatch':
          final page = stores[id];
          final tag = {
            'runtimeId': event['runtimeId'],
            'instanceId': id,
            'batchId': event['batchId'],
          };
          events.add({
            ...tag,
            'type': 'received',
            'at': at,
            'bytes': bytes.length,
          });
          if (page == null) {
            events.add({...tag, 'type': 'discarded', 'reason': 'disposed'});
            break;
          }
          for (final change in (event['changes'] as List).cast<RecordData>()) {
            page.apply(change);
          }
          events.add({
            ...tag,
            'type': 'applied',
            'at': clock.elapsedMicroseconds,
            'visible': page.visible,
          });
          if (page.visible) {
            SchedulerBinding.instance.addPostFrameCallback((_) {
              if (!_closed && page.visible && stores[id] == page) {
                events.add({
                  ...tag,
                  'type': 'frame',
                  'at': clock.elapsedMicroseconds,
                });
              }
            });
          }
      }
      notifyListeners();
    } catch (e) {
      _error(e);
    }
  }

  RecordData get summary {
    final counts = <String, int>{};
    int bytes = 0;
    for (final e in events) {
      final name = (e['state'] ?? e['type']) as String;
      counts[name] = (counts[name] ?? 0) + 1;
      if (e['type'] == 'sent') bytes += e['bytes'] as int;
    }
    return {'events': counts, 'payloadBytes': bytes};
  }

  String get jsonLines => events.map(jsonEncode).join('\n');
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await native.closeJsRuntime(runtime: _runtime);
    await _subscription.cancel();
    _runtime.dispose();
    super.dispose();
  }
}
