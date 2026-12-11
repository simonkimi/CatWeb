import 'dart:convert';

import 'package:catweb/data/database/cookie_jar_storage.dart';
import 'package:catweb/data/database/database.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDataBase database;
  late CookieJarStorage storage;

  setUp(() {
    database = AppDataBase.forTesting(NativeDatabase.memory());
    storage = CookieJarStorage('site-a', database.cookieJarDao);
  });
  tearDown(() => database.close());

  test(
    'all cookies includes expired and unmatched records but isolates sites',
    () async {
      String encode(String value, {bool expired = false}) => SerializableCookie(
        Cookie('session', value)
          ..path = '/'
          ..secure = true
          ..expires = DateTime.utc(expired ? 2000 : 2100),
      ).toJson();
      await storage.write(
        'example.com',
        jsonEncode({
          '/': {'session': encode('active')},
          '/private': {'session': encode('old', expired: true)},
        }),
      );
      await storage.write(
        '.domains',
        jsonEncode({
          '.other.test': {
            '/elsewhere': {'session': encode('other-domain')},
          },
        }),
      );
      await storage.write('.index', '["example.com"]');
      final other = CookieJarStorage('site-b', database.cookieJarDao);
      await other.write(
        'example.com',
        jsonEncode({
          '/': {'session': encode('other-site')},
        }),
      );

      final all = await storage.readAllCookies();
      expect(all, hasLength(3));
      expect(
        all.map((cookie) => cookie.value),
        containsAll(['active', 'old', 'other-domain']),
      );
      expect(all.map((cookie) => cookie.value), isNot(contains('other-site')));
      final old = all.singleWhere((cookie) => cookie.expired);
      expect(old.value, 'old');
      expect(old.path, '/private');
      expect(old.hostOnly, isTrue);
      expect(old.secure, isTrue);
      expect(
        all.singleWhere((cookie) => !cookie.hostOnly).domain,
        '.other.test',
      );
      expect(await storage.readCookies(), hasLength(2));
      expect(await storage.watchCookies().first, hasLength(2));
      expect((await other.readAllCookies()).single.value, 'other-site');
    },
  );

  test('empty and damaged storage does not hide valid cookies', () async {
    expect(await storage.readAllCookies(), isEmpty);
    await storage.write('broken.test', '{bad json');
    await storage.write('not-a-map.test', '[]');
    await storage.write(
      'example.com',
      jsonEncode({
        '/': {
          'broken': 'session=bad;_crt=not-a-timestamp',
          'badHeader': 'bad;_crt=1',
          'missingTimestamp': 'session=bad',
          'valid': SerializableCookie(Cookie('valid', 'yes')).toJson(),
        },
        '/broken': 'not-a-map',
      }),
    );
    expect((await storage.readAllCookies()).single.name, 'valid');
    expect((await storage.readCookies()).single.value, 'yes');
  });
}
