import 'package:flutter/foundation.dart'; // Needed for ChangeNotifier 
import 'package:flutter/material.dart';
import '../models/calendar_event.dart';
//ChangeNotifier is like used to encapsulate a list and tell the user everytime something is added or removed from the list.
import '../models/calendar_state.dart';

class CalendarViewModel extends ChangeNotifier{
  CalendarState _state = const CalendarState(events: []);
  CalendarState get state => _state;

  void addEvent(CalendarEvent newEvent){
    final updatedList = List<CalendarEvent>.from(_state.events)..add(newEvent);

    _state = CalendarState(events: updatedList);

    notifyListeners();//So that the view is notified that this list has been updated
  }

  void removeEvent(int index){
    final updatedList = List<CalendarEvent>.from(_state.events)..removeAt(index);
    _state = CalendarState(events: updatedList);
    notifyListeners();
  }
}
