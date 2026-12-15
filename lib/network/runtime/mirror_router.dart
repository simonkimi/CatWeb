import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/site_runtime/mirror_rules.dart';
import 'package:catweb/data/site_runtime/site_definition.dart';
import 'package:dio/dio.dart';

import 'mirror_probe.dart';

const mirrorSnapshotKey = 'catweb.mirrorSnapshot';
const mirrorFailureCodes = {500, 502, 503, 504};
bool mirrorNetworkFailure(DioException e) =>
    e.type == DioExceptionType.connectionError ||
    e.type == DioExceptionType.connectionTimeout ||
    e.type == DioExceptionType.receiveTimeout ||
    e.type == DioExceptionType.sendTimeout ||
    (e.type == DioExceptionType.unknown && e.error is SocketException) ||
    (e.type == DioExceptionType.badResponse &&
        mirrorFailureCodes.contains(e.response?.statusCode));

typedef MirrorRoute = ({String id, String origin, int version});

final class _Node {
  _Node(this.origin);
  final String origin;
  Duration? latency;
  bool? reachable;
  int failures = 0;
  DateTime? lastSuccess;
  DateTime? until;
}

final class _Group {
  _Group(MirrorGroup group)
    : nodes = group.origins.map(_Node.new).toList(),
      path = group.probePath,
      pending = group.origins.length;
  final String path;
  final List<_Node> nodes;
  final ready = Completer<void>();
  int pending;
  int nextProbe = 0;
  int version = 0;
  _Node? current;

  _Node preferred(DateTime now, Set<String> tried) {
    final candidates = [current!, ...nodes.where((n) => n != current)];
    final available = candidates
        .where((n) => n.until?.isAfter(now) != true)
        .toList();
    final pool = available.isEmpty ? candidates : available;
    final fresh = pool.where((n) => !tried.contains(n.origin)).toList();
    final ranked = fresh.isEmpty ? pool : fresh;
    return ranked.where((n) => n.reachable == true).firstOrNull ??
        ranked.where((n) => n.reachable == null).firstOrNull ??
        ranked.first;
  }

  void select(_Node node) {
    current = node;
    if (!ready.isCompleted) ready.complete();
  }
}

/// One instance per site session. Probe order is interleaved across groups.
final class MirrorRouter {
  MirrorRouter(
    List<MirrorGroup> groups, {
    Future<bool> Function(Uri)? probe,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       _groups = {
         for (final group in groups) group.id.toLowerCase(): _Group(group),
       } {
    // Round-robin without scanning exhausted groups on each pass.
    final queue = Queue<_Group>.of(_groups.values);
    Future<void> worker() async {
      while (!_closed && queue.isNotEmpty) {
        final group = queue.removeFirst();
        final node = group.nodes[group.nextProbe++];
        if (group.nextProbe < group.nodes.length) queue.add(group);
        final watch = Stopwatch()..start();
        var ok = false;
        try {
          ok = await (probe ?? _probe.check)(
            Uri.parse(node.origin + group.path),
          );
        } catch (_) {
          /* Network failures leave this node available as a last resort. */
        }
        if (_closed) return;
        node.latency = watch.elapsed;
        if (node.lastSuccess == null && node.failures == 0) node.reachable = ok;
        group.pending--;
        if (group.current == null && (ok || group.pending == 0)) {
          group.select(ok ? node : group.nodes.first);
        }
      }
    }

    for (var i = 0; i < 6 && queue.isNotEmpty; i++) {
      unawaited(worker());
    }
  }
  final _probe = MirrorProbe();
  final Map<String, _Group> _groups;
  final DateTime Function() _now;
  bool _closed = false;
  bool get hasGroups => _groups.isNotEmpty;

  _Group _group(String id) =>
      _groups[id.toLowerCase()] ?? (throw FormatException('未知镜像组 $id'));
  Map<String, String> snapshot([MirrorRoute? route]) => {
    for (final e in _groups.entries)
      e.key: (e.value.current ?? e.value.nodes.first).origin,
    if (route != null) route.id: route.origin,
  };

  Future<void> wait(
    Iterable<String> ids,
    CancellationScope cancellation,
  ) async {
    cancellation.throwIfCancelled();
    final waiting = ids.map(_group).where((g) => !g.ready.isCompleted).toSet();
    if (waiting.isNotEmpty) {
      final interrupted = Completer<void>();
      final unlink = cancellation.onCancel((_) {
        interrupted.complete();
      });
      try {
        await Future.any([
          Future.wait(waiting.map((g) => g.ready.future)).then((_) {}),
          interrupted.future,
        ]);
      } finally {
        unlink();
      }
    }
    cancellation.throwIfCancelled();
    if (_closed) throw const CancellationException();
  }

  Future<void> waitAll(CancellationScope cancellation) =>
      wait(_groups.keys, cancellation);

  Future<MirrorRoute> choose(
    String id,
    Set<String> tried,
    CancellationScope cancellation,
  ) async {
    await wait([id], cancellation);
    final group = _group(id);
    final selected = group.preferred(_now(), tried);
    tried.add(selected.origin);
    return (
      id: id.toLowerCase(),
      origin: selected.origin,
      version: group.version,
    );
  }

  void report(MirrorRoute route, {required bool success}) {
    final group = _group(route.id);
    if (_closed || route.version != group.version) return;
    final node = group.nodes.firstWhere((n) => n.origin == route.origin);
    if (success) {
      if (group.current != node) group.version++;
      group.select(node);
      node
        ..failures = 0
        ..until = null
        ..reachable = true
        ..lastSuccess = _now();
    } else {
      group.version++;
      node.failures++;
      node.until = _now().add(
        Duration(
          seconds: switch (node.failures) {
            1 => 30,
            2 => 120,
            _ => 600,
          },
        ),
      );
      if (group.current == node) {
        group.select(group.preferred(_now(), const {}));
      }
    }
  }

  void dispose() {
    _closed = true;
    _probe.close();
    for (final group in _groups.values) {
      if (!group.ready.isCompleted) group.ready.complete();
    }
  }
}

Iterable<String> headerGroups(Iterable<String> headers) =>
    headers.expand(mirrorToken.allMatches).map((m) => m[1]!);
