import 'package:flutter/material.dart';

import '../../settings/services/settings_service.dart';
import '../view_models/calendar_view_model.dart';
import 'new_event_view.dart';


import 'package:flutter/material.dart';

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
                          String eventText = entry.value;

                          return Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: index % 2 == 0
                                  ? const Color(0xFF436B6A).withValues(alpha: 0.5)
                                  : const Color(0xFFF5AAB1).withValues(alpha: 0.17),
                            ),
                            margin: const EdgeInsets.only(bottom: 12.0),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Date: ,Time:${index + 1}, Location: Jesus Green ',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Icon(Icons.thermostat, size: 10),
                                  const SizedBox(width: 10),
                                  // Click to call the removeEvent function in VM passing the index of the clicked tile.
                                  GestureDetector(
                                    onTap: () => viewModel.removeEvent(index),
                                    child: const Icon(Icons.close, size: 16, color: Colors.red),
                                  ),
                                ],
                              ),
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

      // 2. Put the floatingActionButton down here completely decoupled from the builders
      floatingActionButton: FloatingActionButton(
        
        onPressed: () {
          // Calculate the next number based on how many items are currently in the model
          int nextNumber = viewModel.state.events.length + 1;

          // 🚀 HERE IS WHERE WE CALL ADD EVENT!
          viewModel.addEvent('Match Practice $nextNumber');

          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NewEventView(), 
                            ),
                          );
        },
        child: const Icon(Icons.add)
      ), // ElevatedButton.icon
    ); // Scaffold
  }
}
