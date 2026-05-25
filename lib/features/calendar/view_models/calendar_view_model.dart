import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/calendar_event.dart';
import '../models/calendar_state.dart';
import '../../map/repositories/field_repository.dart';
import '../../../core/services/weather_service.dart';
import '../../../locator.dart';

class CalendarViewModel extends ChangeNotifier {
  static const _storageKey = 'calendar_events';

  CalendarState _state = const CalendarState(events: []);
  CalendarState get state => _state;

  final WeatherService _weatherService = locator<WeatherService>();

  CalendarViewModel() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return;

    try {
      final list = (jsonDecode(raw) as List)
          .cast<Map<String, dynamic>>()
          .map(CalendarEvent.fromJson)
          .toList();
      _state = CalendarState(events: _sorted(list));
      notifyListeners();
      refreshAllEventWeather();
    } catch (e) {
      debugPrint('CalendarViewModel: failed to load saved events: $e');
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_state.events.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> refreshAllEventWeather() async {
    if (_state.events.isEmpty) return;

    List<CalendarEvent> updatedList = List<CalendarEvent>.from(_state.events);
    bool didAnyDataChange = false;

    for (int i = 0; i < updatedList.length; i++) {
      final currentEvent = updatedList[i];

      final playingField = FieldRepository.findByName(currentEvent.location);
      if (playingField == null) continue;

      final eventDateTime = DateTime(
        currentEvent.date.year,
        currentEvent.date.month,
        currentEvent.date.day,
        currentEvent.time.hour,
        currentEvent.time.minute,
      );

      if (!WeatherService.isWithinForecastWindow(eventDateTime)) continue;

      try {
        final freshWeather = await _weatherService.fetchForDateTime(
          playingField.lat,
          playingField.lng,
          eventDateTime,
        );

        updatedList[i] = CalendarEvent(
          location: currentEvent.location,
          date: currentEvent.date,
          time: currentEvent.time,
          temperature: freshWeather.temperatureC,
          windDirectionDegrees: freshWeather.windDirectionDegrees,
          precipitationProbabilityPct: freshWeather.precipitationProbabilityPct,
          uvIndex: freshWeather.uvIndex,
        );

        didAnyDataChange = true;
      } catch (e) {
        debugPrint('Failed to pull weather for ${currentEvent.location}: $e');
      }
    }

    if (didAnyDataChange) {
      _state = CalendarState(events: updatedList);
      notifyListeners();
    }
  }

  /// Returns [events] sorted ascending by date+time (soonest first).
  static List<CalendarEvent> _sorted(List<CalendarEvent> events) {
    final copy = List<CalendarEvent>.from(events);
    copy.sort((a, b) {
      final dateCompare = a.date.compareTo(b.date);
      if (dateCompare != 0) return dateCompare;
      final aMinutes = a.time.hour * 60 + a.time.minute;
      final bMinutes = b.time.hour * 60 + b.time.minute;
      return aMinutes.compareTo(bMinutes);
    });
    return copy;
  }

  void addEvent(CalendarEvent newEvent) {
    final updatedList = _sorted([..._state.events, newEvent]);
    _state = CalendarState(events: updatedList);
    notifyListeners();
    _save();
    refreshAllEventWeather();
  }

  void removeEvent(int index) {
    final updatedList = List<CalendarEvent>.from(_state.events)..removeAt(index);
    _state = CalendarState(events: updatedList);
    notifyListeners();
    _save();
  }
}
