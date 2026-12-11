import 'package:catweb/data/loading/cancellation.dart';

import 'runtime_contracts.dart';

/// Serializes shared variable commits for one site session. Parsing and HTTP
/// remain concurrent, and each operation reads a consistent starting snapshot.
final class SiteVariableStore {
  SiteVariableStore(this.environment);

  final EnvironmentStore environment;
  Map<String, Object?> _scope = const {};
  Future<void> _tail = Future<void>.value();

  Map<String, Object?> get current => {...environment.current, ..._scope};

  Future<({Map<String, Object?> global, Map<String, Object?> scope})>
  snapshot() async {
    final read = _tail.then(
      (_) async => (global: await environment.snapshot(), scope: _scope),
    );
    _tail = read.then<void>(
      (_) {},
      onError: (Object error, StackTrace trace) {},
    );
    return read;
  }

  Future<void> dispose() async {
    await _tail;
    _scope = const {};
  }

  Future<void> commit(EnvironmentPatch patch, CancellationScope cancellation) {
    final commit = _tail.then((_) async {
      cancellation.throwIfCancelled();
      if (patch.isEmpty) return;
      final keys = patch.keys;
      final nextScope = {..._scope}
        ..removeWhere((key, _) => keys.contains(key));
      nextScope.addAll(patch.scope);
      try {
        if (patch.global.isNotEmpty ||
            environment.current.keys.any(keys.contains)) {
          await environment.apply(patch.global, remove: keys);
        }
      } catch (error) {
        if (error is PersistenceException) rethrow;
        throw PersistenceException('Failed to persist site variables', error);
      }
      _scope = Map.unmodifiable(nextScope);
    });
    _tail = commit.catchError((_) {});
    return commit;
  }
}
