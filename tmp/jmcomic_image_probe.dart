// Run from the CatWeb root on macOS after building the Rust library:
// flutter test --no-pub --dart-define=CATWEB_TEST_RUST_LIBRARY="$PWD/rust/target/debug/librust_lib_catweb.dylib" tmp/jmcomic_image_probe.dart --reporter expanded
// Live metadata only. No images, user credentials or persistent cookies.
import 'dart:convert';

import 'package:catweb/data/demo_sites/jmcomic_definition.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/models/ffi/result/result.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/site_runtime/site_executor.dart';
import 'package:catweb/network/runtime/site_dio_factory.dart';
import 'package:catweb/network/runtime/site_session.dart';
import 'package:catweb/src/rust/frb_generated.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

String kind(Object? v) {
  if (v == '') return 'empty';
  if (v is! String) return 'other';
  if (v.startsWith('//')) return 'protocol-relative';
  if (Uri.tryParse(v)?.hasScheme == true) return 'absolute';
  return v.contains('/') ? 'path' : 'filename';
}

Map<String, int> counts(Iterable values) {
  final totals = <String, int>{};
  for (final v in values) {
    totals.update(kind(v), (n) => n + 1, ifAbsent: () => 1);
  }
  return totals;
}

void main() {
  test('live JM image fields', () async {
    const library = String.fromEnvironment('CATWEB_TEST_RUST_LIBRARY');
    await RustLib.init(externalLibrary: ExternalLibrary.open(library));
    addTearDown(RustLib.dispose);
    final template = buildJmcomicDefinition('jm-live');
    const api = String.fromEnvironment('JM_API');
    final group = template.options.mirrorGroups.firstWhere(
      (g) => g.id == 'api',
    );
    if (api.isNotEmpty && !group.origins.contains('https://$api')) {
      throw ArgumentError('Unknown API mirror');
    }
    final rule = api.isEmpty
        ? template
        : template.copyWith(
            options: template.options.copyWith(
              mirrorGroups: [
                for (final g in template.options.mirrorGroups)
                  g == group ? g.copyWith(origins: ['https://$api']) : g,
              ],
            ),
          );
    final cache = CacheOptions(
      store: MemCacheStore(),
      policy: CachePolicy.noCache,
    );
    final clients = const SiteDioFactory().create(
      definition: rule,
      cookieJar: CookieJar(),
      documentCacheOptions: cache,
      imageCacheOptions: cache,
      siteId: rule.meta.id,
    );
    clients.document.options.connectTimeout = const Duration(seconds: 6);
    clients.document.options.receiveTimeout = const Duration(seconds: 10);
    clients.document.interceptors.add(
      InterceptorsWrapper(
        onResponse: (r, h) {
          print('${r.realUri}: HTTP ${r.statusCode}');
          h.next(r);
        },
        onError: (e, h) {
          print(
            '${e.requestOptions.uri.path}: ${e.type} ${e.message?.split('\n').first}',
          );
          h.next(e);
        },
      ),
    );
    final session = SiteSession(
      definition: rule,
      siteId: rule.meta.id,
      parser: const RustParserEngine(),
      environment: InMemoryEnvironmentStore(),
      documentDio: clients.document,
      imageDio: clients.image,
      documentCacheOptions: cache,
      imageCacheOptions: cache,
      imageConcurrency: 1,
      safeMode: true,
    );
    addTearDown(session.dispose);
    Future<ExecutionResult<T>> load<T>(String name, [String? id]) =>
        session.execute<T>(
          SiteOperation<T>(endpointId: 'jm-$name', inputs: {'idCode': ?id}),
          CancellationScope(),
        );

    final listing = await load<ListParserResult>('category');
    final records = (jsonDecode(listing.response.bodyText)['content'] as List)
        .cast<Map>();
    print(
      'list rows=${records.length} union keys=${records.expand((v) => v.keys).toSet()}',
    );
    print(
      'list image formats=${counts(records.map((e) => e["image"]))} sample=${jsonEncode(records.first["image"])}',
    );
    final ids = listing.data.items!
        .map((v) => v.idCode)
        .whereType<String>()
        .where((s) => RegExp(r'^[0-9]+$').hasMatch(s))
        .toSet()
        .take(3);
    var inspected = 0;
    for (final id in ids) {
      final item = listing.data.items!.firstWhere((v) => v.idCode == id);
      print('album=$id parsed preview=${item.previewImage?.url}');
      final album = await load<DetailParserResult>('album', id);
      final data = jsonDecode(album.response.bodyText) as Map;
      print(
        'album keys=${data.keys.toList()} parsed cover=${album.data.coverImage?.url}',
      );
      final images = data['images'];
      print(
        'list image=${jsonEncode(records.firstWhere((e) => e["id"].toString() == id)["image"])}',
      );
      print(
        'album images=${images is List ? [images.length, counts(images), images.take(3).toList()] : jsonEncode(images)}; series count=${(data["series"] as List?)?.length}',
      );
      final chapterId = album.data.groups.first.target!;
      final chapter = await load<DetailParserResult>('chapter', chapterId);
      final body = jsonDecode(chapter.response.bodyText) as Map;
      final files = body['images'] as List;
      print('chapter=$chapterId keys=${body.keys.toList()}');
      print(
        'images=${files.length} formats=${counts(files)} first=${jsonEncode(files.take(3).toList())}',
      );
      final parsed = chapter.data.previews!
          .map((v) => v.previewImage?.url)
          .toList();
      print('parsed first=${parsed.first} formats=${counts(parsed)}');
      expect(parsed.length, files.length);
      expect(parsed.first, startsWith(r'${mirror:cdn}/media/photos/'));
      print('selected origins=${session.mirrors.snapshot()}');
      inspected += files.length;
    }
    expect(inspected, greaterThan(0));
    print('inspected=$inspected');
    final settings = await session.documentDio.get<List<int>>(
      '${session.mirrors.snapshot()['api']}/setting',
      options: Options(responseType: ResponseType.bytes),
    );
    final config = jsonDecode(utf8.decode(settings.data!)) as Map;
    print('setting img_host=${config["img_host"]}');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
