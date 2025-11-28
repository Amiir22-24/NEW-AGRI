import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stock.dart';
import 'api_service.dart';

class StockService {
  static Future<Map<String, dynamic>> getStocks(String token) async {
    try {
      final response = await ApiService.get('/stocks', token: token);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final stocks = data.map((json) => Stock.fromJson(json)).toList();
        return {
          'success': true,
          'stocks': stocks,
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la récupération des stocks',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> createStock(String token, Stock stock) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/stocks'),
        headers: await ApiService.getHeaders(token: token),
        body: jsonEncode(stock.toJsonForCreate()),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'stock': Stock.fromJson(data['data']),
          'message': data['message'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la création du stock',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> getStock(String token, int id) async {
    try {
      final response = await ApiService.get('/stocks/$id', token: token);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'stock': Stock.fromJson(data),
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la récupération du stock',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> updateStock(String token, int id, Stock stock) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/stocks/$id'),
        headers: await ApiService.getHeaders(token: token),
        body: jsonEncode(stock.toJsonForUpdate()),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'stock': Stock.fromJson(data['data']),
          'message': data['message'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la mise à jour du stock',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> deleteStock(String token, int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}/stocks/$id'),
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
          'message': error['message'] ?? 'Erreur lors de la suppression du stock',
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
