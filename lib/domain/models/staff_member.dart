/// Сотрудник клинингового агентства (клинер/уборщик).
class StaffMember {
  final String id;
  final String name;
  final String phone;
  final String role;
  final bool isAvailable;
  final double rating;

  const StaffMember({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.isAvailable,
    required this.rating,
  });

  factory StaffMember.fromJson(Map<String, dynamic> json) {
    return StaffMember(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: json['role']?.toString() ?? 'Клинер',
      isAvailable: json['isAvailable'] == true,
      rating: (json['rating'] is num) ? (json['rating'] as num).toDouble() : 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'role': role,
        'isAvailable': isAvailable,
        'rating': rating,
      };
}