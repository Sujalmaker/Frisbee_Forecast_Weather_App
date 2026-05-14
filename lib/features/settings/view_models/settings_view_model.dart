import '../models/settings_state.dart';

class SettingsViewModel {
  const SettingsViewModel();

  SettingsState get state => const SettingsState(
    description: 'Preferences and notifications will live here.',
  );
}
