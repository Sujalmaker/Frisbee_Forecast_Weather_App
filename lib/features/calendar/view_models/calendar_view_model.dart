import '../models/calendar_state.dart';

class CalendarViewModel {
  const CalendarViewModel();

  CalendarState get state => const CalendarState(
    description: 'Upcoming games and availability will live here.',
  );
}
