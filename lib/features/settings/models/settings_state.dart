enum TemperatureUnit {
  celsius,
  farenheit,
  kelvin;

  String get displayString {
    return switch (this) {
      (.celsius) => "°C",
      (.farenheit) => "°F",
      (.kelvin) => "K",
    };
  }
}

enum SpeedUnit {
  mph,
  kmph,
}

enum FrisbeeScoreSliderWeight {
  disabled,
  low,
  medium,
  high
}

class SettingsState {
  final TemperatureUnit temperatureUnit;
  final SpeedUnit speedUnit;

  final bool sendEventNotifications;
  final bool sendForecastNotifications;
  final bool enablePollenWidget;
  final bool enableUVWidget;

  final FrisbeeScoreSliderWeight temperatureWeight;
  final FrisbeeScoreSliderWeight windspeedWeight;
  final FrisbeeScoreSliderWeight precipitationWeight;
  final FrisbeeScoreSliderWeight uvWeight;
  final FrisbeeScoreSliderWeight pollenWeight;

  const SettingsState({
    this.temperatureUnit = .celsius,
    this.speedUnit = .mph,
    this.sendEventNotifications = true,
    this.sendForecastNotifications = false,
    this.enablePollenWidget = false,
    this.enableUVWidget = true,
    this.temperatureWeight = .medium,
    this.windspeedWeight = .high,
    this.precipitationWeight = .high,
    this.uvWeight = .low,
    this.pollenWeight = .disabled
  });

  factory SettingsState.fromMap(Map<String, dynamic> map) {
    return SettingsState(
      temperatureUnit: _temperatureUnitFromName(
        map['temperatureUnit'] as String?,
      ),
      speedUnit: _speedUnitFromName(map['speedUnit'] as String?),
      sendEventNotifications:
          map['sendEventNotifications'] as bool? ?? true,
      sendForecastNotifications:
          map['sendForecastNotifications'] as bool? ?? false,
      enablePollenWidget: map['enablePollenWidget'] as bool? ?? false,
      enableUVWidget: map['enableUVWidget'] as bool? ?? true,
      temperatureWeight: _weightFromName(
        map['temperatureWeight'] as String?,
      ),
      windspeedWeight: _weightFromName(map['windspeedWeight'] as String?),
      precipitationWeight: _weightFromName(
        map['precipitationWeight'] as String?,
      ),
      uvWeight: _weightFromName(map['uvWeight'] as String?),
      pollenWeight: _weightFromName(map['pollenWeight'] as String?),
    );
  }

  SettingsState copyWith({
    TemperatureUnit? temperatureUnit,
    SpeedUnit? speedUnit,
    bool? sendEventNotifications,
    bool? sendForecastNotifications,
    bool? enablePollenWidget,
    bool? enableUVWidget,
    FrisbeeScoreSliderWeight? temperatureWeight,
    FrisbeeScoreSliderWeight? windspeedWeight,
    FrisbeeScoreSliderWeight? precipitationWeight,
    FrisbeeScoreSliderWeight? uvWeight,
    FrisbeeScoreSliderWeight? pollenWeight,
  }) {
    return SettingsState(
      temperatureUnit: temperatureUnit ?? this.temperatureUnit,
      speedUnit: speedUnit ?? this.speedUnit,
      sendEventNotifications: sendEventNotifications ?? this.sendEventNotifications,
      sendForecastNotifications: sendForecastNotifications ?? this.sendForecastNotifications,
      enablePollenWidget: enablePollenWidget ?? this.enablePollenWidget,
      enableUVWidget: enableUVWidget ?? this.enableUVWidget,
      temperatureWeight: temperatureWeight ?? this.temperatureWeight,
      windspeedWeight: windspeedWeight ?? this.windspeedWeight,
      precipitationWeight: precipitationWeight ?? this.precipitationWeight,
      uvWeight: uvWeight ?? this.uvWeight,
      pollenWeight: pollenWeight ?? this.pollenWeight
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'temperatureUnit': temperatureUnit.name,
      'speedUnit': speedUnit.name,
      'sendEventNotifications': sendEventNotifications,
      'sendForecastNotifications': sendForecastNotifications,
      'enablePollenWidget': enablePollenWidget,
      'enableUVWidget': enableUVWidget,
      'temperatureWeight': temperatureWeight.name,
      'windspeedWeight': windspeedWeight.name,
      'precipitationWeight': precipitationWeight.name,
      'uvWeight': uvWeight.name,
      'pollenWeight': pollenWeight.name,
    };
  }
}

TemperatureUnit _temperatureUnitFromName(String? name) {
  for (final unit in TemperatureUnit.values) {
    if (unit.name == name) {
      return unit;
    }
  }
  return TemperatureUnit.celsius;
}

SpeedUnit _speedUnitFromName(String? name) {
  for (final unit in SpeedUnit.values) {
    if (unit.name == name) {
      return unit;
    }
  }
  return SpeedUnit.mph;
}

FrisbeeScoreSliderWeight _weightFromName(String? name) {
  for (final weight in FrisbeeScoreSliderWeight.values) {
    if (weight.name == name) {
      return weight;
    }
  }
  return FrisbeeScoreSliderWeight.medium;
}
