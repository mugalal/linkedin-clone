import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:project/config/app_config.dart';

class ApiService {
  final String baseUrl = AppConfig.apiUrl;
  final Logger _logger = Logger();

  // Add your token here (you'll fetch this dynamically after login)
  String? _token;

  void setToken(String token) {
    _token = token;
    _logger.i('ApiService: token initialized');
  }

  // Generic method to handle GET requests
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );
      _logger.i('ApiService: GET $endpoint - Status: ${response.statusCode}');
      return _handleResponse(response);
    } catch (e) {
      _logger.e('ApiService: GET $endpoint failed: $e');
      throw Exception('Failed to fetch data: $e');
    }
  }

  // Generic method to handle POST requests
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(body),
      );
      _logger.i('ApiService: POST $endpoint - Status: ${response.statusCode}');
      return _handleResponse(response);
    } catch (e) {
      _logger.e('ApiService: POST $endpoint failed: $e');
      throw Exception('Failed to post data: $e');
    }
  }

  // Generic method to handle PUT requests
  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(body),
      );
      _logger.i('ApiService: PUT $endpoint - Status: ${response.statusCode}');
      return _handleResponse(response);
    } catch (e) {
      _logger.e('ApiService: PUT $endpoint failed: $e');
      throw Exception('Failed to update data: $e');
    }
  }

  // Handle HTTP response
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      _logger.w(
        'ApiService: Request failed with status: ${response.statusCode}',
      );
      throw Exception('Request failed with status: ${response.statusCode}');
    }
  }
}
