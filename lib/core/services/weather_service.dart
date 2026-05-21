import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_data.dart';
import '../../features/settings/models/settings_state.dart';

class _CacheEntry {
  _CacheEntry(this.data) : _fetchedAt = DateTime.now();

  final WeatherData data;
  final DateTime _fetchedAt;

  static const _ttl = Duration(minutes: 15);

  bool get isStale => DateTime.now().difference(_fetchedAt) > _ttl;
}

/// Fetches current weather from Open-Meteo
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  final http.Client _client;
  final Map<String, _CacheEntry> _cache = {};

  String _key(double lat, double lng) =>
      '${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)}';

  /// Fetches weather for a single point. Used by Home and Calendar features.
  Future<WeatherData> fetch(double lat, double lng) async {
    final key = _key(lat, lng);
    final cached = _cache[key];
    if (cached != null && !cached.isStale) return cached.data;

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'latitude': lat.toString(),
        'longitude': lng.toString(),
        'current': 'temperature_2m,precipitation,wind_speed_10m',
        'hourly': 'precipitation_probability,uv_index',
        'wind_speed_unit': 'mph',
        'timezone': 'Europe/London',
        'forecast_days': '1',
      },
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Open-Meteo ${response.statusCode} for ($lat, $lng)');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = _parse(body);
    if (data == null) throw Exception('Failed to parse Open-Meteo response');

    _cache[key] = _CacheEntry(data);
    return data;
  }

  /// Fetches weather for all locations, storing results in per-location cache
  /// Used in MapView
  Future<Map<String, WeatherData>> fetchMany(
    Map<String, ({double lat, double lng})> locations,
  ) async {
    if (locations.isEmpty) return {};

    // Check if everything is already cached and fresh.
    final cached = _allFromCache(locations);
    if (cached != null) return cached;

    final ids = locations.keys.toList();
    final lats = ids.map((id) => locations[id]!.lat.toString()).join(',');
    final lngs = ids.map((id) => locations[id]!.lng.toString()).join(',');

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'latitude': lats,
        'longitude': lngs,
        'current': 'temperature_2m,precipitation,wind_speed_10m',
        'hourly': 'precipitation_probability,uv_index',
        'wind_speed_unit': 'mph',
        'timezone': 'Europe/London',
        'forecast_days': '1',
      },
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Open-Meteo batch fetch returned ${response.statusCode}');
    }

    final body = jsonDecode(response.body);
    final results = <String, WeatherData>{};

    // Multi-location → array response. Single location → object response.
    final list = body is List
        ? body.cast<Map<String, dynamic>>()
        : [body as Map<String, dynamic>];

    for (var i = 0; i < list.length && i < ids.length; i++) {
      final data = _parse(list[i]);
      if (data == null) continue;

      final id = ids[i];
      results[id] = data;
      _cache[_key(locations[id]!.lat, locations[id]!.lng)] = _CacheEntry(data);
    }

    return results;
  }

  WeatherData? _parse(Map<String, dynamic> body) {
    try {
      final current = body['current'] as Map<String, dynamic>;
      final hourly = body['hourly'] as Map<String, dynamic>;

      final now = DateTime.now();
      final times = (hourly['time'] as List).cast<String>();
      var hourIndex = times.indexWhere((t) {
        final dt = DateTime.parse(t);
        return dt.year == now.year &&
            dt.month == now.month &&
            dt.day == now.day &&
            dt.hour == now.hour;
      });
      if (hourIndex < 0) hourIndex = 0;

      final precipList = (hourly['precipitation_probability'] as List)
          .cast<num>();
      final uvList = (hourly['uv_index'] as List).cast<num>();

      return WeatherData(
        temperatureC: (current['temperature_2m'] as num).toDouble(),
        windSpeedMph: (current['wind_speed_10m'] as num).toDouble(),
        precipitationProbabilityPct: precipList[hourIndex].toDouble(),
        uvIndex: uvList[hourIndex].toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Returns all results from cache if every location has a fresh entry,
  /// or null if any are missing/stale
  Map<String, WeatherData>? _allFromCache(
    Map<String, ({double lat, double lng})> locations,
  ) {
    final result = <String, WeatherData>{};
    for (final entry in locations.entries) {
      final cached = _cache[_key(entry.value.lat, entry.value.lng)];
      if (cached == null || cached.isStale) return null;
      result[entry.key] = cached.data;
    }
    return result;
  }

  /// Computes a frisbee playability score (0–10) from [weather] conditions,
  /// weighted by the user's preferences in [settings].
  ///
  /// Exposed as a static method so Home, Calendar, and any future feature
  /// can compute scores without depending on map-specific code.
  static double computeFrisbeeScore(
    WeatherData weather,
    SettingsState settings,
  ) {
    double score = 10.0;

    // Wind — high wind makes disc unpredictable
    double windPenalty = 0;
    if (weather.windSpeedMph >= 25) {
      windPenalty = 4.0;
    } else if (weather.windSpeedMph >= 20) {
      windPenalty = 3.0;
    } else if (weather.windSpeedMph >= 15) {
      windPenalty = 2.0;
    } else if (weather.windSpeedMph >= 10) {
      windPenalty = 1.0;
    }
    score -= windPenalty * _weightFactor(settings.windspeedWeight);

    // Precipitation probability
    double precipPenalty = 0;
    if (weather.precipitationProbabilityPct >= 70) {
      precipPenalty = 4.0;
    } else if (weather.precipitationProbabilityPct >= 50) {
      precipPenalty = 2.5;
    } else if (weather.precipitationProbabilityPct >= 30) {
      precipPenalty = 1.5;
    } else if (weather.precipitationProbabilityPct >= 15) {
      precipPenalty = 0.5;
    }
    score -= precipPenalty * _weightFactor(settings.precipitationWeight);

    // Temperature — ideal range is roughly 8–26 °C
    double tempPenalty = 0;
    if (weather.temperatureC < 0 || weather.temperatureC > 35) {
      tempPenalty = 3.0;
    } else if (weather.temperatureC < 5 || weather.temperatureC > 30) {
      tempPenalty = 2.0;
    } else if (weather.temperatureC < 8 || weather.temperatureC > 26) {
      tempPenalty = 1.0;
    }
    score -= tempPenalty * _weightFactor(settings.temperatureWeight);

    // UV — moderate UV is fine; very high UV is harmful for long sessions
    double uvPenalty = 0;
    if (weather.uvIndex >= 8) {
      uvPenalty = 2.0;
    } else if (weather.uvIndex >= 6) {
      uvPenalty = 1.0;
    }
    score -= uvPenalty * _weightFactor(settings.uvWeight);

    return score.clamp(0.0, 10.0);
  }

  static double _weightFactor(FrisbeeScoreSliderWeight weight) {
    switch (weight) {
      case FrisbeeScoreSliderWeight.disabled:
        return 0.0;
      case FrisbeeScoreSliderWeight.low:
        return 0.5;
      case FrisbeeScoreSliderWeight.medium:
        return 1.0;
      case FrisbeeScoreSliderWeight.high:
        return 1.5;
    }
  }
}
