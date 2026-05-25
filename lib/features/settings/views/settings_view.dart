import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/settings_state.dart';
import '../services/settings_service.dart';

import 'advanced_settings_view.dart';
import 'common.dart';


class SettingsView extends StatelessWidget {
  const SettingsView({
    required this.settingsService,
    super.key,
  });

  final SettingsService settingsService;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.copyWith(
          displayLarge: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 64,
            fontWeight: FontWeight(800),
          ),
          displaySmall: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 36,
            fontWeight: FontWeight(800)
          ),
          titleLarge: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight(600)
          ),
          bodyLarge: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.normal
          ),
          labelMedium: GoogleFonts.inter(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 14
          )
        )
      ),
      child: Navigator(
        onGenerateRoute: (settings) {
          return MaterialPageRoute(builder: (context) {
            return BasicSettings(settingsService: settingsService);
          });
        },
      ),
    );
  }
}

class BasicSettings extends StatelessWidget {
  const BasicSettings({
    required this.settingsService,
    super.key,
  });

  final SettingsService settingsService;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: settingsService,
      builder: (context, child) {
        final state = settingsService.state;

        return Scaffold(
          body: Padding(
            padding: const EdgeInsetsGeometry.fromLTRB(30, 80, 30, 15),
            child: ListView(
              children: [
                Text("Settings", style: theme.textTheme.displayLarge),
                SettingsDivider(),
                Text("Units", style: theme.textTheme.titleLarge),
                SettingsContainerWidget(
                  text: "Temperature",
                  control: SettingsDropdownWidget<TemperatureUnit>(
                    entries: [
                      DropdownMenuEntry(value: .celsius, label: "°C"),
                      DropdownMenuEntry(value: .farenheit, label: "°F"),
                    ],
                    selectedValue: state.temperatureUnit,
                    onSelected: (value) {
                      if (value != null) {
                        settingsService.updateTemperatureUnit(value);
                      }
                    },
                  ),
                ),
                SettingsContainerWidget(
                  text: "Speed",
                  control: SettingsDropdownWidget<SpeedUnit>(
                    entries: [
                      DropdownMenuEntry(value: .mph, label: "mph"),
                      DropdownMenuEntry(value: .kmph, label: "kmph"),
                    ],
                    selectedValue: state.speedUnit,
                    onSelected: (value) {
                      if (value != null) {
                        settingsService.updateSpeedUnit(value);
                      }
                    },
                  ),
                ),
                SettingsDivider(),
                Text("Notifications", style: theme.textTheme.titleLarge),
                SettingsContainerWidget(
                  text: "Upcoming events",
                  control: Switch(
                    value: state.sendEventNotifications,
                    onChanged: settingsService.toggleEventNotifications,
                  ),
                ),
                SettingsContainerWidget(
                  text: "Forecasts",
                  control: Switch(
                    value: state.sendForecastNotifications,
                    onChanged: settingsService.toggleForecastNotifications,
                  ),
                ),
                SettingsDivider(),
                Text("Home widgets", style: theme.textTheme.titleLarge),
                SettingsContainerWidget(
                  text: "Pollen count",
                  control: Switch(
                    value: false,
                    onChanged: null, // disable pollen widget toggle since its not implemented
                    inactiveThumbColor: theme.colorScheme.surfaceContainer,
                  ),
                ),
                SettingsContainerWidget(
                  text: "UV index",
                  control: Switch(
                    value: state.enableUVWidget,
                    onChanged: settingsService.toggleUVWidget,
                  ),
                ),
                SettingsDivider(),
                _SettingsAdvancedButtonWidget(settingsService: settingsService),
              ],
            ),
          ),
        );
      },
    );
  }
}


class _SettingsAdvancedButtonWidget extends StatelessWidget {
  const _SettingsAdvancedButtonWidget({
    required this.settingsService,
  });

  final SettingsService settingsService;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4.0, horizontal: 0.0),
      color: theme.colorScheme.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        child: SizedBox(
          height: 54,
          child: Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  "Advanced",
                  style: theme.textTheme.bodyLarge),
                Icon(Icons.arrow_right, size: 30),
              ],
            )
          )
        ),
        onTap: () {
          Navigator.push(
            context,
            SlideRightRoute(
              page: AdvancedSettingsView(settingsService: settingsService)
            )
          );
        },
      )
    );
  }
}

class SlideRightRoute extends PageRouteBuilder {
  final Widget page;

  SlideRightRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOut;

            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            var offsetAnimation = animation.drive(tween);

            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        );
}
