import 'package:shared_preferences/shared_preferences.dart';

/// Локальное хранилище access-токена и данных пользователя.
class AuthStorage {
  static const _kToken = 'access_token';
  static const _kUser = 'user_json';

  Future<String?> readToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kToken);
  }

  Future<String?> readUserJson() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUser);
  }

  Future<void> saveSession(String token, String userJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, token);
    await prefs.setString(_kUser, userJson);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kUser);
  }
}