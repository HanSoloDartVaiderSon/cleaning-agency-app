import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../data/repositories/client_repository.dart';
import '../data/repositories/order_repository.dart';
import '../data/repositories/staff_repository.dart';
import '../presentation/providers/auth_provider.dart';
import '../presentation/widgets/clients_tab.dart';
import '../presentation/widgets/orders_tab.dart';
import '../presentation/widgets/staff_tab.dart';
import '../presentation/widgets/reports_tab.dart';

/// Главный экран с нижней навигацией.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _titles = ['Заказы', 'Клиенты', 'Сотрудники', 'Отчёты'];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user?.name ?? 'Пользователь';

    final tabs = <Widget>[
      OrdersTab(),
      ClientsTab(),
      StaffTab(),
      ReportsTab(
        ordersRepository: context.read<OrderRepository>(),
        clientsRepository: context.read<ClientRepository>(),
        staffRepository: context.read<StaffRepository>(),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: Row(
                children: [
                  const Icon(Icons.account_circle, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(user, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Выйти',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!mounted) return;
              Navigator.of(context).pushReplacementNamed('/login');
            },
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'Заказы'),
          NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Клиенты'),
          NavigationDestination(
              icon: Icon(Icons.support_agent_outlined),
              selectedIcon: Icon(Icons.support_agent),
              label: 'Сотрудники'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Отчёты'),
        ],
      ),
    );
  }
}