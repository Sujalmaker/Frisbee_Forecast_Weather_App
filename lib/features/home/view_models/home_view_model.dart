import 'package:flutter/material.dart';
import '../../../core/repositories/weather_repositories.dart';
import '../../settings/services/settings_service.dart';
import '../models/home_summary.dart';

class HomeViewModel extends ChangeNotifier {
  final WeatherRepository _repository;
  final SettingsService _settingsService;

  HomeSummary? summaryData;
  bool isLoading = true;
  String? errorMessage;

  bool showSevenDay = false;

  void toggleForecastMode() {
    showSevenDay = !showSevenDay;
    notifyListeners();
  }

  HomeViewModel({
    required WeatherRepository repository,
    required SettingsService settingsService,
  })  : _repository = repository,
        _settingsService = settingsService {
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      summaryData = await _repository.getHomeSummary(_settingsService.state);
    } catch (e) {
      errorMessage = "Failed to load weather data. Please check your internet.";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}