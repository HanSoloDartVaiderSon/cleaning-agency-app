import '../../../domain/models/order.dart';
import '../datasources/remote/api_client.dart';
import '../datasources/local/auth_storage.dart';

/// Репозиторий заказов на уборку.
class OrderRepository {
  final ApiClient _api;
  final AuthStorage _storage;

  OrderRepository(this._api, this._storage);

  static const _statuses = ['NEW', 'ASSIGNED', 'IN_PROGRESS', 'DONE', 'CANCELLED'];

  Future<List<Order>> fetchAll() async {
    final res = await _api.get('/orders', auth: true);
    final raw = res['items'] ?? res['data'] ?? <dynamic>[];
    return (raw as List)
        .map((e) => Order.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Order> create({
    required String clientId,
    String? staffId,
    required String serviceType,
    required String address,
    required double price,
    required String scheduledAt,
  }) async {
    final res = await _api.post('/orders', auth: true, body: {
      'clientId': clientId,
      if (staffId != null) 'staffId': staffId,
      'serviceType': serviceType,
      'address': address,
      'price': price,
      'scheduledAt': scheduledAt,
      'status': 'NEW',
    });
    return Order.fromJson(res['order'] ?? res);
  }

  Future<void> updateStatus(String id, String status) async {
    await _api.patch('/orders/$id', auth: true, body: {'status': status});
  }

  Future<void> delete(String id) async {
    await _api.delete('/orders/$id', auth: true);
  }
}