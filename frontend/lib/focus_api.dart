import 'dart:convert';
import 'dart:io';

class FocusApi {
  Future<dynamic> request(String base, String path, {Map<String, dynamic>? body}) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final uri = Uri.parse('$base$path');
      final req = body == null
          ? await client.getUrl(uri)
          : await client.postUrl(uri);
      req.headers.contentType = ContentType.json;
      if (body != null) req.write(jsonEncode(body));
      final response = await req.close().timeout(const Duration(seconds: 15));
      final text = await utf8.decoder.bind(response).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('HTTP ${response.statusCode}: $text');
      }
      return text.isEmpty ? null : jsonDecode(text);
    } finally {
      client.close(force: true);
    }
  }

  Future<Map<String, num>> balance(String base, int userId) async {
    final data = await request(base, '/users/$userId/balance') as Map<String, dynamic>;
    return {
      for (final key in ['total_minutes', 'available_seconds', 'money', 'skill_points'])
        key: data[key] as num,
    };
  }

  Future<void> saveSession(String base, int userId, int duration) async {
    await request(base, '/users/$userId/sessions', body: {'duration_seconds': duration});
  }

  Future<void> redeem(String base, int userId, bool skill) async {
    await request(base, '/users/$userId/redeem', body: {
      'kind': skill ? 'skill' : 'coin', 'quantity': 1,
    });
  }
}
