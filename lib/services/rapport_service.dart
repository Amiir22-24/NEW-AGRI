import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/rapport.dart';
import 'api_service.dart';

class RapportService {
  static Future<Map<String, dynamic>> getRapports(String token) async {
    try {
      final response = await ApiService.get('/rapports', token: token);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final rapports = data.map((json) => Rapport.fromJson(json)).toList();
        return {
          'success': true,
          'rapports': rapports,
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la récupération des rapports',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> createRapport(String token, Rapport rapport) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/rapports'),
        headers: await ApiService.getHeaders(token: token),
        body: jsonEncode(rapport.toJsonForCreate()),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'rapport': Rapport.fromJson(data['data']),
          'message': data['message'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la création du rapport',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> getRapport(String token, int id) async {
    try {
      final response = await ApiService.get('/rapports/$id', token: token);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'rapport': Rapport.fromJson(data),
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la récupération du rapport',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> updateRapport(String token, int id, Rapport rapport) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/rapports/$id'),
        headers: await ApiService.getHeaders(token: token),
        body: jsonEncode(rapport.toJsonForUpdate()),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'rapport': Rapport.fromJson(data['data']),
          'message': data['message'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la mise à jour du rapport',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> deleteRapport(String token, int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}/rapports/$id'),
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
          'message': error['message'] ?? 'Erreur lors de la suppression du rapport',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  // Générer un rapport AI
  static Future<Map<String, dynamic>> generateRapportAI(String token, String type) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/rapports/generate'),
        headers: await ApiService.getHeaders(token: token),
        body: jsonEncode({'type': type}),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'rapport': Rapport.fromJson(data['data']),
          'message': data['message'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la génération du rapport AI',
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
