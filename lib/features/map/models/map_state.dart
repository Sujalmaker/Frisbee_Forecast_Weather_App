import '../../../core/services/unit_conversion.dart';
import '../../settings/models/settings_state.dart';

enum MapMetric {
  frisbeeScore,
  precipitation,
  windSpeed,
  temperature,
  uvIndex,
  pollen;

  String get label {
    switch (this) {
      case frisbeeScore:
        return 'Frisbee score';
      case precipitation:
        return 'Precipitation';
      case windSpeed:
        return 'Wind speed';
      case temperature:
        return 'Temperature';
      case uvIndex:
        return 'UV index';
      case pollen:
        return 'Pollen';
    }
  }

  String get subtitle {
    switch (this) {
      case frisbeeScore:
        return 'Overall playability rating';
      case precipitation:
        return 'Chance of rain';
      case windSpeed:
        return 'Wind speed';
      case temperature:
        return 'Air temperature';
      case uvIndex:
        return 'UV radiation level (0–11)';
      case pollen:
        return 'Pollen severity (0–5)';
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
    // Live weather — null until fetched
    this.frisbeeScore,
    this.precipitationPct,
    this.windSpeedMph,
    this.temperatureC,
    this.uvIndex,
    this.pollenIndex, // reserved for future pollen API integration
  });

  final String id;
  final String name;
  final String category; // 'public', 'college', 'university'
  final String? institution;
  final double lat;
  final double lng;
  final double radiusMeters;

  // Live weather (null = loading)
  final double? frisbeeScore;
  final double? precipitationPct;
  final double? windSpeedMph;
  final double? temperatureC;
  final double? uvIndex;
  final double? pollenIndex;

  bool get hasWeather => frisbeeScore != null;

  PlayingField copyWithWeather({
    double? frisbeeScore,
    double? precipitationPct,
    double? windSpeedMph,
    double? temperatureC,
    double? uvIndex,
    double? pollenIndex,
  }) {
    return PlayingField(
      id: id,
      name: name,
      category: category,
      institution: institution,
      lat: lat,
      lng: lng,
      radiusMeters: radiusMeters,
      frisbeeScore: frisbeeScore ?? this.frisbeeScore,
      precipitationPct: precipitationPct ?? this.precipitationPct,
      windSpeedMph: windSpeedMph ?? this.windSpeedMph,
      temperatureC: temperatureC ?? this.temperatureC,
      uvIndex: uvIndex ?? this.uvIndex,
      pollenIndex: pollenIndex ?? this.pollenIndex,
    );
  }

  String metricText(MapMetric metric, SettingsState settings) {
    switch (metric) {
      case MapMetric.frisbeeScore:
        return frisbeeScore?.toStringAsFixed(1) ?? '--';
      case MapMetric.precipitation:
        return precipitationPct != null
            ? '${precipitationPct!.toStringAsFixed(0)}%'
            : '--';
      case MapMetric.windSpeed:
        return windSpeedMph != null
            ? UnitConversion.getSpeedString(windSpeedMph!, settings)
            : '--';
      case MapMetric.temperature:
        return temperatureC != null
            ? UnitConversion.getTemperatureString(temperatureC!, settings)
            : '--';
      case MapMetric.uvIndex:
        return uvIndex != null ? 'UV${uvIndex!.toStringAsFixed(0)}' : '--';
      case MapMetric.pollen:
        return pollenIndex != null
            ? 'P${pollenIndex!.toStringAsFixed(0)}'
            : '--';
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
    this.isLoading = false,
  });

  final List<PlayingField> fields;
  final String? selectedFieldId;
  final MapMetric metric;

  /// True while the initial weather fetch is in flight.
  final bool isLoading;

  PlayingField? get selectedField => selectedFieldId != null
      ? fields.where((f) => f.id == selectedFieldId).firstOrNull
      : null;
}
