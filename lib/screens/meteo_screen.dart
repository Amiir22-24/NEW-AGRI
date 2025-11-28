import 'package:flutter/material.dart';
import '../models/meteo.dart';
import '../services/meteo_service.dart';

class MeteoScreen extends StatefulWidget {
  const MeteoScreen({super.key});

  @override
  State<MeteoScreen> createState() => _MeteoScreenState();
}

class _MeteoScreenState extends State<MeteoScreen> {
  List<Meteo> _meteoData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMeteoData();
  }

  Future<void> _loadMeteoData() async {
    try {
      const token = 'your_token_here'; // TODO: Get from secure storage
      final result = await MeteoService.getMeteos(token);

      if (result['success']) {
        setState(() {
          _meteoData = result['meteos'];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Erreur lors du chargement')),
        );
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Météo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMeteoData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _meteoData.isEmpty
              ? const Center(child: Text('Aucune donnée météo trouvée'))
              : ListView.builder(
                  itemCount: _meteoData.length,
                  itemBuilder: (context, index) {
                    final meteo = _meteoData[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.wb_sunny, color: Colors.orange),
                                const SizedBox(width: 8),
                                Text(
                                  '${meteo.ville}',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const Spacer(),
                                Text(
                                  '${meteo.temperature}°C',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('Humidité: ${meteo.humidite}%'),
                            Text('Vitesse du vent: ${meteo.ventVitesse} km/h'),
                            Text('Description: ${meteo.description}'),
                            const SizedBox(height: 8),
                            Text(
                              'Dernière mise à jour: ${meteo.dateObservation.toString().split(' ')[0]}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
