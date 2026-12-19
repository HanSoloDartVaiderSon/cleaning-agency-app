import 'dart:convert';

import '../../../domain/models/user.dart';
import '../datasources/local/auth_storage.dart';
import '../datasources/remote/api_client.dart';

/// Репозиторий авторизации, повторяет API бэкенда AlexWebBackend:
/// /auth/register, /auth/login, /auth/refresh, /auth/logout, /users/me.
class AuthRepository {
  final ApiClient _api;
  final AuthStorage _storage;

  AuthRepository(this._api, this._storage);

  /// Читает сохранённую сессию (для автологина).
  Future<User?> restoreSession() async {
    final token = await _storage.readToken();
    final userJson = await _storage.readUserJson();
    if (token == null || userJson == null) return null;
    return User.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
  }

  Future<User> register({
    required String name,
    required String login,
    required String email,
    required int age,
    required String password,
  }) async {
    final res = await _api.post('/auth/register', body: {
      'name': name,
      'login': login,
      'email': email,
      'age': age,
      'description': 'Клинер/Менеджер клинингового агентства',
      'password': password,
      'passwordRepeat': password,
    });
    await _persist(res);
    return User.fromJson(res['user'] as Map<String, dynamic>);
  }

  Future<User> login({
    required String login,
    required String password,
  }) async {
    final res = await _api.post('/auth/login', body: {
      'login': login,
      'password': password,
    });
    await _persist(res);
    return User.fromJson(_extractUser(res));
  }

  Future<User> me() async {
    final res = await _api.get('/users/me', auth: true);
    return User.fromJson(res);
  }

  Future<void> logout() async {
    try {
      await _api.post('/auth/logout', auth: true);
    } catch (_) {
      // Игнорируем сетевую ошибку при выходе — всё равно чистим локально.
    }
    await _storage.clear();
  }

  Future<void> _persist(Map<String, dynamic> res) async {
    final token = res['accessToken']?.toString();
    final user = res['user'] ?? _extractUser(res);
    if (token != null) {
      await _storage.saveSession(token, jsonEncode(user));
    }
  }

  Map<String, dynamic> _extractUser(Map<String, dynamic> res) {
    if (res['user'] is Map<String, dynamic>) {
      return res['user'] as Map<String, dynamic>;
    }
    return res;
  }
}