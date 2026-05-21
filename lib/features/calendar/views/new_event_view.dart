import 'package:flutter/material.dart';

import 'calendar_selector.dart';
import 'location_picker.dart';
import 'bar_score_chart.dart';
import 'time_picker.dart';

class NewEventView extends StatefulWidget {
  const NewEventView({super.key});

  @override
  State<NewEventView> createState() => _NewEventViewState();
}

class _NewEventViewState extends State<NewEventView> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay(hour: 8, minute: 0);
  String _selectedLocation = 'Jesus Green';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use Scaffold's native FAB feature. It will NEVER be covered by the navbar.
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildActionButton(
            icon: Icons.close_rounded,
            iconColor: Colors.redAccent,
            onTap: () {
              // TODO: make it go back to calendar view
              Navigator.pop(context);
            },
          ),
          const SizedBox(width: 12),
          _buildActionButton(
            icon: Icons.check_rounded,
            iconColor: Colors.greenAccent,
            onTap: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: SafeArea(
        // Wrap the entire body in a ScrollView to prevent Bottom Overflow on smaller devices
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
                selectedDate: _selectedDate,
                onDateChanged: (newDate) {
                  setState(() {
                    _selectedDate = newDate;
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
                      selectedLocation: _selectedLocation,
                      onLocationChanged: (newLocation) {
                        setState(() {
                          _selectedLocation = newLocation;
                        });
                      },
                    ),
                    const SizedBox(height: 12), 
                    
                    BarScoreChart(
                      selectedDate: _selectedDate, 
                      selectedTime: _selectedTime,
                      selectedLocation: _selectedLocation,
                    ), 
                    
                    const SizedBox(height: 24),
                    TimePickerWidget(
                      selectedTime: _selectedTime,
                      onTimeChanged: (newTime) {
                        setState(() {
                          _selectedTime = newTime;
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