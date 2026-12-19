import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/client_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/staff_repository.dart';
import '../../domain/models/client.dart';
import '../../domain/models/order.dart';
import '../../domain/models/staff_member.dart';

/// Вкладка «Отчёты» — агрегированные показатели работы агентства.
class ReportsTab extends StatefulWidget {
  final OrderRepository ordersRepository;
  final ClientRepository clientsRepository;
  final StaffRepository staffRepository;

  const ReportsTab({
    super.key,
    required this.ordersRepository,
    required this.clientsRepository,
    required this.staffRepository,
  });

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  final _results = <Future<dynamic>>[];
  List<Order> _orders = [];
  List<Client> _clients = [];
  List<StaffMember> _staff = [];
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.ordersRepository.fetchAll(),
        widget.clientsRepository.fetchAll(),
        widget.staffRepository.fetchAll(),
      ]);
      setState(() {
        _orders = results[0] as List<Order>;
        _clients = results[1] as List<Client>;
        _staff = results[2] as List<StaffMember>;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return _errorView();

    final totalRevenue =
        _orders.where((o) => o.status == 'DONE').fold(0.0, (s, o) => s + o.price);
    final activeStaff = _staff.where((s) => s.isAvailable).length;
    final doneCount = _orders.where((o) => o.status == 'DONE').length;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _metric('Заказы', '${_orders.length}', Icons.assignment,
                  AppTheme.primary),
              const SizedBox(width: 12),
              _metric('Выручка', '${totalRevenue.toInt()} ₽',
                  Icons.payments, Colors.blue),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _metric('Клиенты', '${_clients.length}', Icons.people,
                  Colors.purple),
              const SizedBox(width: 12),
              _metric('Клинеры', '$activeStaff/${_staff.length}',
                  Icons.support_agent, Colors.orange),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Статусы заказов',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  _statusRow('Выполнено', doneCount, Colors.green),
                  const SizedBox(height: 8),
                  _statusRow('В работе', _count('IN_PROGRESS'),
                      Colors.orange),
                  const SizedBox(height: 8),
                  _statusRow('Новые', _count('NEW'), Colors.grey),
                  const SizedBox(height: 8),
                  _statusRow('Отменено', _count('CANCELLED'), Colors.red),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _count(String status) =>
      _orders.where((o) => o.status == status).length;

  Widget _errorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('Не удалось загрузить отчёты'),
            const SizedBox(height: 8),
            Text(_error.toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _load, child: const Text('Повторить')),
          ],
        ),
      ),
    );
  }

  Widget _metric(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(value,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusRow(String label, int count, Color color) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text('$count',
              style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}