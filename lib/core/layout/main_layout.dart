import 'package:flutter/material.dart';

import '../../core/services/weather_service.dart';
import '../../features/calendar/view_models/calendar_view_model.dart';
import '../../features/calendar/views/calendar_view.dart';
import '../../features/home/views/home_view.dart';
import '../../features/map/views/map_view.dart';
import '../../features/settings/services/settings_service.dart';
import '../../features/settings/views/settings_view.dart';

import '../../features/calendar/view_models/calendar_view_model.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({required this.settingsService, super.key});

  final SettingsService settingsService;

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  final CalendarViewModel _calendarViewModel = CalendarViewModel();
  final WeatherService _weatherService = WeatherService();
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    _pages = [
      HomeView(settingsService: widget.settingsService),
      MapView(
        settingsService: widget.settingsService,
        weatherService: _weatherService,
      ),
      CalendarView(
        viewModel: _calendarViewModel,
        settingsService: widget
            .settingsService, // Passing it down to CalendarView if needed!
      ),
      SettingsView(settingsService: widget.settingsService),
    ];
  }

  static const _destinations = <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.map_outlined),
      selectedIcon: Icon(Icons.map_rounded),
      label: 'Map',
    ),
    NavigationDestination(
      icon: Icon(Icons.calendar_today_outlined),
      selectedIcon: Icon(Icons.calendar_month_rounded),
      label: 'Calendar',
    ),
    NavigationDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings_rounded),
      label: 'Settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeView(settingsService: widget.settingsService),
      MapView(
        settingsService: widget.settingsService,
        weatherService: _weatherService,
      ),
      CalendarView(
        viewModel: _calendarViewModel,
        settingsService: widget.settingsService,
      ),
      SettingsView(settingsService: widget.settingsService),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            destinations: _destinations,
            onDestinationSelected: (index) {
              setState(() => _currentIndex = index);

              // if the calendar menu is opened then refresh all the weather data on it.
              if (index == 2) {
                _calendarViewModel.refreshAllEventWeather();
              }
            },
          ),
        ),
      ),
    );
  }
}
