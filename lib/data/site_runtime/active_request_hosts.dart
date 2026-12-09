import 'runtime_contracts.dart';

/// 把用户输入的域名或 URL 规范成小写主机名。无法识别时返回 null。
String? normalizeActiveDomain(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return null;

  if (value.contains('://') || value.startsWith('//')) {
    final parsed = Uri.tryParse(
      value.startsWith('//') ? 'https:$value' : value,
    );
    if (parsed == null ||
        (parsed.scheme != 'http' && parsed.scheme != 'https') ||
        parsed.host.isEmpty) {
      return null;
    }
    return _host(parsed.host);
  }

  final hasPort = RegExp(r'^[^/:\s]+:\d+$').hasMatch(value);
  if (value.contains('/') || hasPort) {
    final parsed = Uri.tryParse('https://$value');
    if (parsed == null || parsed.host.isEmpty) return null;
    return _host(parsed.host);
  }

  return _host(value);
}

/// 安全模式下页面请求和 `$fetch` 允许的主机。始终包含 [baseUri] 的主机。
Set<String> activeRequestHosts({
  required Uri baseUri,
  required Iterable<String> extraDomains,
}) {
  final hosts = <String>{};
  final base = normalizeActiveDomain(baseUri.host);
  if (base != null) hosts.add(base);
  for (final extra in extraDomains) {
    final host = normalizeActiveDomain(extra);
    if (host != null) hosts.add(host);
  }
  return hosts;
}

/// 传给 `$fetch` 的主机列表。空字符串表示不限制。
String activeRequestAllowList({
  required Uri baseUri,
  required Iterable<String> extraDomains,
}) {
  return activeRequestHosts(
    baseUri: baseUri,
    extraDomains: extraDomains,
  ).join('\n');
}

void ensureActiveRequestHost(Uri uri, Set<String> allowedHosts) {
  final host = normalizeActiveDomain(uri.host);
  if (host == null || !allowedHosts.contains(host)) {
    throw SiteRuntimeException('Host is not allowed: ${uri.host}');
  }
}

String? _host(String host) {
  var value = host.trim().toLowerCase();
  if (value.startsWith('[') && value.endsWith(']') && value.length > 2) {
    value = value.substring(1, value.length - 1);
  }
  while (value.startsWith('.')) {
    value = value.substring(1);
  }
  while (value.endsWith('.')) {
    value = value.substring(0, value.length - 1);
  }
  if (value.isEmpty ||
      value.contains('/') ||
      value.contains(' ') ||
      value.contains('*') ||
      value.contains('\\')) {
    return null;
  }
  return value;
}
