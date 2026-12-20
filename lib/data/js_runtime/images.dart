import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/loading/resource_loader.dart';
import 'package:catweb/data/media/image_repository.dart';
import 'package:catweb/src/rust/api/js_runtime.dart' as native;
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

typedef ImageDataMap = Map<String, dynamic>;

/// Only the native transport sees the authorized headers. No legacy interceptors.
class InstallationImages
    implements ResourceSource<ImageResourceKey, Uint8List> {
  InstallationImages(
    this.installation,
    String uuid,
    Directory root, {
    HttpClient Function()? client,
  }) : directory = Directory('${root.path}/$uuid/images') {
    if (client != null) {
      dio.httpClientAdapter = IOHttpClientAdapter(createHttpClient: client);
    }
    repository = ImageRepository.local(uuid, this);
  }
  final native.InstallationSession installation;
  final Directory directory;
  final dio = Dio(
    BaseOptions(
      followRedirects: false,
      validateStatus: (s) => s != null,
      responseType: ResponseType.bytes,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );
  late final ImageRepository repository;
  final defaults = <String, dynamic>{};
  final records = <ImageDataMap>[];
  final _definitions = <String, ImageDataMap>{};
  final _loading = <String, Future<Uint8List>>{};
  final _zone = Zone.current;
  String identity(ImageDataMap image) =>
      jsonEncode(image['cacheKey'] ?? image['url']);
  File file(String key) =>
      File('${directory.path}/${sha256.convert(utf8.encode(key))}');
  Future<Uint8List> read(ImageDataMap image, {bool refresh = false}) {
    final key = identity(image);
    return _loading.putIfAbsent(
      key,
      () => _zone.run(() async {
        _definitions[key] = image;
        try {
          if (refresh && await file(key).exists()) await file(key).delete();
          final handle = repository.acquire(
            ImageResourceDescriptor(uri: null, cacheIdentity: key),
          );
          try {
            return await handle.result;
          } finally {
            await handle.release();
          }
        } finally {
          _loading.remove(key);
          _definitions.remove(key);
        }
      }),
    );
  }

  Future<ImageDataMap?> step(ImageDataMap data) async => jsonDecode(
    await native.imageStep(
      installation: installation,
      request: jsonEncode(data),
    ),
  ) as ImageDataMap?;
  @override
  Future<ResourceLoadResult<Uint8List>> load(
    ImageResourceKey key,
    CancellationScope cancellation,
    void Function(ResourceProgress) onProgress,
  ) async {
    final image = _definitions[key.cacheIdentity]!;
    final headers = <String, dynamic>{};
    for (final group in [defaults, image['headers'] as ImageDataMap? ?? {}]) {
      for (final e in group.entries) {
        headers[e.key.toLowerCase()] = e.value;
      }
    }
    final dest = file(key.cacheIdentity);
    final token = CancelToken();
    final unsubscribe = cancellation.onCancel(token.cancel);
    ImageDataMap? hop = await step({'url': image['url'], 'headers': headers});
    ResourceLoadResult<Uint8List> result(Uint8List data, bool cached) {
      records.add({
        'type': 'imageBytes',
        'url': image['url'],
        'source': cached ? 'disk' : 'dio',
        'bytes': data.length,
        'sha256': sha256.convert(data).toString(),
      });
      return ResourceLoadResult(data, fromCache: cached);
    }

    try {
      if (await dest.exists()) return result(await dest.readAsBytes(), true);
      while (hop != null) {
        cancellation.throwIfCancelled();
        final url = hop['url'] as String;
        final task = hop['task'];
        records.add({'type': 'imageSend', 'url': url, 'task': task});
        Response<List<int>> response;
        try {
          response = await dio.get<List<int>>(
            url,
            options: Options(headers: hop['headers'] as ImageDataMap),
            cancelToken: token,
          );
        } on DioException catch (e) {
          if (e.error is HandshakeException ||
              ![
                DioExceptionType.connectionError,
                DioExceptionType.connectionTimeout,
                DioExceptionType.receiveTimeout,
                DioExceptionType.sendTimeout,
              ].contains(e.type)) {
            rethrow;
          }
          hop = await step({'task': task, 'status': 0});
          if (hop == null) rethrow;
          continue;
        }
        final status = response.statusCode!;
        hop = await step({
          'task': task,
          'status': status,
          'cookies': response.headers['set-cookie'] ?? [],
          'location': response.headers.value('location'),
        });
        if (hop != null) continue;
        if (status < 200 || status >= 300) {
          throw HttpException('image HTTP $status');
        }
        final data = Uint8List.fromList(response.data!);
        cancellation.throwIfCancelled();
        await directory.create(recursive: true);
        final temp = File('${dest.path}.$task.tmp');
        await temp.writeAsBytes(data);
        await temp.rename(dest.path);
        return result(data, false);
      }
      throw StateError('invalid image task');
    } finally {
      unsubscribe();
      if (hop != null) {
        await step({'task': hop['task'], 'cancel': true})
            .catchError((_) => null);
      }
    }
  }

  Future<void> close() async {
    await repository.dispose();
    dio.close(force: true);
  }
}
