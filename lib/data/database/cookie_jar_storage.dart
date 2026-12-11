import 'dart:convert';
import 'dart:io' show HttpException;

import 'package:catweb/data/database/daos/cookie_jar_dao.dart';
import 'package:catweb/data/database/database.dart';
import 'package:cookie_jar/cookie_jar.dart';

typedef SavedSiteCookie = ({
  String domain,
  String path,
  String name,
  String value,
  bool hostOnly,
});

typedef StoredFetchCookie = ({
  String domain,
  String path,
  String name,
  String value,
  bool hostOnly,
  bool secure,
  bool expired,
});

class CookieJarStorage implements Storage {
  CookieJarStorage(this.uuid, this._cookieJarDao);

  final String uuid;
  final CookieJarDao _cookieJarDao;

  /// Reads persisted cookies without loading them into the request jar.
  Stream<List<SavedSiteCookie>> watchCookies() {
    return _cookieJarDao
        .watchForSite(uuid)
        .map(
          (rows) => _cookies(rows)
              .map(
                (cookie) => (
                  domain: cookie.domain,
                  path: cookie.path,
                  name: cookie.name,
                  value: cookie.value,
                  hostOnly: cookie.hostOnly,
                ),
              )
              .toList(growable: false),
        );
  }

  /// One snapshot of unexpired cookies, including the secure flag.
  Future<List<StoredFetchCookie>> readCookies() async {
    return _cookies(await _cookieJarDao.listForSite(uuid));
  }

  /// All persisted cookies for this site, including expired cookies.
  Future<List<StoredFetchCookie>> readAllCookies() async {
    return _cookies(
      await _cookieJarDao.listForSite(uuid),
      includeExpired: true,
    );
  }

  List<StoredFetchCookie> _cookies(
    List<CookieJarTableData> rows, {
    bool includeExpired = false,
  }) {
    final cookies = <StoredFetchCookie>[];
    // PersistCookieJar stores host-only cookies by host and shared cookies
    // as a domain map. The index is metadata, not a cookie.
    for (final row in rows) {
      if (row.key == '.index') continue;
      final data = _decodeCookieMap(row.value);
      if (row.key == '.domains') {
        for (final entry in data.entries) {
          cookies.addAll(
            _readCookies(
              entry.key,
              entry.value,
              hostOnly: false,
              includeExpired: includeExpired,
            ),
          );
        }
      } else {
        cookies.addAll(
          _readCookies(
            row.key,
            data,
            hostOnly: true,
            includeExpired: includeExpired,
          ),
        );
      }
    }
    cookies.sort((a, b) {
      final domain = a.domain.compareTo(b.domain);
      if (domain != 0) return domain;
      final path = a.path.compareTo(b.path);
      if (path != 0) return path;
      return a.name.compareTo(b.name);
    });
    return cookies;
  }

  Map<String, Object?> _decodeCookieMap(String value) {
    try {
      final data = jsonDecode(value);
      if (data is Map<String, Object?>) return data;
    } on FormatException {
      // A damaged row should not hide other stored cookies.
    }
    return const {};
  }

  Iterable<StoredFetchCookie> _readCookies(
    String domain,
    Object? paths, {
    required bool hostOnly,
    required bool includeExpired,
  }) sync* {
    if (paths is! Map<String, Object?>) return;
    for (final path in paths.entries) {
      final entries = path.value;
      if (entries is! Map<String, Object?>) continue;
      for (final value in entries.values.whereType<String>()) {
        // SerializableCookie expects a creation timestamp after this marker.
        if (!value.contains(';_crt=')) continue;
        try {
          final saved = SerializableCookie.fromJson(value);
          final expired = saved.isExpired();
          if (expired && !includeExpired) continue;
          yield (
            domain: domain,
            path: path.key,
            name: saved.cookie.name,
            value: saved.cookie.value,
            hostOnly: hostOnly,
            secure: saved.cookie.secure,
            expired: expired,
          );
        } on FormatException {
          // Continue showing the other cookies in the same row.
        } on HttpException {
          // Cookie.fromSetCookieValue rejects malformed cookie headers.
        }
      }
    }
  }

  @override
  Future<void> delete(String key) => _cookieJarDao.remove(uuid, key);

  @override
  Future<void> deleteAll(List<String> keys) => _cookieJarDao.deleteAll(uuid);

  @override
  Future<void> init(bool persistSession, bool ignoreExpires) async {}

  @override
  Future<String?> read(String key) async {
    return (await _cookieJarDao.read(uuid, key))?.value;
  }

  @override
  Future<void> write(String key, String value) =>
      _cookieJarDao.write(uuid, key, value);
}
