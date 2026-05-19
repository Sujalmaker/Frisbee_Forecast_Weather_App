import 'package:flutter/material.dart';

import '../../settings/services/settings_service.dart';
import '../view_models/map_view_model.dart';

class MapView extends StatelessWidget {
  const MapView({
    required this.settingsService,
    super.key,
  });

  final SettingsService settingsService;

  @override
  Widget build(BuildContext context) {
    final state = const MapViewModel().state;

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
                  Icons.radar_outlined,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text('Map', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  '${state.description}\nForecast alerts: ${settings.sendForecastNotifications ? 'On' : 'Off'}.',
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
