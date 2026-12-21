import 'dart:convert';

import 'package:catweb/src/rust/api/js_runtime.dart' as native;

import 'client.dart';

/// Settings are loaded before evaluating any site module.
class InstallationPreferences {
  InstallationPreferences(this.installation, String bundle, this.origin)
    : manifest = jsonDecode(
        const LineSplitter()
            .convert(bundle)
            .firstWhere((line) => line.startsWith('// bootstrap '))
            .substring(13),
      );
  final native.InstallationSession installation;
  final String origin;
  final RecordData manifest;
  RecordData get schema => manifest['settings'];
  bool valid(RecordData s, dynamic v) {
    bool option(dynamic x) => s['options'].any((o) => o['value'] == x);
    bool numeric(dynamic x) =>
        x is num &&
        x.isFinite &&
        x >= (s['min'] ?? double.negativeInfinity) &&
        x <= (s['max'] ?? double.infinity);
    return switch (s['type']) {
      'switch' => v is bool,
      'text' => v is String,
      'number' => numeric(v),
      'range' =>
        v is List && v.length == 2 && v.every(numeric) && v.first <= v.last,
      'multi' => v is List && v.every(option),
      'select' => option(v),
      _ => false,
    };
  }

  Future<RecordData> read({bool display = false}) async {
    final values = jsonDecode(
      await native.installationPreferences(
        installation: installation,
        display: display,
      ),
    ) as RecordData;
    if (display) return values;
    return {
      for (final e in schema.entries)
        e.key: valid(e.value, values[e.key])
            ? values[e.key]
            : e.value['default'],
    };
  }

  Future<void> save(RecordData values) async {
    if (schema.length != values.length ||
        schema.entries.any((e) => !valid(e.value, values[e.key]))) {
      throw const FormatException('无效的站点设置');
    }
    await native.installationPreferences(
      installation: installation,
      display: false,
      value: jsonEncode(values),
    );
  }

  Future<bool> get loggedIn async {
    final names = manifest['login']?['cookies'] as List?;
    return names != null &&
        names.isNotEmpty &&
        await native.installationLogin(
          installation: installation,
          url: '$origin/',
          names: names.cast<String>(),
        );
  }
}
