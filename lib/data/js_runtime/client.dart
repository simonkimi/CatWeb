import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:catweb/src/rust/api/js_runtime.dart' as native;
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import 'images.dart';

typedef RecordData = Map<String, dynamic>;

class JsPageStore {
  JsPageStore(this.id, this.kind);
  final int id;
  final String kind;
  final fields = <String, dynamic>{},
      config = <String, dynamic>{},
      status = <String, dynamic>{};
  // Only addresses delivered with a list row may be prefetched. A late
  // single-image response must never trigger downloads in a remounted Reader.
  final suppliedImage = Expando<bool>();
  final pages = SplayTreeMap<int, List<RecordData>>();
  final busy = <Object>{};
  List suggestions = [];
  int submitted = 0;
  int? jumpPage;
  RecordData? offlineSource;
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
      case 'removePage':
      case 'pageOrder':
        final number = change['page'] as int;
        final old = pages[number];
        final start = pages.entries
            .where((e) => e.key < number)
            .fold<int>(0, (i, e) => i + e.value.length);
        final fresh = (change['items'] as List? ?? []).cast<RecordData>();
        if (kind == 'reader') {
          for (final row in fresh) {
            suppliedImage[row] = row['image'] != null;
          }
        }
        final next = change['type'] == 'pageOrder'
            ? (change['order'] as List)
                  .map(
                    (key) =>
                        index[key] ??
                        fresh.firstWhere((row) => row['itemKey'] == key),
                  )
                  .toList()
            : fresh;
        items.replaceRange(start, start + (old?.length ?? 0), next);
        for (final row in old ?? <RecordData>[]) {
          index.remove(row['itemKey']);
        }
        if (change['type'] == 'removePage') {
          pages.remove(number);
        } else {
          pages[number] = next;
        }
        for (final row in next) {
          index[row['itemKey']] = row;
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
  InstallationImages? downloads;
  String origin = 'https://fixture.invalid';
  final _pictures = <Future<void>>{};
  final refreshes = <String>{};
  final versions = <String, int>{};
  void refreshImage(RecordData data) {
    final key = jsonEncode(data);
    refreshes.add(key);
    versions[key] = (versions[key] ?? 0) + 1;
    changed();
  }

  void track(ImageLease lease) {
    _pictures.add(lease.ready);
    lease.ready.then((_) {
      _pictures.remove(lease.ready);
      if (!_closed && !lease.released) {
        if (lease.failure != null) {
          events.add({
            'type': 'imageFailure',
            'actionId': lastAction,
            'error': lease.failure.toString(),
          });
        }
        notifyListeners();
      }
    });
  }

  final _active = <int>{};
  Completer<void>? _idle;
  Future<void> get idle async {
    while (_active.isNotEmpty) {
      await (_idle ??= Completer<void>()).future.timeout(
        const Duration(seconds: 60),
      );
    }
  }

  Future<void> get painted async {
    while (_pictures.isNotEmpty) {
      await Future.wait(_pictures.toList())
          .timeout(const Duration(seconds: 30));
    }
  }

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
  RecordData preferences = {}, display = {};
  void changed() {
    if (!_closed) notifyListeners();
  }

  Future<void> preference(String key, String value) async {
    display[key] = value;
    changed();
    if (downloads != null) {
      await native.installationPreferences(
        installation: downloads!.installation,
        display: true,
        value: jsonEncode(display),
      );
    }
  }

  RecordData siteInfo = {};
  final dialogs = <RecordData>[];
  final notices = <String>[];
  String? failure;
  JsPageStore? get current => stores.isEmpty ? null : stores.values.last;

  static Future<JsRuntimeClient> create(
    String sdk,
    String site,
    String fixtures,
    String images, {
    native.InstallationSession? installation,
    InstallationImages? downloads,
    String origin = 'https://fixture.invalid',
    bool awaitEntry = true,
    bool measure = false,
    bool performance = false,
  }) async {
    final runtime = installation != null
        ? await native.createInstalledRuntime(
            installation: installation,
            sdk: sdk,
            site: site,
          )
        : await native.createJsRuntime(
            sdk: sdk,
            site: site,
            fixtures: fixtures,
          );
    final c = JsRuntimeClient._(
      runtime,
      installation != null
          ? {}
          : (jsonDecode(images) as RecordData).map(
              (k, v) => MapEntry(k, base64Decode(v as String)),
            ),
    );
    c.origin = origin;
    c.downloads = downloads;
    downloads?.audit = measure;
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
      if (measure) {
        await c.send('openEntry');
        if (awaitEntry) await c.idle;
      }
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
        'at': clock.elapsedMicroseconds,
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
      if ((performance || downloads != null) && !terminal.isCompleted) {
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
      if (type == 'imageDefaults') {
        downloads?.defaults.addAll(event['headers'] as RecordData);
        return;
      }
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
        case 'asyncStart':
          _active.add(event['task'] as int);
        case 'asyncDone':
          _active.remove(event['task']);
          if (_active.isEmpty) {
            _idle?.complete();
            _idle = null;
          }
        case 'jumpTarget':
          stores[id]?.jumpPage = event['page'];
        case 'actionState':
          final store = stores[id];
          if (event['busy'] == true) {
            store?.busy.add(event['key']);
          } else {
            store?.busy.remove(event['key']);
          }
          if (store != null &&
              event['key'] == 'submit' &&
              event['ok'] == true) {
            store.submitted++;
          }
        case 'suggestions':
          stores[id]?.suggestions = event['results'];
        case 'dialog':
          if (current?.id == id) dialogs.add(event);
        case 'dismiss':
          dialogs.removeWhere((d) => d['dialogId'] == event['dialogId']);
        case 'toast':
          if (current?.id == id) notices.add(event['text']);
        case 'runtimeReady':
          siteInfo = event;
          dialogs.clear();
          notices.clear();
          _active.clear();
          _idle?.complete();
          _idle = null;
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
            store.offlineSource ??= event['offlineSource'];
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
            'actionState',
            'dialog',
            'dismiss',
            'toast',
            'suggestions',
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
      await downloads?.close();
      if (performance || downloads != null) {
        await terminal.future.timeout(const Duration(seconds: 10));
      }
    } finally {
      await _subscription.cancel();
      _runtime.dispose();
      super.dispose();
    }
  }
}
