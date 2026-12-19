/// Конфигурация приложения.
///
/// Flutter не читает переменные окружения из `.env`-файла нативно.
/// Поэтому базовый URL API задаётся здесь и (для справки) продублирован
/// в шаблоне `.env.example`.
class AppConfig {
  AppConfig._();

  /// Базовый URL REST API (NestJS backend).
  ///
  /// - Эмулятор Android: http://10.0.2.2:4000
  /// - Физический Android-телефон: http://<IP-компьютера>:4000
  /// - Web / iOS-симулятор: http://localhost:4000
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:4000',
  );

  /// Таймаут запросов в секундах.
  static const int apiTimeoutSeconds = 20;
}