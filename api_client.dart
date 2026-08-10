import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

/// Thin wrapper around api.php. Every call hits the live site — there is
/// no local cache — so content edited on the website shows up on the
/// next call (e.g. pull-to-refresh).
class ApiClient {
  String? token;

  Uri _uri(String action, [Map<String, String>? query]) {
    final params = {'action': action, ...?query};
    return Uri.parse(AppConfig.apiBaseUrl).replace(queryParameters: params);
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<Map<String, dynamic>> get(String action, [Map<String, String>? query]) async {
    final res = await http.get(_uri(action, query), headers: _headers).timeout(
          const Duration(seconds: 20),
        );
    return _parse(res);
  }

  Future<Map<String, dynamic>> post(String action, Map<String, dynamic> body) async {
    final res = await http
        .post(_uri(action), headers: _headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 20));
    return _parse(res);
  }

  Map<String, dynamic> _parse(http.Response res) {
    Map<String, dynamic> body;
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException('Unexpected response from server (${res.statusCode}).');
    }
    if (body['success'] != true) {
      throw ApiException(body['error']?.toString() ?? 'Something went wrong.');
    }
    return body['data'] as Map<String, dynamic>;
  }
}
