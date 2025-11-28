import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      // For now, we'll use a placeholder token. In a real app, you'd store this securely
      const token = 'your_token_here'; // TODO: Get from secure storage
      final result = await AuthService.getUserProfile(token);

      if (result['success']) {
        setState(() {
          _user = result['user'];
          _isLoading = false;
        });
      } else {
        // Handle error - maybe redirect to login
        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('AgriFarm'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bienvenue, ${_user?.name ?? 'Utilisateur'}!',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildMenuCard(
                    context,
                    'Cultures',
                    Icons.grass,
                    Colors.green,
                    () => Navigator.pushNamed(context, '/cultures'),
                  ),
                  _buildMenuCard(
                    context,
                    'Récoltes',
                    Icons.agriculture,
                    Colors.orange,
                    () => Navigator.pushNamed(context, '/recoltes'),
                  ),
                  _buildMenuCard(
                    context,
                    'Stocks',
                    Icons.inventory,
                    Colors.blue,
                    () => Navigator.pushNamed(context, '/stocks'),
                  ),
                  _buildMenuCard(
                    context,
                    'Météo',
                    Icons.wb_sunny,
                    Colors.yellow.shade700,
                    () => Navigator.pushNamed(context, '/meteo'),
                  ),
                  _buildMenuCard(
                    context,
                    'Rapports',
                    Icons.description,
                    Colors.purple,
                    () => Navigator.pushNamed(context, '/rapports'),
                  ),
                  _buildMenuCard(
                    context,
                    'Ventes',
                    Icons.shopping_cart,
                    Colors.teal,
                    () => Navigator.pushNamed(context, '/ventes'),
                  ),
                  _buildMenuCard(
                    context,
                    'Notifications',
                    Icons.notifications,
                    Colors.red,
                    () => Navigator.pushNamed(context, '/notifications'),
                  ),
                  if (_user?.role == 'admin')
                    _buildMenuCard(
                      context,
                      'Administration',
                      Icons.admin_panel_settings,
                      Colors.grey.shade700,
                      () => Navigator.pushNamed(context, '/admin'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
