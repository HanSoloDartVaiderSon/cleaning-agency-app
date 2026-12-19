/// Пользователь системы авторизации (соответствует бэкенду AlexWebBackend).
class User {
  final String id;
  final String name;
  final String login;
  final String email;
  final int age;
  final String description;
  final String role;

  const User({
    required this.id,
    required this.name,
    required this.login,
    required this.email,
    required this.age,
    required this.description,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      login: json['login']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      age: (json['age'] is num) ? (json['age'] as num).toInt() : 0,
      description: json['description']?.toString() ?? '',
      role: json['role']?.toString() ?? 'REGULAR',
    );
  }
}