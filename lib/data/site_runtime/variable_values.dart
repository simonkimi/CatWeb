import 'json_values.dart';

/// Canonical keys are shared by templates, contexts, stores, and the Rust bridge.
Map<String, Object?> normalizeVariables(Map<String, Object?> values) =>
    freezeScalarMap({
      for (final entry in values.entries) entry.key.toLowerCase(): entry.value,
    });

bool isStoredVariableKey(String key) =>
    RegExp(r'^(js|extra):[a-zA-Z_][\w.-]*$').hasMatch(key);

Map<String, Object?> normalizeEnvironment(Map<String, Object?> values) {
  final normalized = normalizeVariables(values);
  for (final key in normalized.keys) {
    if (!isStoredVariableKey(key)) {
      throw ArgumentError.value(key, 'key', 'Expected js:key or extra:key');
    }
  }
  return normalized;
}

/// A missing key and a stored null must remain distinguishable during lookup.
({bool exists, Object? value}) readVariable(
  String address, {
  Map<String, Object?> defaults = const {},
  Map<String, Object?> environment = const {},
  Map<String, Object?> parent = const {},
}) {
  final normalized = address.toLowerCase();
  final separator = normalized.indexOf(':');
  final namespace = separator < 0
      ? 'default'
      : normalized.substring(0, separator);
  final key = separator < 0 ? normalized : normalized.substring(separator + 1);
  switch (namespace) {
    case 'auto':
      for (final candidate in ['js', 'extra', 'default', 'parent']) {
        final result = readVariable(
          '$candidate:$key',
          defaults: defaults,
          environment: environment,
          parent: parent,
        );
        if (result.exists && result.value != null && result.value != '') {
          return result;
        }
      }
      return (exists: false, value: null);
    case 'parent':
      Object? value = parent;
      for (final part in key.split('.')) {
        if (value is! Map<String, Object?>) return (exists: false, value: null);
        final found = _readKey(value, part);
        if (!found.exists) return found;
        value = found.value;
      }
      return (exists: true, value: value);
    case 'default':
      return _readKey(defaults, key);
    case 'js' || 'extra':
      return _readKey(environment, '$namespace:$key');
    default:
      throw ArgumentError.value(namespace, 'namespace', 'Unknown namespace');
  }
}

({bool exists, Object? value}) _readKey(
  Map<String, Object?> values,
  String key,
) {
  var exists = false;
  Object? value;
  for (final entry in values.entries) {
    if (entry.key.toLowerCase() == key) {
      exists = true;
      value = entry.value;
    }
  }
  return (exists: exists, value: value);
}
