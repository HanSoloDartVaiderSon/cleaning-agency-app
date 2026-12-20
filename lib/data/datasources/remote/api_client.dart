import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../core/config/app_config.dart';
import '../local/auth_storage.dart';

/// Единая точка доступа к REST API.
///
/// Добавляет заголовок `Authorization: Bearer <token>`, базовый URL,
/// таймауты и общую обработку ошибок.
class ApiClient {
  final String baseUrl;
  final http.Client _client;
  final AuthStorage _authStorage;

  ApiClient({required this.baseUrl})
      : _client = http.Client(),
        _authStorage = AuthStorage();

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool auth = false,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (auth) {
      final token = await _authStorage.readToken();
      if (token == null || token.isEmpty) {
        throw ApiException(401, 'Не авторизованы');
      }
      headers['Authorization'] = 'Bearer $token';
    }

    http.Response response;
    try {
      if (method == 'GET') {
        response = await _client
            .get(uri, headers: headers)
            .timeout(const Duration(seconds: AppConfig.apiTimeoutSeconds));
      } else if (method == 'POST') {
        response = await _client
            .post(uri, headers: headers, body: jsonEncode(body ?? {}))
            .timeout(const Duration(seconds: AppConfig.apiTimeoutSeconds));
      } else if (method == 'PATCH') {
        response = await _client
            .patch(uri, headers: headers, body: jsonEncode(body ?? {}))
            .timeout(const Duration(seconds: AppConfig.apiTimeoutSeconds));
      } else if (method == 'DELETE') {
        response = await _client
            .delete(uri, headers: headers)
            .timeout(const Duration(seconds: AppConfig.apiTimeoutSeconds));
      } else {
        throw ApiException(500, 'Неподдерживаемый метод');
      }
    } on TimeoutException {
      throw ApiException(408, 'Таймаут запроса');
    } on SocketException {
      throw ApiException(
        0,
        'Нет соединения с сервером. Проверьте, что бэкенд запущен и URL корректен (${AppConfig.apiBaseUrl}).',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    }

    throw ApiException(
      response.statusCode,
      _extractError(response),
    );
  }

  String _extractError(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map && decoded['message'] != null) {
        final message = decoded['message'];
        if (message is List) return message.join(', ');
        return message.toString();
      }
      return decoded.toString();
    } catch (_) {
      return 'Ошибка сервера (${response.statusCode})';
    }
  }

  Future<Map<String, dynamic>> get(String path, {bool auth = false}) =>
      _request('GET', path, auth: auth);

  Future<Map<String, dynamic>> post(String path,
          {Map<String, dynamic>? body, bool auth = false}) =>
      _request('POST', path, body: body, auth: auth);

  Future<Map<String, dynamic>> patch(String path,
          {Map<String, dynamic>? body, bool auth = false}) =>
      _request('PATCH', path, body: body, auth: auth);

  Future<Map<String, dynamic>> delete(String path, {bool auth = false}) =>
      _request('DELETE', path, auth: auth);
}

/// Ошибка API с HTTP-статусом и понятным сообщением.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}