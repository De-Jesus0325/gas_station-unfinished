import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/admin/admin_home_screen.dart';
import 'utils/app_colors.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const GasStationApp(),
    ),
  );
}

class GasStationApp extends StatelessWidget {
  const GasStationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GasStation App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary, brightness: Brightness.light),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const _Router(),
    );
  }
}

class _Router extends StatelessWidget {
  const _Router();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (!state.isLoggedIn) return const LoginScreen();
    if (state.isAdmin) return const AdminHomeScreen();
    return const HomeScreen();
  }
}
