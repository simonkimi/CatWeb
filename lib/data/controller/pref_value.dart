import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefValue<T> extends ValueNotifier<T> {
  PrefValue._({
    required this._prefs,
    required this._key,
    required T Function(SharedPreferences prefs, String key) read,
    required this._write,
    required T defaultValue,
  }) : super(_readOrDefault(read, _prefs, _key, defaultValue)) {
    addListener(_persist);
  }

  static T _readOrDefault<T>(
    T Function(SharedPreferences prefs, String key) read,
    SharedPreferences prefs,
    String key,
    T defaultValue,
  ) {
    try {
      return read(prefs, key);
    } catch (_) {
      return defaultValue;
    }
  }

  static PrefValue<int> integer({
    required SharedPreferences prefs,
    required String key,
    required int defaultValue,
  }) {
    return PrefValue<int>._(
      prefs: prefs,
      key: key,
      defaultValue: defaultValue,
      read: (prefs, key) => prefs.getInt(key) ?? defaultValue,
      write: (prefs, key, value) => prefs.setInt(key, value),
    );
  }

  static PrefValue<String> string({
    required SharedPreferences prefs,
    required String key,
    String defaultValue = '',
  }) => PrefValue<String>._(
    prefs: prefs,
    key: key,
    defaultValue: defaultValue,
    read: (prefs, key) => prefs.getString(key) ?? defaultValue,
    write: (prefs, key, value) => prefs.setString(key, value),
  );

  static PrefValue<bool> boolean({
    required SharedPreferences prefs,
    required String key,
    required bool defaultValue,
  }) {
    return PrefValue<bool>._(
      prefs: prefs,
      key: key,
      defaultValue: defaultValue,
      read: (prefs, key) => prefs.getBool(key) ?? defaultValue,
      write: (prefs, key, value) => prefs.setBool(key, value),
    );
  }

  static PrefValue<E> enumByName<E extends Enum>({
    required SharedPreferences prefs,
    required String key,
    required List<E> values,
    required E defaultValue,
  }) {
    return PrefValue<E>._(
      prefs: prefs,
      key: key,
      defaultValue: defaultValue,
      read: (prefs, key) =>
          values.asNameMap()[prefs.getString(key)] ?? defaultValue,
      write: (prefs, key, value) => prefs.setString(key, value.name),
    );
  }

  final SharedPreferences _prefs;
  final String _key;
  final Future<bool> Function(SharedPreferences prefs, String key, T value)
  _write;

  void _persist() => unawaited(_write(_prefs, _key, value));

  /// Used before releasing an old OS grant: do not commit the replacement
  /// credential in memory unless durable storage has accepted it.
  Future<void> setAndPersist(T next) async {
    if (!await _write(_prefs, _key, next)) {
      throw StateError('Could not persist preference $_key');
    }
    removeListener(_persist);
    try {
      value = next;
    } finally {
      addListener(_persist);
    }
  }

  @override
  void dispose() {
    removeListener(_persist);
    super.dispose();
  }
}
