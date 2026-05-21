import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static const _seedColor = Color(0xFFFF8A3D);
  static const _backgroundColor = Color(0xFF111318);
  static const _surfaceColor = Color(0xFF191C22);

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    ).copyWith(
      surface: _surfaceColor,
      surfaceContainer: const Color(0xFF20242B),
      surfaceContainerHigh: const Color(0xFF272C34),
      onSurfaceVariant: const Color(0xFFBFC6D2),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _backgroundColor,
      dividerColor: colorScheme.onSurfaceVariant,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: _seedColor.withValues(alpha: 0.20),
        height: 76,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? _seedColor : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateColor.resolveWith((_) => Color(0xFFFFFFFF)),
        trackColor: WidgetStateColor.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return selected ? _seedColor : colorScheme.surfaceContainerHigh;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: _seedColor,
        inactiveTrackColor: colorScheme.onSurfaceVariant,
        thumbColor: colorScheme.onSurface,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        inputDecorationTheme: InputDecorationTheme(
          fillColor: _seedColor
        ),
      )
    );
  }
}
