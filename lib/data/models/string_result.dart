import 'package:catweb/src/rust/models/string_result.dart' as native;
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'string_result.freezed.dart';
part 'string_result.g.dart';

/// A translatable string field. Only display text may use the translation.
@freezed
sealed class StringResult with _$StringResult {
  const StringResult._();

  const factory StringResult({required String rawValue, String? translate}) =
      _StringResult;

  String raw() => rawValue;
  String display() =>
      translate?.trim().isNotEmpty == true ? translate! : rawValue;

  bool toBool() => switch (rawValue) {
    'true' || '1' => true,
    'false' || '0' => false,
    _ => throw FormatException('Invalid boolean', rawValue),
  };

  int toInt() {
    if (rawValue.trim() != rawValue ||
        !RegExp(r'^[+-]?[0-9]+$').hasMatch(rawValue)) {
      throw FormatException('Invalid integer', rawValue);
    }
    final number = BigInt.parse(rawValue);
    if (number < -(BigInt.one << 63) || number >= (BigInt.one << 63)) {
      throw FormatException('Integer exceeds i64', rawValue);
    }
    return number.toInt();
  }

  double toDouble() {
    if (rawValue.isEmpty ||
        rawValue.trim() != rawValue ||
        !RegExp(r'^[+-]?(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)(?:[eE][+-]?[0-9]+)?$')
            .hasMatch(rawValue)) {
      throw FormatException('Invalid number', rawValue);
    }
    final number = double.parse(rawValue);
    if (!number.isFinite) throw FormatException('Non-finite number', rawValue);
    return number;
  }

  factory StringResult.fromJson(Map<String, dynamic> json) =>
      _$StringResultFromJson(json);
}

/// Pure Dart accessors; no per-field FFI calls.
extension NativeStringResultValue on native.StringResult {
  StringResult toModel() =>
      StringResult(rawValue: rawValue, translate: translate);
  String raw() => rawValue;
  String display() =>
      translate?.trim().isNotEmpty == true ? translate! : rawValue;
  bool toBool() => toModel().toBool();
  int toInt() => toModel().toInt();
  double toDouble() => toModel().toDouble();
}
