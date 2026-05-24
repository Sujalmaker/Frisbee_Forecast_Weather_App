import '../services/api_client.dart';
import '../../features/home/models/home_summary.dart';

class WeatherRepository {
  // Coordinates for Cambridge, UK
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
          'current': 'temperature_2m,weather_code,wind_speed_10m,wind_direction_10m',
          'hourly': 'temperature_2m,precipitation_probability,weather_code,wind_speed_10m',
          'wind_speed_unit': 'mph',
        },
      );

      final current = rawData['current'];
      final hourly = rawData['hourly'];

      // Map raw JSON to HourlyForecast objects)
      List<HourlyForecast> upcomingForecast = [];
      for (int i = 0; i < 6; i++) {
        String rawTime = hourly['time'][i];
        // Extract time part from format
        String formattedTime = i == 0 ? 'Now' : rawTime.substring(11, 16);

        upcomingForecast.add(
          HourlyForecast(
            time: formattedTime,
            iconType: _mapWeatherCodeToIcon(hourly['weather_code'][i] as int),
            temperature: (hourly['temperature_2m'][i] as num).round(),
            rainChance: (hourly['precipitation_probability'][i] as num).round(),
          ),
        );
      }

      // Extract Wind Forecast for the graph
      List<int> windForecastList = [];
      for (int i = 0; i < 6; i++) {
        windForecastList.add((hourly['wind_speed_10m'][i] as num).round());
      }

      // Calculate dynamic Frisbee data based on current conditions
      final currentWindSpeed = (current['wind_speed_10m'] as num).round();
      final currentRainChance = upcomingForecast.first.rainChance;
      final scoreData = _calculateFrisbeeScore(currentWindSpeed, currentRainChance);

      // Return the complete HomeSummary model
      return HomeSummary(
        temperature: (current['temperature_2m'] as num).round(),
        weatherDescription: _mapWeatherCodeToDescription(current['weather_code'] as int),
        weeklyAverageTemp: 14, // Note: Open-Meteo requires a separate daily request to calculate true weekly averages
        frisbeeScore: scoreData['score'] as int,
        scoreRating: scoreData['rating'] as String,
        hourlyForecast: upcomingForecast,
        windSpeed: currentWindSpeed,
        windDirection: _getWindDirectionString(current['wind_direction_10m'] as num),
        windForecast: windForecastList,
        tip: _getTipForConditions(currentWindSpeed),
      );
      
    } catch (e) {
      throw Exception('Failed to process weather data: $e');
    }
  }

  // --- HELPER METHODS ---

  /// Calculates a FrisbeeScore
  Map<String, dynamic> _calculateFrisbeeScore(int windMph, int rainChance) {
    int score = 10;
    
    // Deduct points for high wind
    if (windMph > 20) score -= 5;
    else if (windMph > 15) score -= 3;
    else if (windMph > 10) score -= 1;

    // Deduct points for rain probability
    if (rainChance > 80) score -= 4;
    else if (rainChance > 50) score -= 2;

    // Ensure score doesn't drop below 1
    if (score < 1) score = 1;

    String rating = 'Excellent';
    if (score <= 3) rating = 'Poor';
    else if (score <= 6) rating = 'Fair';
    else if (score <= 8) rating = 'Good';

    return {'score': score, 'rating': rating};
  }

  /// Provides a tip based on the wind speed
  String _getTipForConditions(int windMph) {
    if (windMph > 15) {
      return 'High winds! Keep throws low and flat. Forehands cut through the wind better.';
    } else if (windMph > 8) {
      return 'Throw with the wind on long hucks. Forehands hold their line into a crosswind.';
    } else {
      return 'Perfect conditions. Get out there and throw some floaty backhands!';
    }
  }

  /// Converts a degree measurement (0-360) to a compass direction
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

  /// Maps Open-Meteo WMO codes to a readable description
  String _mapWeatherCodeToDescription(int code) {
    if (code == 0) return 'Clear Sky';
    if (code <= 3) return 'Partly Cloudy';
    if (code >= 51 && code <= 67) return 'Raining';
    if (code >= 71 && code <= 82) return 'Snowing';
    if (code >= 95) return 'Thunderstorms';
    return 'Mixed Weather';
  }
}