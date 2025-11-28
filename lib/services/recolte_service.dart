import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recolte.dart';
import 'api_service.dart';

class RecolteService {
  static Future<Map<String, dynamic>> getRecoltes(String token) async {
    try {
      final response = await ApiService.get('/recoltes', token: token);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final recoltes = data.map((json) => Recolte.fromJson(json)).toList();
        return {
          'success': true,
          'recoltes': recoltes,
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la récupération des récoltes',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> createRecolte(String token, Recolte recolte) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/recoltes'),
        headers: await ApiService.getHeaders(token: token),
        body: jsonEncode(recolte.toJsonForCreate()),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'recolte': Recolte.fromJson(data['data']),
          'message': data['message'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la création de la récolte',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> getRecolte(String token, int id) async {
    try {
      final response = await ApiService.get('/recoltes/$id', token: token);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'recolte': Recolte.fromJson(data),
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la récupération de la récolte',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> updateRecolte(String token, int id, Recolte recolte) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/recoltes/$id'),
        headers: await ApiService.getHeaders(token: token),
        body: jsonEncode(recolte.toJsonForUpdate()),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'recolte': Recolte.fromJson(data['data']),
          'message': data['message'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la mise à jour de la récolte',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> deleteRecolte(String token, int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}/recoltes/$id'),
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
          'message': error['message'] ?? 'Erreur lors de la suppression de la récolte',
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
