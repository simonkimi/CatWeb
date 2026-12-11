import 'dart:async';

import 'variable_values.dart';
import 'runtime_contracts.dart';

final class PersistentEnvironmentStore implements EnvironmentStore {
  PersistentEnvironmentStore({
    required Map<String, Object?> initial,
    required this.persist,
  }) : _values = Map<String, Object?>.of(normalizeEnvironment(initial));

  final Future<void> Function(Map<String, Object?> values) persist;
  Map<String, Object?> _values;
  Future<void> _tail = Future<void>.value();

  @override
  Map<String, Object?> get current =>
      Map<String, Object?>.unmodifiable(_values);

  @override
  Future<Map<String, Object?>> snapshot() async {
    await _tail;
    return Map<String, Object?>.unmodifiable(_values);
  }

  @override
  Future<void> apply(
    Map<String, Object?> patch, {
    Set<String> remove = const {},
  }) {
    final frozen = normalizeEnvironment(patch);
    final commit = _tail.then((_) async {
      final next = <String, Object?>{..._values}
        ..removeWhere((key, _) => remove.contains(key));
      next.addAll(frozen);
      await persist(next);
      _values = next;
    });
    _tail = commit.catchError((_) {});
    return commit;
  }
}
