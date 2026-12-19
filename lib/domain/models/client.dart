/// Клиент клинингового агентства.
class Client {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String address;
  final String? notes;
  final String createdAt;

  const Client({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.address,
    this.notes,
    required this.createdAt,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString(),
      address: json['address']?.toString() ?? '',
      notes: json['notes']?.toString(),
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        if (email != null) 'email': email,
        'address': address,
        if (notes != null) 'notes': notes,
      };
}