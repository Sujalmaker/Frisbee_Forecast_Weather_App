enum MapMetric {
  frisbeeScore,
  precipitation,
  windSpeed,
  temperature,
  uvIndex,
  pollen;

  String get label {
    switch (this) {
      case frisbeeScore:   return 'Frisbee score';
      case precipitation:  return 'Precipitation';
      case windSpeed:      return 'Wind speed';
      case temperature:    return 'Temperature';
      case uvIndex:        return 'UV index';
      case pollen:         return 'Pollen';
    }
  }

  String get subtitle {
    switch (this) {
      case frisbeeScore:   return 'Overall playability rating';
      case precipitation:  return 'Chance of rain';
      case windSpeed:      return 'Wind speed in mph';
      case temperature:    return 'Air temperature in °C';
      case uvIndex:        return 'UV radiation level (0–11)';
      case pollen:         return 'Pollen severity (0–5)';
    }
  }
}

class PlayingField {
  const PlayingField({
    required this.id,
    required this.name,
    required this.category,
    this.institution,
    required this.lat,
    required this.lng,
    required this.radiusMeters,
    required this.frisbeeScore,
    required this.precipitationPct,
    required this.windSpeedMph,
    required this.temperatureC,
    required this.uvIndex,
    required this.pollenIndex,
  });

  final String id;
  final String name;
  final String category; // 'public', 'college', 'university'
  final String? institution;
  final double lat;
  final double lng;
  final double radiusMeters;

  // Weather / condition data (placeholder values — replace with live API)
  final double frisbeeScore;
  final double precipitationPct;
  final double windSpeedMph;
  final double temperatureC;
  final double uvIndex;
  final double pollenIndex;

  String metricText(MapMetric metric) {
    switch (metric) {
      case MapMetric.frisbeeScore:
        return frisbeeScore.toStringAsFixed(1);
      case MapMetric.precipitation:
        return '${precipitationPct.toStringAsFixed(0)}%';
      case MapMetric.windSpeed:
        return '${windSpeedMph.toStringAsFixed(0)}mph';
      case MapMetric.temperature:
        return '${temperatureC.toStringAsFixed(0)}°C';
      case MapMetric.uvIndex:
        return 'UV${uvIndex.toStringAsFixed(0)}';
      case MapMetric.pollen:
        return 'P${pollenIndex.toStringAsFixed(0)}';
    }
  }

  String get categoryLabel {
    switch (category) {
      case 'public':
        return 'Public park / open space';
      case 'college':
        return institution != null
            ? '$institution sports ground'
            : 'College sports ground';
      case 'university':
        return 'University sports ground';
      default:
        return category;
    }
  }
}

class MapState {
  const MapState({
    required this.fields,
    this.selectedFieldId,
    this.metric = MapMetric.frisbeeScore,
  });

  final List<PlayingField> fields;
  final String? selectedFieldId;
  final MapMetric metric;

  PlayingField? get selectedField =>
      selectedFieldId != null
          ? fields.where((f) => f.id == selectedFieldId).firstOrNull
          : null;
}
