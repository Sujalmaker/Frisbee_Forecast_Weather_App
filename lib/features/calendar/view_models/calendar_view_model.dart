import 'package:flutter/foundation.dart'; // Needed for ChangeNotifier 
import 'package:flutter/material.dart';
import '../models/calendar_event.dart';
//ChangeNotifier is like used to encapsulate a list and tell the user everytime something is added or removed from the list.
import '../models/calendar_state.dart';
import '../../map/repositories/field_repository.dart';
import '../../../core/services/weather_service.dart';
import '../../../locator.dart';

class CalendarViewModel extends ChangeNotifier {
  CalendarState _state = const CalendarState(events: []);
  CalendarState get state => _state;

  final WeatherService _weatherService = locator<WeatherService>();

  /// refreshes the weather data for all items currently in the calendar view
  Future<void> refreshAllEventWeather() async {
    // base case incase the there are no events
    if (_state.events.isEmpty) return;

    // Create a new modifiable copy of the current events list
    List<CalendarEvent> updatedList = List<CalendarEvent>.from(_state.events);
    bool didAnyDataChange = false;

    for (int i = 0; i < updatedList.length; i++) {
      final currentEvent = updatedList[i];

      // Find the matching coordinates from the repository (thx for this repo) using the location name string
      final playingField = FieldRepository.findByName(currentEvent.location);
      if (playingField == null) continue;

      try {
        // Fetch the weather metrics (service automatically handles the 15-min cache decision!)
        final freshWeather = await _weatherService.fetch(playingField.lat, playingField.lng);

        // since properties are final, generate a brand new CalendarEvent instance
        // to swap out the old data slot completely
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
        debugPrint('Failed to safely pull weather for ${currentEvent.location}: $e');
      }
    }

    // 4. If any data updated, push the new list to your state track and notify the UI
    if (didAnyDataChange) {
      _state = CalendarState(events: updatedList);
      // will tell all things that this hasbeen updated.
      notifyListeners();
    }
  }




  void addEvent(CalendarEvent newEvent) {
    final updatedList = List<CalendarEvent>.from(_state.events)..add(newEvent);
    _state = CalendarState(events: updatedList);
    notifyListeners();
    // Fetch real weather immediately so the new event isn't shown with placeholder data
    refreshAllEventWeather();
  }

  void removeEvent(int index){
    final updatedList = List<CalendarEvent>.from(_state.events)..removeAt(index);
    _state = CalendarState(events: updatedList);
    notifyListeners();
  }
}
