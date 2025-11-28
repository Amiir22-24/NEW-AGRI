import 'package:flutter/material.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/cultures_screen.dart';
import 'screens/recoltes_screen.dart';
import 'screens/stocks_screen.dart';
import 'screens/ventes_screen.dart';
import 'screens/meteo_screen.dart';
import 'screens/rapports_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/admin_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriFarm',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/cultures': (context) => const CulturesScreen(),
        '/recoltes': (context) => const RecoltesScreen(),
        '/stocks': (context) => const StocksScreen(),
        '/ventes': (context) => const VentesScreen(),
        '/meteo': (context) => const MeteoScreen(),

        '/notifications': (context) => const NotificationsScreen(),
        '/admin': (context) => const AdminScreen(),
      },
    );
  }
}
