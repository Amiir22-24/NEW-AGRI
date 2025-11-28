import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meteo.dart';
import 'api_service.dart';

class MeteoService {
  static Future<Map<String, dynamic>> getMeteos(String token) async {
    try {
      final response = await ApiService.get('/meteos', token: token);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final meteos = data.map((json) => Meteo.fromJson(json)).toList();
        return {
          'success': true,
          'meteos': meteos,
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la récupération des données météo',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> createMeteo(String token, Meteo meteo) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/meteos'),
        headers: await ApiService.getHeaders(token: token),
        body: jsonEncode(meteo.toJsonForCreate()),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'meteo': Meteo.fromJson(data['data']),
          'message': data['message'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la création des données météo',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> getMeteo(String token, int id) async {
    try {
      final response = await ApiService.get('/meteos/$id', token: token);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'meteo': Meteo.fromJson(data),
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la récupération des données météo',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> updateMeteo(String token, int id, Meteo meteo) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/meteos/$id'),
        headers: await ApiService.getHeaders(token: token),
        body: jsonEncode(meteo.toJsonForUpdate()),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'meteo': Meteo.fromJson(data['data']),
          'message': data['message'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la mise à jour des données météo',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> deleteMeteo(String token, int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}/meteos/$id'),
        headers: await ApiService.getHeaders(token: token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la suppression des données météo',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  // API météo actuelle (OpenWeatherMap)
  static Future<Map<String, dynamic>> getCurrentWeather(String token) async {
    try {
      final response = await ApiService.get('/meteo/actuelle', token: token);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'weather': data,
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la récupération de la météo actuelle',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  // Historique météo
  static Future<Map<String, dynamic>> getWeatherHistory(String token) async {
    try {
      final response = await ApiService.get('/meteo/historique', token: token);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'history': data,
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la récupération de l\'historique météo',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }
}
