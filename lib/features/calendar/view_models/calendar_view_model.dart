import 'package:flutter/foundation.dart'; // Needed for ChangeNotifier 
import 'package:flutter/material.dart';
//ChangeNotifier is like used to encapsulate a list and tell the user everytime something is added or removed from the list.
import '../models/calendar_state.dart';

class CalendarViewModel extends ChangeNotifier{
  CalendarState _state = const CalendarState(events: []);
  CalendarState get state => _state;

  void addEvent(String newEvent){
    final updatedList = List<String>.from(_state.events)..add(newEvent);

    _state = CalendarState(events: updatedList);

    notifyListeners();//So that the view is notified that this list has been updated
  }

  void removeEvent(int index){
    final updatedList = List<String>.from(_state.events)..removeAt(index);
    _state = CalendarState(events: updatedList);
    notifyListeners();
  }
}
