import '../services/api_client.dart';
import '../../features/home/models/home_summary.dart';

class WeatherRepository {
  // Cambridge Coordinates
  static const double _cambridgeLat = 52.2053;
  static const double _cambridgeLong = 0.1218;

  final ApiClient _apiClient;

  WeatherRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<HomeSummary> getHomeSummary() async {
    try {
      // Fetch raw data from Open-Meteo
      final rawData = await _apiClient.get(
        'forecast',
        queryParameters: {
          'latitude': _cambridgeLat.toString(),
          'longitude': _cambridgeLong.toString(),
          'current': 'temperature_2m,weather_code,wind_speed_10m,wind_direction_10m,uv_index,relative_humidity_2m,is_day',
          'hourly': 'temperature_2m,precipitation_probability,weather_code,wind_speed_10m,is_day',
          'daily': 'temperature_2m_max,precipitation_probability_max,weather_code,wind_speed_10m_max',
          'wind_speed_unit': 'mph',
          'timezone': 'Europe/London',
        },
      );

    final current = rawData['current'];
    final hourly = rawData['hourly'];
    final daily = rawData['daily'];

    final times = hourly['time'] as List;
    final now = DateTime.now();
    int startIndex = 0;
    for (int i = 0; i < times.length; i++) {
      if (DateTime.parse(times[i]).isAfter(now.subtract(const Duration(minutes: 59)))) {
        startIndex = i;
        break;
      }
    }

    // Process Hourly
    List<HourlyForecast> upcomingForecast = [];
    for (int i = 0; i < 24; i++) {
      int targetIndex = startIndex + i;
      String rawTime = hourly['time'][targetIndex];
      upcomingForecast.add(
        HourlyForecast(
          time: i == 0 ? 'Now' : rawTime.substring(11, 16),
          iconType: _mapWeatherCodeToIcon(hourly['weather_code'][targetIndex], isDay: hourly['is_day'][targetIndex] == 1),
          temperature: (hourly['temperature_2m'][targetIndex] as num).round(),
          rainChance: (hourly['precipitation_probability'][targetIndex] as num).round(),
        ),
      );
    }

    // Extract Wind Hourly
    List<int> windForecastList = [];
    for (int i = 0; i <= 12; i++) {
      windForecastList.add((hourly['wind_speed_10m'][startIndex + i] as num).round());
    }

    // Process Daily Forecast
    List<HourlyForecast> dailyUpcoming = [];
    List<int> dailyWind = [];
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    
    for (int i = 0; i < 7; i++) {
      DateTime dt = DateTime.parse(daily['time'][i]);
      dailyUpcoming.add(
        HourlyForecast(
          time: i == 0 ? 'Today' : dayNames[dt.weekday - 1],
          iconType: _mapWeatherCodeToIcon(daily['weather_code'][i]),
          temperature: (daily['temperature_2m_max'][i] as num).round(),
          rainChance: (daily['precipitation_probability_max'][i] as num).round(),
        ),
      );
      dailyWind.add((daily['wind_speed_10m_max'][i] as num).round());
    }

    // Return full summary
    final currentWindSpeed = (current['wind_speed_10m'] as num).round();
    final scoreData = _calculateFrisbeeScore(
      windMph: (current['wind_speed_10m'] as num).toDouble(),
      rainChancePct: upcomingForecast.first.rainChance.toDouble(),
      tempC: (current['temperature_2m'] as num).toDouble(),
      uvIndex: (current['uv_index'] as num).toDouble(),
      isDay: current['is_day'] == 1,
    );

    return HomeSummary(
      temperature: (current['temperature_2m'] as num).round(),
      weatherDescription: _mapWeatherCodeToDescription(current['weather_code']),
      weeklyAverageTemp: 14,
      frisbeeScore: scoreData['score'],
      scoreRating: scoreData['rating'],
      uvIndex: (current['uv_index'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).round(),
      hourlyForecast: upcomingForecast,
      windSpeed: currentWindSpeed,
      windDirection: _getWindDirectionString(current['wind_direction_10m']),
      windForecast: windForecastList,
      dailyForecast: dailyUpcoming,      
      dailyWindForecast: dailyWind,      
      tip: _getTipForConditions(currentWindSpeed),
    );
      
    } catch (e) {
      throw Exception('Failed to process weather data: $e');
    }
  }

  // HELPER METHODS

  Map<String, dynamic> _calculateFrisbeeScore({
    required double windMph,
    required double rainChancePct,
    required double tempC,
    required double uvIndex,
    required bool isDay,
  }) {
    if (!isDay) return {'score': 0, 'rating': 'Poor'};

    double windScore = _windScore(windMph);
    double rainScore = _rainScore(rainChancePct);
    double tempScore = _tempScore(tempC);
    double uvScore   = _uvScore(uvIndex);

    // Fixed base weights: wind and rain matter most for frisbee
    double raw = windScore * 0.35 + rainScore * 0.35 + tempScore * 0.20 + uvScore * 0.10;
    int score = raw.round().clamp(0, 10);

    String rating;
    if (score >= 8) rating = 'Excellent';
    else if (score >= 6) rating = 'Good';
    else if (score >= 4) rating = 'Fair';
    else rating = 'Poor';

    return {'score': score, 'rating': rating};
  }

  double _windScore(double mph) {
    if (mph <= 3)  return 7.0;
    if (mph <= 12) return 10.0;
    if (mph <= 18) return 6.0;
    if (mph <= 24) return 3.0;
    return 0.0;
  }

  double _rainScore(double pct) {
    if (pct <= 10) return 10.0;
    if (pct <= 25) return 7.0;
    if (pct <= 45) return 4.0;
    if (pct <= 70) return 1.0;
    return 0.0;
  }

  double _tempScore(double c) {
    if (c >= 16 && c <= 22) return 10.0;
    if ((c >= 12 && c < 16) || (c > 22 && c <= 27)) return 8.0;
    if ((c >= 7  && c < 12) || (c > 27 && c <= 31)) return 5.0;
    if ((c >= 2  && c <  7) || (c > 31 && c <= 36)) return 2.0;
    return 0.0;
  }

  double _uvScore(double uv) {
    if (uv <= 3)  return 10.0;
    if (uv <= 6)  return 8.0;
    if (uv <= 8)  return 5.0;
    if (uv <= 10) return 2.0;
    return 0.0;
  }

  /// Converts wind to tips
  String _getTipForConditions(int windMph) {
    if (windMph > 15) {
      return 'High winds! Keep throws low and flat. Forehands cut through the wind better.';
    } else if (windMph > 8) {
      return 'Throw with the wind on long hucks. Forehands hold their line into a crosswind.';
    } else {
      return 'Perfect conditions. Get out there and throw some floaty backhands!';
    }
  }

  /// Converts degree measurement to compass direction
  String _getWindDirectionString(num degrees) {
    const directions = ['N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE', 'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW'];
    int index = ((degrees + 11.25) % 360 / 22.5).floor();
    return directions[index];
  }

  WeatherIconType _mapWeatherCodeToIcon(int code, {bool isDay = true}) {
    if (code == 0 || code == 1) return isDay ? WeatherIconType.sun : WeatherIconType.night;
    if (code == 2) return WeatherIconType.partlyCloudy;
    if (code == 3 || code == 45 || code == 48) return WeatherIconType.cloudy;
    if (code >= 95) return WeatherIconType.storm;
    if (code >= 51) return WeatherIconType.rain;
    return isDay ? WeatherIconType.sun : WeatherIconType.night;
  }

  /// Maps Open-Meteo WMO codes to readable description
  String _mapWeatherCodeToDescription(int code) {
    if (code == 0) return 'Clear Sky';
    if (code <= 3) return 'Partly Cloudy';
    if (code >= 51 && code <= 67) return 'Raining';
    if (code >= 71 && code <= 82) return 'Snowing';
    if (code >= 95) return 'Thunderstorms';
    return 'Mixed Weather';
  }
}