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

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      location: json['location'] as String,
      date: DateTime.parse(json['date'] as String),
      time: TimeOfDay(
        hour: json['timeHour'] as int,
        minute: json['timeMinute'] as int,
      ),
      temperature: (json['temperature'] as num?)?.toDouble(),
      windDirectionDegrees: (json['windDirectionDegrees'] as num?)?.toDouble(),
      precipitationProbabilityPct: (json['precipitationProbabilityPct'] as num?)?.toDouble(),
      uvIndex: (json['uvIndex'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'location': location,
    'date': date.toIso8601String(),
    'timeHour': time.hour,
    'timeMinute': time.minute,
    'temperature': temperature,
    'windDirectionDegrees': windDirectionDegrees,
    'precipitationProbabilityPct': precipitationProbabilityPct,
    'uvIndex': uvIndex,
  };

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
