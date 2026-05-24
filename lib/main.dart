import 'package:flutter/material.dart';
import 'core/app.dart';
import 'locator.dart';
import 'features/settings/services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  setupLocator();

  final settingsService = SettingsService();
  await settingsService.load();

  runApp(FrisbeeApp(settingsService: settingsService));
}
}
