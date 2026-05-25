import 'package:flutter/material.dart';
import '../../../core/repositories/weather_repositories.dart';
import '../models/home_summary.dart';

class HomeViewModel extends ChangeNotifier {
  final WeatherRepository _repository;

  HomeSummary? summaryData;
  bool isLoading = true;
  String? errorMessage;

  bool showSevenDay = false;

  void toggleForecastMode() {
    showSevenDay = !showSevenDay;
    notifyListeners();
  }

  HomeViewModel({required WeatherRepository repository}) : _repository = repository {
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      summaryData = await _repository.getHomeSummary();
    } catch (e) {
      errorMessage = "Failed to load weather data. Please check your internet.";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}