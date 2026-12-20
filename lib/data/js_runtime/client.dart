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
  final items = <RecordData>[];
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
        if (pages.containsKey(number)) {
          pages[number] = items;
          this.items
            ..clear()
            ..addAll(pages.values.expand((p) => p));
        } else {
          pages[number] = items;
          this.items.addAll(items);
        }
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
  bool measure = false, performance = false;
  int lastAction = 0;
  String? runtimeId;
  final _waiting = <int, Completer<void>>{};
  Future<void> get settled =>
      Future.wait(_waiting.values.map((v) => v.future))
          .timeout(const Duration(minutes: 2));
  final held = {'comments'};
  final clock = Stopwatch()..start();
  final _listening = Completer<void>();
  late final StreamSubscription<Uint8List> _subscription;
  final terminal = Completer<RecordData>();
  bool _closed = false;
  Future<void>? _closing;
  String? failure;
  JsPageStore? get current => stores.isEmpty ? null : stores.values.last;

  static Future<JsRuntimeClient> create(
    String sdk,
    String site,
    String fixtures,
    String images, {
    bool measure = false,
    bool performance = false,
  }) async {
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
    c.measure = measure;
    c.performance = performance;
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
      await c.send('start', {
        'measure': measure,
        if (performance) 'performance': true,
      });
      if (measure) await c.send('openEntry');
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
    if (_closed) throw StateError('runtime closed');
    final id = ++lastAction;
    if (measure) {
      _waiting[id] = Completer<void>();
      events.add({
        'type': 'command',
        'actionId': id,
        'command': type,
        'args': args,
        'instanceId': current?.id,
      });
    }
    try {
      await native.dispatchJsRuntime(
        runtime: _runtime,
        command: jsonEncode({
          'type': type,
          'runtimeId': runtimeId,
          if (type == 'reset' && performance) 'performance': true,
          'instanceId': current?.id,
          ...args,
          'actionId': id,
        }),
      );
      if (measure) await settled;
    } catch (_) {
      _waiting.remove(id)?.complete();
      rethrow;
    }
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
    if (_closed) {
      if (performance && !terminal.isCompleted) {
        final event = jsonDecode(utf8.decode(bytes)) as RecordData;
        if (event['type'] == 'runtimeClosed') terminal.complete(event);
      }
      return;
    }
    final at = clock.elapsedMicroseconds;
    try {
      final raw = measure && !performance
          ? Uint8List.fromList(bytes).asUnmodifiableView()
          : bytes;
      final event = jsonDecode(utf8.decode(raw)) as RecordData;
      final type = event['type'], id = event['instanceId'];
      if (type == 'listening') {
        if (performance) events.add(event);
        _listening.complete();
        return;
      }
      if (type == 'actionDone') {
        event['pending'] = pending.keys.toList();
        _waiting.remove(event['actionId'])!.complete();
      }
      final decoded = clock.elapsedMicroseconds;
      if (measure && !performance && type == 'updateBatch') {
        events.add({
          'type': 'wire',
          'actionId': event['actionId'],
          'bytes': raw.length,
          'raw': utf8.decode(raw),
        });
      } else if (type != 'updateBatch') {
        events.add(event);
      } else if (!performance) {
        events.add(jsonDecode(utf8.decode(raw)) as RecordData);
      }
      if (!measure && events.length > 500) events.removeRange(0, 100);
      switch (type) {
        case 'runtimeReady':
          runtimeId = event['runtimeId'] as String;
          stores.clear();
          pending.clear();
          held
            ..clear()
            ..add('comments');
          failure = null;
          if (!measure) unawaited(send('openEntry'));
        case 'diagnostic':
          if (event['fatal'] == true) {
            stores.clear();
            pending.clear();
            runtimeId = null;
          }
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
          final page = runtimeId == event['runtimeId'] ? stores[id] : null;
          final tag = {
            'runtimeId': event['runtimeId'],
            'instanceId': id,
            'batchId': event['batchId'],
            'actionId': event['actionId'],
          };
          events.add({
            ...tag,
            'type': 'received',
            'decodeUs': decoded - at,
            'at': at,
            'bytes': bytes.length,
          });
          if (page == null) {
            events.add({...tag, 'type': 'discarded', 'reason': 'disposed'});
            break;
          }
          final applying = clock.elapsedMicroseconds;
          for (final change in (event['changes'] as List).cast<RecordData>()) {
            page.apply(change);
          }
          events.add({
            ...tag,
            'type': 'applied',
            'applyUs': clock.elapsedMicroseconds - applying,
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
      if (!measure ||
          [
            'navigation',
            'updateBatch',
            'diagnostic',
            'runtimeReady',
            'requestTrace',
          ].contains(type)) {
        notifyListeners();
      }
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
  Future<void> close() => _closing ??= _close();
  Future<void> _close() async {
    _closed = true;
    for (final pending in _waiting.values) {
      pending.complete();
    }
    _waiting.clear();
    try {
      await native.closeJsRuntime(runtime: _runtime);
      if (performance) {
        await terminal.future.timeout(const Duration(seconds: 10));
      }
    } finally {
      await _subscription.cancel();
      _runtime.dispose();
      super.dispose();
    }
  }
}
