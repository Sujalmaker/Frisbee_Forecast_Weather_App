import 'package:flutter/material.dart';

import '../../settings/services/settings_service.dart';
import '../view_models/home_view_model.dart';

class HomeView extends StatelessWidget {
  const HomeView({
    required this.settingsService,
    super.key,
  });

  final SettingsService settingsService;

  @override
  Widget build(BuildContext context) {
    final summary = const HomeViewModel().summary;

    return AnimatedBuilder(
      animation: settingsService,
      builder: (context, child) {
        final state = settingsService.state;

        return _FeatureScaffold(
          icon: Icons.wb_sunny_outlined,
          title: summary.headline,
          subtitle:
              '${summary.subheadline}\nUnits: ${state.temperatureUnit.name}, ${state.speedUnit.name}.',
        );
      },
    );
  }
}

class _FeatureScaffold extends StatelessWidget {
  const _FeatureScaffold({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
