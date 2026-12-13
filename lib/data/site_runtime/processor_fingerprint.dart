import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'site_definition.dart';

/// Stable identity for JSON data, independent of map insertion order.
String processorFingerprint(Object? value) {
  Object? canonicalize(Object? value) {
    if (value is Map) {
      final keys = value.keys.map((key) => key.toString()).toList()..sort();
      return {for (final key in keys) key: canonicalize(value[key])};
    }
    if (value is Iterable) return value.map(canonicalize).toList();
    return value;
  }

  return sha256
      .convert(utf8.encode(jsonEncode(canonicalize(value))))
      .toString();
}

String processorConfigurationFingerprint(SiteOptions options) =>
    processorFingerprint({
      'request': options.requestProcessor.toJson(),
      'response': options.responseProcessor.toJson(),
    });
