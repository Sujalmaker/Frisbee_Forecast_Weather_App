import 'package:flutter/material.dart';

import '../../settings/services/settings_service.dart';
import '../view_models/calendar_view_model.dart';
import 'new_event_view.dart';


import 'package:flutter/material.dart';
import '../models/calendar_event.dart';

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

                          // 3. Safely convert string variables to double layout values for presentation metrics
                          double parsedTemp = event.temperature;
                          double parsedWindDegrees = event.windDirectionDegrees;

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
                                          const SizedBox(width: 12),
                                          Text(event.location),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          const Icon(Icons.wb_sunny_outlined, color: Colors.orange, size: 36),
                                          const SizedBox(width: 12),
                                          Text('Sunny\n${parsedTemp.toStringAsFixed(0)}°'),
                                          const SizedBox(width: 24),
                                          const Text('5% Precipitation\nMedium UV'), // Trimmed Pollen entry completely
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // RIGHT COLUMN: Beautiful Custom Animated Compass Wind Indicator
                                Column(
                                  children: [
                                    Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        const Icon(Icons.explore_outlined, size: 48, color: Colors.white70), // Compass base dial
                                        // Rotate the arrow icon dynamically based on the parsed wind text value!
                                        Transform.rotate(
                                          angle: parsedWindDegrees * (3.141592653589793 / 180), // Converts degrees to radians
                                          child: const Icon(Icons.navigation, size: 24, color: Colors.white),
                                        ),
                                      ],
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
                ), // Padding
              ); // Center
            },
          ); // AnimatedBuilder
        },
      ), // ListenableBuilder

      // Put the floatingActionButton here in the bottom right.
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // 🚀 Jump to your data input collection screen and await the completed event structure!
          final CalendarEvent? returnedEvent = await Navigator.push<CalendarEvent>(
            context,
            MaterialPageRoute(
              // Put the page name that ezann is working on here
              builder: (context) => const YourInputPageClassName(), 
            ),
          );

          // 🚀 HERE IS WHERE WE CALL ADD EVENT!
          viewModel.addEvent('Match Practice $nextNumber');

          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NewEventView(), 
                            ),
                          );
        },
        child: const Icon(Icons.add),
      ), // FloatingActionButton
    ); // Scaffold
  }
}
