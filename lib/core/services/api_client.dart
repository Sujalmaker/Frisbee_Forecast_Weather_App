import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  static const String _baseUrl = 'https://api.open-meteo.com/v1';
  Future<dynamic> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final url = Uri.parse('$_baseUrl/$endpoint').replace(queryParameters: queryParameters);

    final http.Response response;
    try {
      response = await http.get(url).timeout(const Duration(seconds: 10));
    } catch (e) {
      throw Exception('Network error: $e');
    }

    if (response.statusCode != 200) {
      throw Exception('Open-Meteo ${response.statusCode} for $url');
    }
    return json.decode(response.body);
  }
}