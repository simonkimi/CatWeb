import 'dart:async';
import 'dart:collection';

import '../loading/cancellation.dart';

/// Each entry is one gallery, not one image. Only active downloads have futures.
final class SiteCacheScheduler {
  SiteCacheScheduler(int limit) : _limit = limit.clamp(1, 10);
  int _limit;
  int _running = 0;
  final _ready = Queue<_Batch>();

  set limit(int value) {
    _limit = value.clamp(1, 10);
    _pump();
  }

  Future<void> run(
    CancellationScope scope,
    int count,
    Future<void> Function(int) work,
  ) async {
    scope.throwIfCancelled();
    if (count == 0) return;
    final batch = _Batch(count, work);
    _ready.add(batch);
    final unlink = scope.onCancel((_) {
      _ready.remove(batch);
      batch.stop();
    });
    try {
      _pump();
      await batch.done.future;
      scope.throwIfCancelled();
    } finally {
      unlink();
    }
  }

  void _pump() {
    while (_running < _limit && _ready.isNotEmpty) {
      final batch = _ready.removeFirst();
      final index = batch.next++;
      if (batch.next < batch.count) _ready.addLast(batch);
      _running++;
      batch.active++;
      unawaited(_dispatch(batch, index));
    }
  }

  Future<void> _dispatch(_Batch batch, int index) async {
    try {
      await batch.work(index);
    } catch (error, stack) {
      _ready.remove(batch);
      batch.failure ??= (error, stack);
      batch.stop();
    } finally {
      _running--;
      batch.active--;
      batch.checkDone();
      _pump();
    }
  }
}

final class _Batch {
  _Batch(this.count, this.work);
  final int count;
  final Future<void> Function(int) work;
  final done = Completer<void>();
  int next = 0, active = 0;
  (Object, StackTrace)? failure;
  void stop() {
    next = count;
    checkDone();
  }

  void checkDone() {
    if (active != 0 || next < count || done.isCompleted) return;
    if (failure case (final error, final stack)) {
      done.completeError(error, stack);
    } else {
      done.complete();
    }
  }
}
