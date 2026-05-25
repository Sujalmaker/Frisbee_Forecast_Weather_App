import 'package:flutter/foundation.dart' show debugPrint;

import '../models/weather_data.dart';
import '../services/api_client.dart';
import '../../features/settings/models/settings_state.dart';

class _CacheEntry {
  _CacheEntry(this.data) : _fetchedAt = DateTime.now();

  final WeatherData data;
  final DateTime _fetchedAt;

  static const _ttl = Duration(minutes: 15);

  bool get isStale => DateTime.now().difference(_fetchedAt) > _ttl;
}

/// Fetches current weather from Open-Meteo. Single HTTP layer for the whole app.
class WeatherService {
  WeatherService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Open-Meteo's forecast endpoint reliably extends about two weeks ahead.
  /// Callers should refuse to fetch beyond this horizon (or before today).
  static const int forecastHorizonDays = 14;

  /// True if [date] falls within the API's reliable forecast window
  /// (today through [forecastHorizonDays] days from today, inclusive).
  static bool isWithinForecastWindow(DateTime date) {
    final today = DateTime.now();
    final today0 = DateTime(today.year, today.month, today.day);
    final date0 = DateTime(date.year, date.month, date.day);
    final diff = date0.difference(today0).inDays;
    return diff >= 0 && diff <= forecastHorizonDays;
  }

  final ApiClient _apiClient;
  final Map<String, _CacheEntry> _cache = {};
  final Map<String, List<double>> _dayScoreCache = {};
  final Map<String, WeatherData> _hourCache = {};

  String _key(double lat, double lng) =>
      '${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)}';

  static const _queryParams = {
    'current': 'temperature_2m,wind_speed_10m,wind_direction_10m,is_day',
    'hourly': 'precipitation_probability,uv_index',
    'wind_speed_unit': 'mph',
    'timezone': 'Europe/London',
    'forecast_days': '1',
  };

  Future<WeatherData> fetch(double lat, double lng) async {
    final key = _key(lat, lng);
    final cached = _cache[key];
    if (cached != null && !cached.isStale) return cached.data;

    final body =
        await _apiClient.get(
      'forecast',
      queryParameters: {
        'latitude': lat.toString(),
        'longitude': lng.toString(),
        ..._queryParams,
      },
            )
            as Map<String, dynamic>;

    final data = _parse(body);
    if (data == null) throw Exception('Failed to parse Open-Meteo response');

    _cache[key] = _CacheEntry(data);
    return data;
  }

  Future<Map<String, WeatherData>> fetchMany(
    Map<String, ({double lat, double lng})> locations,
  ) async {
    if (locations.isEmpty) return {};

    final cached = _allFromCache(locations);
    if (cached != null) return cached;

    final ids = locations.keys.toList();
    final lats = ids.map((id) => locations[id]!.lat.toString()).join(',');
    final lngs = ids.map((id) => locations[id]!.lng.toString()).join(',');

    final body = await _apiClient.get(
      'forecast',
      queryParameters: {'latitude': lats, 'longitude': lngs, ..._queryParams},
    );

    final results = <String, WeatherData>{};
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

      final precipList = (hourly['precipitation_probability'] as List).cast<num>();
      final uvList = (hourly['uv_index'] as List).cast<num>();

      return WeatherData(
        temperatureC: (current['temperature_2m'] as num).toDouble(),
        windSpeedMph: (current['wind_speed_10m'] as num).toDouble(),
        windDirectionDegrees: (current['wind_direction_10m'] as num).toDouble(),
        precipitationProbabilityPct: precipList[hourIndex].toDouble(),
        uvIndex: uvList[hourIndex].toDouble(),
        isDay: current['is_day'] == 1,
      );
    } catch (e) {
      debugPrint('WeatherService._parse failed: $e');
      return null;
    }
  }

  /// Returns all results from cache if every location has a fresh entry,
  /// or null if any are missing/stale
  /// Fetches hourly frisbee scores for every hour of [date] at the given location.
  /// Returns a list of 24 scores (index 0 = midnight, index 23 = 11 pm).
  Future<List<double>> fetchDayScores(
    double lat,
    double lng,
    DateTime date,
    SettingsState settings,
  ) async {
    if (!isWithinForecastWindow(date)) {
      throw StateError('Date $date is outside the $forecastHorizonDays-day forecast window');
    }
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final cacheKey = '${_key(lat, lng)},$dateStr';
    if (_dayScoreCache.containsKey(cacheKey)) return _dayScoreCache[cacheKey]!;

    final body = await _apiClient.get('forecast', queryParameters: {
      'latitude': lat.toString(),
      'longitude': lng.toString(),
      'hourly': 'temperature_2m,wind_speed_10m,precipitation_probability,uv_index,is_day',
      'wind_speed_unit': 'mph',
      'timezone': 'Europe/London',
      'start_date': dateStr,
      'end_date': dateStr,
    }) as Map<String, dynamic>;

    final hourly = body['hourly'] as Map<String, dynamic>;
    final temps   = (hourly['temperature_2m'] as List).cast<num>();
    final winds   = (hourly['wind_speed_10m'] as List).cast<num>();
    final precips = (hourly['precipitation_probability'] as List).cast<num>();
    final uvs     = (hourly['uv_index'] as List).cast<num>();
    final isDays  = (hourly['is_day'] as List).cast<num>();

    final scores = List.generate(temps.length, (i) {
      final weather = WeatherData(
        temperatureC: temps[i].toDouble(),
        windSpeedMph: winds[i].toDouble(),
        windDirectionDegrees: 0,
        precipitationProbabilityPct: precips[i].toDouble(),
        uvIndex: uvs[i].toDouble(),
        isDay: isDays[i] == 1,
      );
      return computeFrisbeeScore(weather, settings);
    });
    _dayScoreCache[cacheKey] = scores;
    return scores;
  }

  /// Fetches the forecasted weather snapshot at a specific hour on a specific
  /// date for the given location. Throws if [when] is outside the forecast
  /// window — call [isWithinForecastWindow] first.
  Future<WeatherData> fetchForDateTime(
    double lat,
    double lng,
    DateTime when,
  ) async {
    if (!isWithinForecastWindow(when)) {
      throw StateError('Date $when is outside the $forecastHorizonDays-day forecast window');
    }

    final dateStr =
        '${when.year}-${when.month.toString().padLeft(2, '0')}-${when.day.toString().padLeft(2, '0')}';
    final cacheKey = '${_key(lat, lng)},$dateStr,${when.hour}';
    final cached = _hourCache[cacheKey];
    if (cached != null) return cached;

    final body = await _apiClient.get('forecast', queryParameters: {
      'latitude': lat.toString(),
      'longitude': lng.toString(),
      'hourly': 'temperature_2m,wind_speed_10m,wind_direction_10m,precipitation_probability,uv_index,is_day',
      'wind_speed_unit': 'mph',
      'timezone': 'Europe/London',
      'start_date': dateStr,
      'end_date': dateStr,
    }) as Map<String, dynamic>;

    final hourly = body['hourly'] as Map<String, dynamic>;
    final times = (hourly['time'] as List).cast<String>();

    int idx = times.indexWhere((t) => DateTime.parse(t).hour == when.hour);
    if (idx < 0) idx = 0;

    final data = WeatherData(
      temperatureC: (hourly['temperature_2m'][idx] as num).toDouble(),
      windSpeedMph: (hourly['wind_speed_10m'][idx] as num).toDouble(),
      windDirectionDegrees: (hourly['wind_direction_10m'][idx] as num).toDouble(),
      precipitationProbabilityPct: (hourly['precipitation_probability'][idx] as num).toDouble(),
      uvIndex: (hourly['uv_index'][idx] as num).toDouble(),
      isDay: (hourly['is_day'][idx] as num) == 1,
    );

    _hourCache[cacheKey] = data;
    return data;
  }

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

  /// Scores frisbee playability 0–10 as a weighted average of four condition
  /// subscores, each rated against ideal ranges. Darkness hard-gates to 0.
  static double computeFrisbeeScore(
    WeatherData weather,
    SettingsState settings,
  ) {
    if (!weather.isDay) return 0.0;

    final windScore = _windScore(weather.windSpeedMph);
    final rainScore = _rainScore(weather.precipitationProbabilityPct);
    final tempScore = _tempScore(weather.temperatureC);
    final uvScore = _uvScore(weather.uvIndex);

    // Base weights reflecting frisbee priorities, scaled by user preferences
    final wWind = 0.35 * _weightFactor(settings.windspeedWeight);
    final wRain = 0.35 * _weightFactor(settings.precipitationWeight);
    final wTemp = 0.20 * _weightFactor(settings.temperatureWeight);
    final wUv  = 0.10 * _weightFactor(settings.uvWeight);

    final total = wWind + wRain + wTemp + wUv;
    if (total == 0) return 0.0;

    return ((windScore * wWind + rainScore * wRain + tempScore * wTemp + uvScore * wUv) / total)
        .clamp(0.0, 10.0);
  }

  // 3–12 mph is the sweet spot; calm is fine but slightly less interesting for disc
  static double _windScore(double mph) {
    if (mph <= 3)  return 7.0;
    if (mph <= 12) return 10.0;
    if (mph <= 18) return 6.0;
    if (mph <= 24) return 3.0;
    return 0.0;
  }

  static double _rainScore(double pct) {
    if (pct <= 10) return 10.0;
    if (pct <= 25) return 7.0;
    if (pct <= 45) return 4.0;
    if (pct <= 70) return 1.0;
    return 0.0;
  }

  // UK-tuned: 16–22 °C is ideal for sustained outdoor play
  static double _tempScore(double c) {
    if (c >= 16 && c <= 22) return 10.0;
    if ((c >= 12 && c < 16) || (c > 22 && c <= 27)) return 8.0;
    if ((c >= 7  && c < 12) || (c > 27 && c <= 31)) return 5.0;
    if ((c >= 2  && c <  7) || (c > 31 && c <= 36)) return 2.0;
    return 0.0;
  }

  static double _uvScore(double uv) {
    if (uv <= 3)  return 10.0;
    if (uv <= 6)  return 8.0;
    if (uv <= 8)  return 5.0;
    if (uv <= 10) return 2.0;
    return 0.0;
  }

  static double _weightFactor(FrisbeeScoreSliderWeight weight) {
    switch (weight) {
      case FrisbeeScoreSliderWeight.disabled: return 0.0;
      case FrisbeeScoreSliderWeight.low:      return 0.5;
      case FrisbeeScoreSliderWeight.medium:   return 1.0;
      case FrisbeeScoreSliderWeight.high:     return 1.5;
    }
  }
}
