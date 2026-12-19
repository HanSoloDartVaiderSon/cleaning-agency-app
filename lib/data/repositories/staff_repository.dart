import '../../../domain/models/staff_member.dart';
import '../datasources/remote/api_client.dart';
import '../datasources/local/auth_storage.dart';

/// Репозиторий сотрудников клинингового агентства.
class StaffRepository {
  final ApiClient _api;
  final AuthStorage _storage;

  StaffRepository(this._api, this._storage);

  Future<List<StaffMember>> fetchAll() async {
    final res = await _api.get('/staff', auth: true);
    final raw = res['items'] ?? res['data'] ?? <dynamic>[];
    return (raw as List)
        .map((e) => StaffMember.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<StaffMember> create(StaffMember member) async {
    final res =
        await _api.post('/staff', body: member.toJson(), auth: true);
    return StaffMember.fromJson(res['staff'] ?? res);
  }

  Future<void> toggleAvailability(String id, bool available) async {
    await _api.patch('/staff/$id',
        body: {'isAvailable': available}, auth: true);
  }

  Future<void> delete(String id) async {
    await _api.delete('/staff/$id', auth: true);
  }
}