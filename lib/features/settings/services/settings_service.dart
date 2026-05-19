import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/settings_state.dart';

class SettingsService extends ChangeNotifier {
  SettingsService({SharedPreferences? preferences})
    : _preferences = preferences;

  static const _storageKey = 'settings_state';

  SharedPreferences? _preferences;
  SettingsState _state = const SettingsState();

  SettingsState get state => _state;

  Future<void> load() async {
    _preferences ??= await SharedPreferences.getInstance();

    final rawState = _preferences!.getString(_storageKey);
    if (rawState == null) {
      return;
    }

    final decoded = jsonDecode(rawState);
    if (decoded is Map) {
      _state = SettingsState.fromMap(Map<String, dynamic>.from(decoded));
      notifyListeners();
    }
  }

  void updateTemperatureUnit(TemperatureUnit unit) {
    _updateState(_state.copyWith(temperatureUnit: unit));
  }

  void updateSpeedUnit(SpeedUnit unit) {
    _updateState(_state.copyWith(speedUnit: unit));
  }

  void toggleEventNotifications(bool value) {
    _updateState(_state.copyWith(sendEventNotifications: value));
  }

  void toggleForecastNotifications(bool value) {
    _updateState(_state.copyWith(sendForecastNotifications: value));
  }

  void togglePollenWidget(bool value) {
    _updateState(_state.copyWith(enablePollenWidget: value));
  }

  void toggleUVWidget(bool value) {
    _updateState(_state.copyWith(enableUVWidget: value));
  }

  void updateScoreTemperatureWeight(FrisbeeScoreSliderWeight value) {
    _updateState(_state.copyWith(temperatureWeight: value));
  }

  void updateScoreWindspeedWeight(FrisbeeScoreSliderWeight value) {
    _updateState(_state.copyWith(windspeedWeight: value));
  }

  void updateScorePrecipitationWeight(FrisbeeScoreSliderWeight value) {
    _updateState(_state.copyWith(precipitationWeight: value));
  }

  void updateScorePollenWeight(FrisbeeScoreSliderWeight value) {
    _updateState(_state.copyWith(pollenWeight: value));
  }

  void updateScoreUVWeight(FrisbeeScoreSliderWeight value) {
    _updateState(_state.copyWith(uvWeight: value));
  }

  void resetScoreWeights() {
    _updateState(
      _state.copyWith(
        temperatureWeight: FrisbeeScoreSliderWeight.medium,
        windspeedWeight: FrisbeeScoreSliderWeight.high,
        precipitationWeight: FrisbeeScoreSliderWeight.high,
        uvWeight: FrisbeeScoreSliderWeight.low,
        pollenWeight: FrisbeeScoreSliderWeight.disabled,
      ),
    );
  }

  void _updateState(SettingsState newState) {
    _state = newState;
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> _persist() async {
    _preferences ??= await SharedPreferences.getInstance();
    await _preferences!.setString(_storageKey, jsonEncode(_state.toMap()));
  }
}
