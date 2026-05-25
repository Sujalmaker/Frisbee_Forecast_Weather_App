import 'package:frisbee_forecast/features/settings/models/settings_state.dart';

class UnitConversion {
  static double convertTemperature(double temperatureC, SettingsState settings) {
    // return 10000;
    return switch (settings.temperatureUnit) {
      (.celsius) => temperatureC,
      (.farenheit) => temperatureC * (9/5) + 32,
      (.kelvin) => temperatureC + 273.15
    };
  }

  static double convertSpeed(double speedMph, SettingsState settings) {
    return switch (settings.speedUnit) {
      (.mph) => speedMph,
      (.kmph) => speedMph * 1.609
    };
  }

  static String getTemperatureString(double temperatureC, SettingsState settings) {
    return "${convertTemperature(temperatureC, settings).toInt()}${settings.temperatureUnit.displayString}";
  }

  static String getSpeedString(double speedMph, SettingsState settings) {
    return "${convertSpeed(speedMph, settings).toInt()} ${settings.speedUnit.name}";
  }
}