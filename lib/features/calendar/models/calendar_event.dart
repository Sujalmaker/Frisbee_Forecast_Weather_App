import 'package:flutter/material.dart';

class CalendarEvent {
  final String location;
  final DateTime date;
  final TimeOfDay time;
  final double temperature;
  final double windDirectionDegrees; // e.g., 45.0 for North-East, 90.0 for East

  const CalendarEvent({
    required this.location,
    required this.date,
    required this.time,
    required this.temperature,
    required this.windDirectionDegrees,
  });

  CalendarEvent copyWith({
    String? location,
    DateTime? date,
    TimeOfDay? time,
    double? temperature,
    double? windDirectionDegrees,
  }) {
    return CalendarEvent(
      location: location ?? this.location,
      date: date ?? this.date,
      time: time ?? this.time,
      temperature: temperature ?? this.temperature,
      windDirectionDegrees: windDirectionDegrees ?? this.windDirectionDegrees,
    );
  }
}