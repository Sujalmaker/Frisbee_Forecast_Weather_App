import 'dart:convert';
import 'package:http/http.dart' as http;
import 'mini_weather_data.dart';

class _CacheEntry {
  final MiniWeatherData data;
  final DateTime _fetchedAt = DateTime.now();

  _CacheEntry(this.data);

  // Keeps the cache fresh for 15 minutes, mimicking your original service
  bool get isStale => DateTime.now().difference(_fetchedAt) > const Duration(minutes: 15);
}

class MiniWeatherService {
  final http.Client _client;
  final Map<String, _CacheEntry> _cache = {};

  MiniWeatherService({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  // Generates a unique map key based on location coordinates rounded to 4 decimal places
  String _key(double lat, double lng) =>
      '${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)}';

  /// Fetches condensed weather data metrics for a specific coordinate point
  Future<MiniWeatherData> fetch(double lat, double lng) async {
    final key = _key(lat, lng);
    final cached = _cache[key];

    // Return the cached data instantly if it is still fresh
    if (cached != null && !cached.isStale) {
      return cached.data;
    }

    // Build the query targeting only your 4 specific properties
    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'latitude': lat.toString(),
        'longitude': lng.toString(),
        'current': 'temperature_2m,wind_speed_10m,wind_direction_10m',
        'hourly': 'precipitation_probability',
        'wind_speed_unit': 'mph',
        'timezone': 'Europe/London',
        'forecast_days': '1',
      },
    );

    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Open-Meteo failed with status ${response.statusCode} for ($lat, $lng)');
    }

    // Parse the data packet, cache it, and return the result
    final Map<String, dynamic> jsonData = jsonDecode(response.body);
    final weatherData = MiniWeatherData.fromJson(jsonData);
    
    _cache[key] = _CacheEntry(weatherData);
    return weatherData;
  }
}