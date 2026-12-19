import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/staff_repository.dart';
import '../../domain/models/staff_member.dart';

/// Вкладка «Сотрудники» — список клинеров и переключение их доступности.
class StaffTab extends StatefulWidget {
  const StaffTab({super.key});

  @override
  State<StaffTab> createState() => _StaffTabState();
}

class _StaffTabState extends State<StaffTab> {
  late StaffRepository _repo;
  late Future<List<StaffMember>> _future;

  @override
  void initState() {
    super.initState();
    _repo = context.read<StaffRepository>();
    _future = _repo.fetchAll();
  }

  Future<void> _reload() async {
    setState(() => _future = _repo.fetchAll());
    await _future;
  }

  Future<void> _toggle(StaffMember m) async {
    await _repo.toggleAvailability(m.id, !m.isAvailable);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<StaffMember>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _error(snapshot.error.toString());
          }
          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return const _Empty();
          }
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final m = list[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          m.isAvailable ? AppTheme.primary : Colors.grey,
                      child: const Icon(Icons.support_agent,
                          color: Colors.white),
                    ),
                    title: Text(m.name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${m.role} · Рейтинг ${m.rating}'),
                    trailing: Switch(
                      value: m.isAvailable,
                      onChanged: (_) => _toggle(m),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _error(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('Не удалось загрузить сотрудников'),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _reload, child: const Text('Повторить')),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.support_agent_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 12),
          Text('Сотрудников пока нет',
              style: TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }
}