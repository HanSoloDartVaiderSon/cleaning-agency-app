import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local/auth_storage.dart';
import 'data/datasources/remote/api_client.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/order_repository.dart';
import 'data/repositories/client_repository.dart';
import 'data/repositories/staff_repository.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CleaningApp());
}

class CleaningApp extends StatelessWidget {
  const CleaningApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient(baseUrl: AppConfig.apiBaseUrl);
    final authStorage = AuthStorage();
    final authRepository = AuthRepository(apiClient, authStorage);

    return MultiProvider(
      providers: [
        Provider.value(value: apiClient),
        Provider.value(value: authRepository),
        Provider.value(value: ClientRepository(apiClient, authStorage)),
        Provider.value(value: StaffRepository(apiClient, authStorage)),
        Provider.value(value: OrderRepository(apiClient, authStorage)),
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepository)),
      ],
      child: MaterialApp(
        title: 'Клининг Агентство',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const HomeScreen(),
        },
      ),
    );
  }
}