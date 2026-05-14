import 'package:flutter/material.dart';

import 'constants/app_strings.dart';
import 'layout/main_layout.dart';
import 'theme/app_theme.dart';

class FrisbeeApp extends StatelessWidget {
  const FrisbeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appTitle,
      theme: AppTheme.darkTheme,
      home: const MainLayout(),
    );
  }
}
