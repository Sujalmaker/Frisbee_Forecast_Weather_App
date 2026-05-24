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
          'current': 'temperature_2m,weather_code,wind_speed_10m,wind_direction_10m,uv_index,relative_humidity_2m',
          'hourly': 'temperature_2m,precipitation_probability,weather_code,wind_speed_10m',
          'daily': 'temperature_2m_max,precipitation_probability_max,weather_code,wind_speed_10m_max',
          'wind_speed_unit': 'mph',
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
          iconType: _mapWeatherCodeToIcon(hourly['weather_code'][targetIndex]),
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
    final scoreData = _calculateFrisbeeScore(currentWindSpeed, upcomingForecast.first.rainChance);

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

  /// Calculates FrisbeeScore
  Map<String, dynamic> _calculateFrisbeeScore(int windMph, int rainChance) {
    int score = 10;
    
    if (windMph > 20) score -= 5;
    else if (windMph > 15) score -= 3;
    else if (windMph > 10) score -= 1;

    if (rainChance > 80) score -= 4;
    else if (rainChance > 50) score -= 2;

    if (score < 1) score = 1;

    String rating = 'Excellent';
    if (score <= 3) rating = 'Poor';
    else if (score <= 6) rating = 'Fair';
    else if (score <= 8) rating = 'Good';

    return {'score': score, 'rating': rating};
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

  /// Maps Open-Meteo WMO codes to UI icon types
  WeatherIconType _mapWeatherCodeToIcon(int code) {
    if (code <= 3) return WeatherIconType.sun;
    if (code >= 95) return WeatherIconType.storm;
    return WeatherIconType.rain;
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