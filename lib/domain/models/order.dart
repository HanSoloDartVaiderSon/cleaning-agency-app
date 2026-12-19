/// Заказ на уборку в клининговом агентстве.
class Order {
  final String id;
  final String clientId;
  final String clientName;
  final String? staffId;
  final String staffName;
  final String serviceType;
  final String address;
  final String status;
  final double price;
  final String scheduledAt;
  final String createdAt;

  const Order({
    required this.id,
    required this.clientId,
    required this.clientName,
    this.staffId,
    required this.staffName,
    required this.serviceType,
    required this.address,
    required this.status,
    required this.price,
    required this.scheduledAt,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id']?.toString() ?? '',
      clientId: json['clientId']?.toString() ?? '',
      clientName: json['clientName']?.toString() ?? '—',
      staffId: json['staffId']?.toString(),
      staffName: json['staffName']?.toString() ?? 'Не назначен',
      serviceType: json['serviceType']?.toString() ?? 'Стандартная уборка',
      address: json['address']?.toString() ?? '',
      status: json['status']?.toString() ?? 'NEW',
      price: (json['price'] is num) ? (json['price'] as num).toDouble() : 0,
      scheduledAt: json['scheduledAt']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }
}