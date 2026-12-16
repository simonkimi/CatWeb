import 'dart:convert';
import 'dart:typed_data';

import 'package:catweb/data/site_runtime/site_compiler.dart';
import 'package:dio/dio.dart';

/// 扫码和 deeplink 下载规则时允许的最大正文。
const maxRuleImportBytes = 1024 * 1024;

const ruleTooLargeMessage = '规则超过 1MB';

/// 规则链接、下载或解析失败。
final class RuleImportException implements Exception {
  const RuleImportException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 把扫码或 deeplink 文本解析成可下载的 http(s) 地址。
///
/// `catweb://import?url=` 中的 `url` 需要百分号编码。
Uri resolveRuleImportLink(String raw) {
  final text = raw.trim();
  final uri = text.isEmpty ? null : Uri.tryParse(text);
  if (uri == null || !uri.hasScheme) {
    throw const RuleImportException('链接无效');
  }
  if (uri.scheme == 'catweb') {
    if (uri.host != 'import') {
      throw const RuleImportException('导入链接无效');
    }
    final target = uri.queryParameters['url']?.trim();
    if (target == null || target.isEmpty) {
      throw const RuleImportException('导入链接缺少 url');
    }
    final inner = Uri.tryParse(target);
    if (inner == null) throw const RuleImportException('导入链接无效');
    ensureDownloadableRuleUri(inner);
    return inner;
  }
  ensureDownloadableRuleUri(uri);
  return uri;
}

/// 只接受不带账号密码的绝对 http(s) 地址。
void ensureDownloadableRuleUri(Uri uri) {
  if (uri.scheme != 'http' && uri.scheme != 'https') {
    throw const RuleImportException('只支持 http 或 https 链接');
  }
  if (uri.userInfo.isNotEmpty) {
    throw const RuleImportException('链接不能包含账号密码');
  }
  if (uri.host.isEmpty) {
    throw const RuleImportException('链接无效');
  }
}

/// 读取 [source]，超过 [maxBytes] 时立即失败，不返回已读内容。
Future<Uint8List> readAtMost(
  Stream<List<int>> source, {
  int maxBytes = maxRuleImportBytes,
}) async {
  final builder = BytesBuilder(copy: false);
  var total = 0;
  await for (final chunk in source) {
    total += chunk.length;
    if (total > maxBytes) {
      throw const RuleImportException(ruleTooLargeMessage);
    }
    if (chunk.isNotEmpty) builder.add(chunk);
  }
  return builder.takeBytes();
}

/// 解码规则或更新信息。超过 [maxRuleImportBytes] 的内容不会被解析。
Map<String, dynamic> decodeRuleDocument(List<int> bytes) {
  if (bytes.length > maxRuleImportBytes) {
    throw const RuleImportException(ruleTooLargeMessage);
  }
  final String text;
  try {
    text = utf8.decode(bytes);
  } on FormatException {
    throw const RuleImportException('规则不是 UTF-8 文本');
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    throw const RuleImportException('规则不是 JSON');
  }
  if (decoded is! Map) {
    throw const RuleImportException('规则 JSON 必须是对象');
  }
  return decoded.map<String, Object?>(
    (key, value) => MapEntry(key.toString(), value),
  );
}

CompiledSite compileRuleDocument(List<int> bytes) {
  final json = decodeRuleDocument(bytes);
  try {
    return const SiteCompiler().compileJson(json);
  } on SiteCompileException catch (error) {
    throw RuleImportException(error.errors.join('\n'));
  }
}

/// 不携带站点 Cookie 的规则文件下载器。
final class RuleDocumentClient {
  RuleDocumentClient({Dio? dio})
    : _dio = dio ?? _plainDio(),
      _ownsClient = dio == null;

  static Dio _plainDio() {
    return Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
        followRedirects: true,
        maxRedirects: 5,
        responseType: ResponseType.stream,
        validateStatus: (status) =>
            status != null && status >= 200 && status < 300,
      ),
    );
  }

  final Dio _dio;
  final bool _ownsClient;

  void close() {
    if (_ownsClient) _dio.close(force: true);
  }

  /// 下载 [link] 指向的规则。会先解开 `catweb://import?url=`。
  Future<Uint8List> downloadLink(String link) async {
    return download(resolveRuleImportLink(link));
  }

  Future<Uint8List> download(Uri uri) async {
    ensureDownloadableRuleUri(uri);
    final cancelToken = CancelToken();
    final Response<ResponseBody> response;
    try {
      response = await _dio.getUri<ResponseBody>(
        uri,
        cancelToken: cancelToken,
        options: Options(responseType: ResponseType.stream),
      );
    } on DioException catch (error) {
      throw RuleImportException(_downloadMessage(error));
    }
    var body = response.data?.stream;
    try {
      ensureDownloadableRuleUri(response.realUri);
      final declared = _contentLength(response.headers);
      if (declared != null && declared > maxRuleImportBytes) {
        await _stop(body);
        body = null;
        throw const RuleImportException(ruleTooLargeMessage);
      }
      if (body == null) throw const RuleImportException('规则内容为空');
      final stream = body;
      body = null;
      return await readAtMost(stream);
    } on RuleImportException {
      await _stop(body);
      if (!cancelToken.isCancelled) cancelToken.cancel();
      rethrow;
    }
  }

  static int? _contentLength(Headers headers) {
    final raw = headers.value(Headers.contentLengthHeader);
    if (raw == null || raw.isEmpty) return null;
    return int.tryParse(raw);
  }

  static Future<void> _stop(Stream<Uint8List>? body) async {
    if (body == null) return;
    final subscription = body.listen((_) {}, onError: (_, _) {});
    await subscription.cancel();
  }

  static String _downloadMessage(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => '下载超时',
      DioExceptionType.badResponse =>
        error.response?.statusCode == null
            ? '下载失败'
            : '下载失败（${error.response?.statusCode}）',
      DioExceptionType.cancel => '下载已取消',
      _ => '无法下载规则',
    };
  }
}
