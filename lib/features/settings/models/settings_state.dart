enum TemperatureUnit {
  celsius,
  farenheit,
  kelvin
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
}
