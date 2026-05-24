class MiniWeatherData {
  final double temperature;
  final int precipitationProbability;
  final double windSpeed;
  final double windDirectionDegrees;

  const MiniWeatherData({
    required this.temperature,
    required this.precipitationProbability,
    required this.windSpeed,
    required this.windDirectionDegrees,
  });

  /// Do this to get the 4 required data points.
  factory MiniWeatherData.fromJson(Map<String, dynamic> json) {
    // Current weather block holds immediate temp and direction values
    final current = json['current'] as Map<String, dynamic>;
    
    // Hourly block holds lists of forecast intervals; we grab the first index [0] for the current hour
    final hourly = json['hourly'] as Map<String, dynamic>;
    final precipList = hourly['precipitation_probability'] as List<dynamic>;

    return MiniWeatherData(
      temperature: (current['temperature_2m'] as num).toDouble(),
      precipitationProbability: (precipList.first as num).toInt(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      windDirectionDegrees: (current['wind_direction_10m'] as num).toDouble(),
    );
  }
}