import 'calendar_event.dart';
class CalendarState {
  // 👈 MUST BE CalendarEvent, NOT String
  final List<CalendarEvent> events; 

  const CalendarState({required this.events});
}
