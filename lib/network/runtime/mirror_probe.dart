import 'dart:async';
import 'dart:io';

/// Isolated from site cookies, processors, redirects and response caches.
final class MirrorProbe {
  final _clients = <HttpClient>{};

  Future<bool> check(Uri uri) async {
    final client = HttpClient();
    _clients.add(client);
    Future<int> request(String method) async {
      final request = await client.openUrl(method, uri);
      request.followRedirects = false;
      final response = await request.close();
      await response.listen(null).cancel();
      return response.statusCode;
    }

    Future<bool> run() async {
      var code = await request('HEAD');
      if (code == 405 || code == 501) code = await request('GET');
      return code >= 200 && code < 500;
    }

    try {
      return await run().timeout(const Duration(seconds: 3));
    } finally {
      _clients.remove(client);
      client.close(force: true);
    }
  }

  void close() {
    for (final client in _clients) {
      client.close(force: true);
    }
  }
}
