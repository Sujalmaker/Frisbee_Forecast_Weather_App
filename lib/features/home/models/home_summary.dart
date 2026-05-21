import 'dart:math' show pi;

class HomeSummary {
  const HomeSummary({
    required this.temperature,
    required this.weatherDescription,
    required this.weeklyAverageTemp,
    required this.frisbeeScore,
    required this.scoreRating,
    required this.hourlyForecast,
    required this.windSpeed,
    required this.windDirection,
    required this.windForecast,
    required this.tip,
  });

  final int temperature;
  final String weatherDescription;
  final int weeklyAverageTemp;

  final int frisbeeScore;
  final String scoreRating;

  final List<HourlyForecast> hourlyForecast;

  final int windSpeed;
  final String windDirection;

  final List<int> windForecast;

  final String tip;

  /// Converts the cardinal wind direction string into a rotation angle in
  /// radians, where 0 = north (up), increasing clockwise.
  double get windDirectionAngle {
    const map = {
      'N':   0.0,
      'NNE': pi / 8,
      'NE':  pi / 4,
      'ENE': 3 * pi / 8,
      'E':   pi / 2,
      'ESE': 5 * pi / 8,
      'SE':  3 * pi / 4,
      'SSE': 7 * pi / 8,
      'S':   pi,
      'SSW': 9 * pi / 8,
      'SW':  5 * pi / 4,
      'WSW': 11 * pi / 8,
      'W':   3 * pi / 2,
      'WNW': 13 * pi / 8,
      'NW':  7 * pi / 4,
      'NNW': 15 * pi / 8,
    };
    return map[windDirection.toUpperCase()] ?? 0.0;
  }
}

class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.iconType,
    required this.temperature,
    required this.rainChance,
  });

  final String time;
  final WeatherIconType iconType;
  final int temperature;
  final int rainChance;
}

enum WeatherIconType {
  rain,
  storm,
  sun,
}