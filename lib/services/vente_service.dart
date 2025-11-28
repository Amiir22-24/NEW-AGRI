import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/vente.dart';
import 'api_service.dart';

class VenteService {
  static Future<Map<String, dynamic>> getVentes(String token) async {
    try {
      final response = await ApiService.get('/ventes', token: token);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final ventes = data.map((json) => Vente.fromJson(json)).toList();
        return {
          'success': true,
          'ventes': ventes,
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la récupération des ventes',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> createVente(String token, Vente vente) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/ventes'),
        headers: await ApiService.getHeaders(token: token),
        body: jsonEncode(vente.toJsonForCreate()),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'vente': Vente.fromJson(data['data']),
          'message': data['message'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la création de la vente',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> getVente(String token, int id) async {
    try {
      final response = await ApiService.get('/ventes/$id', token: token);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'vente': Vente.fromJson(data),
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la récupération de la vente',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> updateVente(String token, int id, Vente vente) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/ventes/$id'),
        headers: await ApiService.getHeaders(token: token),
        body: jsonEncode(vente.toJsonForUpdate()),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'vente': Vente.fromJson(data['data']),
          'message': data['message'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la mise à jour de la vente',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> deleteVente(String token, int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}/ventes/$id'),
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
          'message': error['message'] ?? 'Erreur lors de la suppression de la vente',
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
