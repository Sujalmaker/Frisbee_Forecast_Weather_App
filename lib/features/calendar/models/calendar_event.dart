import 'package:flutter/material.dart';

class CalendarEvent {
  final String location;
  final DateTime date;
  final TimeOfDay time;
  final double? temperature;
  final double? windDirectionDegrees;
  final double? precipitationProbabilityPct;
  final double? uvIndex;

  const CalendarEvent({
    required this.location,
    required this.date,
    required this.time,
    this.temperature,
    this.windDirectionDegrees,
    this.precipitationProbabilityPct,
    this.uvIndex,
  });

  CalendarEvent copyWith({
    String? location,
    DateTime? date,
    TimeOfDay? time,
    double? temperature,
    double? windDirectionDegrees,
    double? precipitationProbabilityPct,
    double? uvIndex,
  }) {
    return CalendarEvent(
      location: location ?? this.location,
      date: date ?? this.date,
      time: time ?? this.time,
      temperature: temperature ?? this.temperature,
      windDirectionDegrees: windDirectionDegrees ?? this.windDirectionDegrees,
      precipitationProbabilityPct: precipitationProbabilityPct ?? this.precipitationProbabilityPct,
      uvIndex: uvIndex ?? this.uvIndex,
    );
  }
}