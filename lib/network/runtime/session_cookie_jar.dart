import 'package:cookie_jar/cookie_jar.dart';

/// Tracks authentication changes so active image tasks never cross accounts.
final class SessionCookieJar implements CookieJar {
  SessionCookieJar(this.delegate);
  final CookieJar delegate;
  int _revision = 0;

  int get revision => _revision;
  @override
  bool get ignoreExpires => delegate.ignoreExpires;
  @override
  Future<List<Cookie>> loadForRequest(Uri uri) => delegate.loadForRequest(uri);
  @override
  Future<void> saveFromResponse(Uri uri, List<Cookie> cookies) async {
    if (cookies.isEmpty) return;
    final before = (await delegate.loadForRequest(
      uri,
    )).map((c) => c.toString()).toList()..sort();
    await delegate.saveFromResponse(uri, cookies);
    final after = (await delegate.loadForRequest(
      uri,
    )).map((c) => c.toString()).toList()..sort();
    if (before.join('\n') != after.join('\n')) _revision++;
  }

  @override
  Future<void> delete(Uri uri, [bool withDomainSharedCookie = false]) async {
    await delegate.delete(uri, withDomainSharedCookie);
    _revision++;
  }

  @override
  Future<void> deleteAll() async {
    await delegate.deleteAll();
    _revision++;
  }
}
