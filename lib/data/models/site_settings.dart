import 'dart:convert';

import 'package:catweb/data/controller/settings.dart';

/// 站点对全局设置的覆盖。字段为 null 时跟随全局。
class SiteSettings {
  const SiteSettings({
    this.imageMaskInDarkMode,
    this.concurrencyCount,
    this.preloadCount,
    this.readerDirection,
    this.protectCookie,
    this.autoUpdate = false,
    this.skippedUpdateVersion,
  });

  static const empty = SiteSettings();

  final bool? imageMaskInDarkMode;
  final int? concurrencyCount;
  final int? preloadCount;
  final ReaderDirection? readerDirection;
  final bool? protectCookie;
  final bool autoUpdate;
  final String? skippedUpdateVersion;

  SiteSettings withUpdates({bool? enabled, String? skip}) => SiteSettings(
    imageMaskInDarkMode: imageMaskInDarkMode,
    concurrencyCount: concurrencyCount,
    preloadCount: preloadCount,
    readerDirection: readerDirection,
    protectCookie: protectCookie,
    autoUpdate: enabled ?? autoUpdate,
    skippedUpdateVersion: skip ?? skippedUpdateVersion,
  );

  factory SiteSettings.parse(String source) {
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map) return empty;
      return SiteSettings(
        autoUpdate: decoded['autoUpdate'] == true,
        skippedUpdateVersion: switch (decoded['skippedUpdateVersion']) {
          String version => version,
          _ => null,
        },
        imageMaskInDarkMode: _bool(decoded[_imageMaskKey]),
        concurrencyCount: _int(decoded[_concurrencyKey]),
        preloadCount: _int(decoded[_preloadKey]),
        readerDirection: _direction(decoded[_directionKey]),
        protectCookie: _bool(decoded[_protectCookieKey]),
      );
    } catch (_) {
      return empty;
    }
  }

  String encode() {
    final json = <String, Object>{};
    if (imageMaskInDarkMode case final value?) json[_imageMaskKey] = value;
    if (concurrencyCount case final value?) json[_concurrencyKey] = value;
    if (preloadCount case final value?) json[_preloadKey] = value;
    if (readerDirection case final value?) json[_directionKey] = value.name;
    if (protectCookie case final value?) json[_protectCookieKey] = value;
    if (autoUpdate) json['autoUpdate'] = true;
    if (skippedUpdateVersion case final version?) {
      json['skippedUpdateVersion'] = version;
    }
    return jsonEncode(json);
  }

  bool imageMask(SettingService settings) =>
      imageMaskInDarkMode ?? settings.imageMaskInDarkMode.value;

  int concurrency(SettingService settings) =>
      concurrencyCount ?? settings.concurrencyCount.value;

  int preload(SettingService settings) =>
      preloadCount ?? settings.preloadCount.value;

  ReaderDirection direction(SettingService settings) =>
      readerDirection ?? settings.readerDirectory.value;

  bool cookieProtection(SettingService settings) =>
      protectCookie ?? settings.protectCookie.value;

  /// 导入规则时使用的站点设置。禁用安全模式只作为默认值，之后可以再打开。
  static String forImportedRule({required bool disableSafeMode}) {
    if (!disableSafeMode) return '{}';
    return const SiteSettings(protectCookie: false).encode();
  }

  @override
  bool operator ==(Object other) =>
      other is SiteSettings &&
      other.autoUpdate == autoUpdate &&
      other.skippedUpdateVersion == skippedUpdateVersion &&
      other.imageMaskInDarkMode == imageMaskInDarkMode &&
      other.concurrencyCount == concurrencyCount &&
      other.preloadCount == preloadCount &&
      other.readerDirection == readerDirection &&
      other.protectCookie == protectCookie;

  @override
  int get hashCode => Object.hash(
    autoUpdate,
    skippedUpdateVersion,
    imageMaskInDarkMode,
    concurrencyCount,
    preloadCount,
    readerDirection,
    protectCookie,
  );

  static const _imageMaskKey = 'imageMaskInDarkMode';
  static const _concurrencyKey = 'concurrencyCount';
  static const _preloadKey = 'preloadCount';
  static const _directionKey = 'readerDirection';
  static const _protectCookieKey = 'protectCookie';

  static bool? _bool(Object? value) => value is bool ? value : null;

  static int? _int(Object? value) => value is num ? value.toInt() : null;

  static ReaderDirection? _direction(Object? value) {
    if (value is! String) return null;
    for (final direction in ReaderDirection.values) {
      if (direction.name == value) return direction;
    }
    return null;
  }
}
