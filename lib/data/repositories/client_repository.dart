import '../../../domain/models/client.dart';
import '../datasources/remote/api_client.dart';
import '../datasources/local/auth_storage.dart';

/// Репозиторий клиентов клинингового агентства.
class ClientRepository {
  final ApiClient _api;
  final AuthStorage _storage;

  ClientRepository(this._api, this._storage);

  Future<List<Client>> fetchAll() async {
    final res = await _api.get('/clients', auth: true);
    return _list(res);
  }

  Future<Client> create(Client client) async {
    final res = await _api.post('/clients',
        body: client.toJson(), auth: true);
    return Client.fromJson(res['client'] ?? res);
  }

  Future<Client> update(String id, Client client) async {
    final res = await _api.patch('/clients/$id',
        body: client.toJson(), auth: true);
    return Client.fromJson(res['client'] ?? res);
  }

  Future<void> delete(String id) async {
    await _api.delete('/clients/$id', auth: true);
  }

  List<Client> _list(Map<String, dynamic> res) {
    final raw = res['items'] ?? res['data'] ?? [];
    return (raw as List)
        .map((e) => Client.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}