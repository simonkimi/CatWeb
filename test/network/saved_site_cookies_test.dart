import 'dart:async';
import 'dart:convert';

import 'package:catweb/data/database/cookie_jar_storage.dart';
import 'package:catweb/data/database/database.dart';
import 'package:catweb/utils/netscape_cookies.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  test(
    'watches saved cookies by site and preserves other paths on import',
    () async {
      final database = AppDataBase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final siteA = CookieJarStorage('site-a', database.cookieJarDao);
      final siteB = CookieJarStorage('site-b', database.cookieJarDao);
      final host = Uri.https('example.test');
      await PersistCookieJar(storage: siteA).saveFromResponse(host, [
        Cookie('host', 'old')..path = '/',
        Cookie('host', 'other-path')..path = '/account',
        Cookie('retained', 'value')..path = '/settings',
      ]);
      await PersistCookieJar(storage: siteB)
          .saveFromResponse(host, [Cookie('host', 'site-b')..path = '/']);
      final expired = SerializableCookie(Cookie('expired', 'old')..maxAge = 1)
        ..createTimeStamp = 0;
      await siteA.write(
        'old.example.test',
        jsonEncode({
          '/': {'expired': expired.toJson()},
        }),
      );
      await siteA.write('broken.example.test', 'invalid json');

      final updates = StreamIterator(siteA.watchCookies());
      addTearDown(updates.cancel);
      expect(await updates.moveNext(), isTrue);
      expect(updates.current, hasLength(3));
      expect(updates.current.first.value, 'old');
      final changed = updates.moveNext();
      expect(
        await saveNetscapeCookies(PersistCookieJar(storage: siteA), '''
example.test	FALSE	/	TRUE	0	host	new
.example.test	TRUE	/shared	TRUE	0	shared	domain-value
login.example.test	FALSE	/	TRUE	0	login	other-host
'''),
        3,
      );
      expect(await changed, isTrue);
      expect(await siteA.watchCookies().first, [
        (
          domain: 'example.test',
          path: '/',
          name: 'host',
          value: 'new',
          hostOnly: true,
        ),
        (
          domain: 'example.test',
          path: '/account',
          name: 'host',
          value: 'other-path',
          hostOnly: true,
        ),
        (
          domain: 'example.test',
          path: '/settings',
          name: 'retained',
          value: 'value',
          hostOnly: true,
        ),
        (
          domain: 'example.test',
          path: '/shared',
          name: 'shared',
          value: 'domain-value',
          hostOnly: false,
        ),
        (
          domain: 'login.example.test',
          path: '/',
          name: 'login',
          value: 'other-host',
          hostOnly: true,
        ),
      ]);
      final stored = await siteA.readCookies();
      expect(
        stored
            .firstWhere(
              (cookie) => cookie.name == 'host' && cookie.path == '/',
            )
            .secure,
        isTrue,
      );
      expect(
        stored.firstWhere((cookie) => cookie.name == 'retained').secure,
        isFalse,
      );
      expect((await siteB.watchCookies().first).single.value, 'site-b');
      final reopened = PersistCookieJar(storage: siteA);
      expect(
        (await reopened.loadForRequest(host.replace(path: '/account')))
            .map((cookie) => cookie.value),
        ['other-path', 'new'],
      );
    },
  );
}
