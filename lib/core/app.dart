import 'package:flutter/material.dart';

import 'constants/app_strings.dart';
import 'layout/main_layout.dart';
import 'theme/app_theme.dart';
import '../features/settings/services/settings_service.dart';

class FrisbeeApp extends StatelessWidget {
  const FrisbeeApp({
    required this.settingsService,
    super.key,
  });

  final SettingsService settingsService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appTitle,
      theme: AppTheme.darkTheme,
      home: MainLayout(settingsService: settingsService),
    );
  }
}
