import 'package:flutter/material.dart';

import 'calendar_selector.dart';
import 'location_picker.dart';
import 'bar_score_chart.dart';
import 'time_picker.dart';
import '../models/calendar_event.dart';
import '../../settings/services/settings_service.dart';

class NewEventView extends StatefulWidget {
  const NewEventView({
    super.key,
    required this.settingsService,
    this.initialLocation,
  });

  final SettingsService settingsService;

  /// When launched from the map, pre-selects this field in the location picker.
  final String? initialLocation;

  @override
  State<NewEventView> createState() => _NewEventViewState();
}

class _NewEventViewState extends State<NewEventView> {
  late CalendarEvent _currentEvent;

  @override
  void initState() {
    super.initState();
    _currentEvent = CalendarEvent(
      location: widget.initialLocation ?? 'Jesus Green',
      date: DateTime.now(),
      time: const TimeOfDay(hour: 8, minute: 0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildActionButton(
            icon: Icons.close_rounded,
            iconColor: Colors.redAccent,
            onTap: () {
              Navigator.pop(context);
            },
          ),
          const SizedBox(width: 12),
          _buildActionButton(
            icon: Icons.check_rounded,
            iconColor: Colors.greenAccent,
            onTap: () {
              // Returns the compiled CalendarEvent back to CalendarView
              Navigator.pop(context, _currentEvent);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'New Game',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              
              // Top Box: Calendar
              CalendarSelector(
                selectedDate: _currentEvent.date,
                onDateChanged: (newDate) {
                  setState(() {
                    _currentEvent = _currentEvent.copyWith(date: newDate);
                  });
                },
              ),
              
              const SizedBox(height: 24),
              
              // Bottom Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5AAB1).withValues(alpha: 0.17),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LocationPicker(
                      selectedLocation: _currentEvent.location,
                      onLocationChanged: (newLocation) {
                        setState(() {
                          _currentEvent = _currentEvent.copyWith(location: newLocation);
                        });
                      },
                    ),
                    const SizedBox(height: 12), 
                    
                    BarScoreChart(
                      selectedDate: _currentEvent.date,
                      selectedTime: _currentEvent.time,
                      selectedLocation: _currentEvent.location,
                      settingsService: widget.settingsService,
                    ),
                    
                    const SizedBox(height: 24),
                    TimePickerWidget(
                      selectedTime: _currentEvent.time,
                      onTimeChanged: (newTime) {
                        setState(() {
                          _currentEvent = _currentEvent.copyWith(time: newTime);
                        });
                      },
                    ),
                    const SizedBox(height: 48), 
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF272C34),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: 28),
      ),
    );
  }
}