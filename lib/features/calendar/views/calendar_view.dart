import 'dart:math' show pi, cos, sin;

import 'package:flutter/material.dart';

import '../../settings/services/settings_service.dart';
import '../view_models/calendar_view_model.dart';
import 'new_event_view.dart';


import '../models/calendar_event.dart';
import '../../../core/services/unit_conversion.dart';

class CalendarView extends StatelessWidget {
  // Accept the ViewModel through the constructor
  final CalendarViewModel viewModel;
  final SettingsService settingsService;

  const CalendarView({
    super.key,
    required this.viewModel,
    required this.settingsService,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. ListenableBuilder is wrapped cleanly in the body slot
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          return AnimatedBuilder(
            animation: settingsService,
            builder: (context, child) {
              final settings = settingsService.state;
              final state = viewModel.state;

              return Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.event_available_outlined,
                          size: 48,
                          color: Theme.of(context).colorScheme.primary,
                        ), // Icon
                        const SizedBox(height: 16),
                        Text(
                          'Calendar',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                  
                        // if events list is empty then have some text to explain whats going on.
                        if (state.events.isEmpty)
                          Text(
                            'Upcoming games and availability will live here.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ) // Text
                        else
                          // If events exist use the list tile to have them here.
                          ...state.events.asMap().entries.map((entry) {
                            int index = entry.key;
                            CalendarEvent event = entry.value; // Access the structural object fields!
                  
                            //Data Type Conversions:
                            // 1. Format DateTime object into DD/MM/YY string representation
                            String formattedDay = event.date.day.toString().padLeft(2, '0');
                            String formattedMonth = event.date.month.toString().padLeft(2, '0');
                            String formattedYear = event.date.year.toString().substring(2);
                            String dateDisplay = "$formattedDay/$formattedMonth/$formattedYear";
                  
                            // 2. Format TimeOfDay object into HH:mm string representation
                            String formattedHour = event.time.hour.toString().padLeft(2, '0');
                            String formattedMinute = event.time.minute.toString().padLeft(2, '0');
                            String timeDisplay = "$formattedHour:$formattedMinute";
                  
                            final double? parsedTemp = event.temperature;
                            final double? parsedWindDegrees = event.windDirectionDegrees;
                            final double? precip = event.precipitationProbabilityPct;
                            final double? uv = event.uvIndex;
                  
                            final String weatherLabel = precip == null
                                ? '--'
                                : precip < 20 ? 'Clear' : precip < 50 ? 'Cloudy' : 'Rainy';
                            final IconData weatherIcon = precip == null || precip < 20
                                ? Icons.wb_sunny_outlined
                                : precip < 50
                                    ? Icons.cloud_outlined
                                    : Icons.cloudy_snowing;
                            final Color weatherIconColor = precip == null || precip < 20
                                ? Colors.orange
                                : Colors.white70;
                  
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12.0),
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24), // Pill card layout match
                                color: index % 2 == 0
                                    ? const Color(0xFF436B6A).withValues(alpha: 0.5)
                                    : const Color(0xFFF5AAB1).withValues(alpha: 0.17),
                              ),
                              child: Row(
                                children: [
                                  // LEFT COLUMN: Date, Time, Location, weather descriptors
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(dateDisplay, style: const TextStyle(fontWeight: FontWeight.bold)),
                                            const SizedBox(width: 12),
                                            Text(timeDisplay, style: const TextStyle(fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          event.location,
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.65),
                                            fontSize: 13,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Icon(weatherIcon, color: weatherIconColor, size: 36),
                                            const SizedBox(width: 12),
                                            Text('$weatherLabel\n${parsedTemp != null ? UnitConversion.getTemperatureString(parsedTemp, settings) : '--'}'),
                                            const SizedBox(width: 24),
                                            Text(
                                              '${precip != null ? '${precip.toStringAsFixed(0)}%' : '--'} Rain\nUV ${uv != null ? uv.toStringAsFixed(1) : '--'}',
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                  
                                  // RIGHT COLUMN: Beautiful Custom Animated Compass Wind Indicator
                                  Column(
                                    children: [
                                      SizedBox(
                                        width: 48,
                                        height: 48,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            CustomPaint(
                                              size: const Size(48, 48),
                                              painter: _MiniCompassPainter(),
                                            ),
                                            Transform.rotate(
                                              angle: (parsedWindDegrees ?? 0) * (pi / 180),
                                              child: const Icon(Icons.navigation, size: 22, color: Colors.white),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Text('High', style: TextStyle(fontSize: 12)),
                                    ],
                                  ),
                                  
                                  // TRASH CLOSE ACTION BUTTON
                                  GestureDetector(
                                    onTap: () => viewModel.removeEvent(index),
                                    child: const Padding(
                                      padding: EdgeInsets.only(left: 8.0),
                                      child: Icon(Icons.close, size: 18, color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        const SizedBox(height: 16), // Spacing
                      ],
                    ), // Column
                  ),
                ), // Padding
              ); // Center
            },
          ); // AnimatedBuilder
        },
      ), // ListenableBuilder

      // Put the floatingActionButton here in the bottom right.
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Jump to your data input collection screen and await the completed event structure!
          final CalendarEvent? returnedEvent = await Navigator.push<CalendarEvent>(
            context,
            MaterialPageRoute(
              // Replace 'YourInputPageClassName' with the exact class name of your inputs screen view
              builder: (context) => NewEventView(settingsService: settingsService),
            ),
          );

          // If they didn't cancel out, push the rich bundle right into the state track pipeline
          if (returnedEvent != null) {
            viewModel.addEvent(returnedEvent);
          }
        },
        child: const Icon(Icons.add),
      ),
    ); // Scaffold
  }
}

class _MiniCompassPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white24
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final tickPaint = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 8; i++) {
      final angle = i * (pi / 4);
      final p1 = Offset(center.dx + (radius - 5) * cos(angle), center.dy + (radius - 5) * sin(angle));
      final p2 = Offset(center.dx + radius * cos(angle), center.dy + radius * sin(angle));
      canvas.drawLine(p1, p2, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
