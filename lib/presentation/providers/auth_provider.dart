import 'package:flutter/foundation.dart';

import '../../domain/models/user.dart';
import '../../data/repositories/auth_repository.dart';

/// Состояние авторизации и текущий пользователь.
class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  AuthProvider(this._repository);

  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<void> restore() async {
    _user = await _repository.restoreSession();
    notifyListeners();
  }

  Future<bool> login(String login, String password) async {
    return _run(() => _repository.login(login: login, password: password));
  }

  Future<bool> register(
      String name, String login, String email, int age, String password) async {
    return _run(() => _repository.register(
        name: name,
        login: login,
        email: email,
        age: age,
        password: password));
  }

  Future<void> logout() async {
    await _repository.logout();
    _user = null;
    notifyListeners();
  }

  Future<bool> _run(Future<User> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await action();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('ApiException: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}