/// Raw weather values for single location
/// All values use SI / metric units internally; display formatting happens in the feature layer.
class WeatherData {
  const WeatherData({
    required this.temperatureC,
    required this.precipitationProbabilityPct,
    required this.windSpeedMph,
    required this.uvIndex,
  });

  final double temperatureC;
  final double precipitationProbabilityPct;
  final double windSpeedMph;
  final double uvIndex;
}
