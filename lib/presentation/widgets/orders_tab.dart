import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/order_repository.dart';
import '../../domain/models/order.dart';
import 'order_form_sheet.dart';

/// Вкладка «Заказы» — список заказов на уборку и создание нового.
class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  late OrderRepository _repo;
  late Future<List<Order>> _future;

  @override
  void initState() {
    super.initState();
    _repo = context.read<OrderRepository>();
    _future = _repo.fetchAll();
  }

  Future<void> _reload() async {
    setState(() => _future = _repo.fetchAll());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Order>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _error(snapshot.error.toString());
          }
          final orders = snapshot.data ?? [];
          if (orders.isEmpty) {
            return const _Empty();
          }
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (context, i) =>
                  _OrderCard(order: orders[i], onChanged: _reload),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => OrderFormSheet(repository: _repo),
          );
          _reload();
        },
        icon: const Icon(Icons.add),
        label: const Text('Новый заказ'),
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
            const Text('Не удалось загрузить заказы'),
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

class _OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onChanged;

  const _OrderCard({required this.order, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (order.status) {
      'DONE' => Colors.green,
      'CANCELLED' => Colors.red,
      'IN_PROGRESS' => Colors.orange,
      'ASSIGNED' => Colors.blue,
      _ => Colors.grey,
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor,
          child: const Icon(Icons.cleaning_services, color: Colors.white),
        ),
        title: Text(order.serviceType,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${order.clientName} · ${order.address}'),
            const SizedBox(height: 2),
            Text('${order.scheduledAt} · ${order.status}'),
          ],
        ),
        trailing: Text(
          '${order.price.toInt()} ₽',
          style: const TextStyle(
              fontWeight: FontWeight.bold, color: AppTheme.primary),
        ),
        isThreeLine: true,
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
          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 12),
          Text('Заказов пока нет',
              style: TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }
}