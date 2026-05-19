import 'package:flutter/material.dart';
import '../models/settings_state.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsState _state = const SettingsState();

  SettingsState get state => _state;

  void updateTemperatureUnit(TemperatureUnit unit) {
    _state = _state.copyWith(temperatureUnit: unit);
    notifyListeners();
  }

  void updateSpeedUnit(SpeedUnit unit) {
    _state = _state.copyWith(speedUnit: unit);
    notifyListeners();
  }

  void toggleEventNotifications(bool value) {
    _state = _state.copyWith(sendEventNotifications: value);
    notifyListeners();
  }

  void toggleForecastNotifications(bool value) {
    _state = _state.copyWith(sendForecastNotifications: value);
    notifyListeners();
  }

  void togglePollenWidget(bool value) {
    _state = _state.copyWith(enablePollenWidget: value);
    notifyListeners();
  }

  void toggleUVWidget(bool value) {
    _state = _state.copyWith(enableUVWidget: value);
    notifyListeners();
  }

  void updateScoreTemperatureWeight(FrisbeeScoreSliderWeight value) {
    _state = _state.copyWith(temperatureWeight: value);
    notifyListeners();
  }

  void updateScoreWindspeedWeight(FrisbeeScoreSliderWeight value) {
    _state = _state.copyWith(windspeedWeight: value);
    notifyListeners();
  }

  void updateScorePrecipitationWeight(FrisbeeScoreSliderWeight value) {
    _state = _state.copyWith(precipitationWeight: value);
    notifyListeners();
  }

  void updateScorePollenWeight(FrisbeeScoreSliderWeight value) {
    _state = _state.copyWith(pollenWeight: value);
    notifyListeners();
  }
  void updateScoreUVWeight(FrisbeeScoreSliderWeight value) {
    _state = _state.copyWith(uvWeight: value);
    notifyListeners();
  }
}