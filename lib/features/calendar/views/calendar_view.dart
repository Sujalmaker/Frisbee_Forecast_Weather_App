import 'package:flutter/material.dart';

import '../../settings/services/settings_service.dart';
import '../view_models/calendar_view_model.dart';

class CalendarView extends StatelessWidget {
  const CalendarView({
    required this.settingsService,
    super.key,
  });

  final SettingsService settingsService;

  @override
  Widget build(BuildContext context) {
    final state = const CalendarViewModel().state;

    return AnimatedBuilder(
      animation: settingsService,
      builder: (context, child) {
        final settings = settingsService.state;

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
                ),
                const SizedBox(height: 16),
                Text('Calendar', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  '${state.description}\nEvent notifications: ${settings.sendEventNotifications ? 'On' : 'Off'}.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
