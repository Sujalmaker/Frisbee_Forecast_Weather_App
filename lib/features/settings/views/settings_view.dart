import 'package:flutter/material.dart';

import '../view_models/settings_view_model.dart';

import 'advanced_settings_view.dart';
import 'common.dart';

enum TemperatureUnit {
  celsius,
  farenheit,
  kelvin
}

enum SpeedUnit {
  mph,
  kmph,
}

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) {
        return MaterialPageRoute(builder: (context) {
          return const BasicSettings();
        });
      },
    );
  }
}

class BasicSettings extends StatefulWidget {
  const BasicSettings({super.key});

  @override
  State<StatefulWidget> createState() => _SettingsState();
}

class _SettingsState extends State<BasicSettings> {

  TemperatureUnit temperatureUnit = .celsius;
  SpeedUnit speedUnit = .mph;

  bool sendEventNotifications = true;
  bool sendForecastNotifications = false;
  bool enablePollenWidget = false;
  bool enableUVWidget = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF222222),
      body: Padding(
        padding: const EdgeInsetsGeometry.fromLTRB(30,80,30,15),
        child: ListView(
          children: [
            Text("Settings", style: headingStyle),
            Text("Units", style: subheadingStyle),
            SettingsContainerWidget(
              text: "Temperature",
              control: SettingsDropdownWidget<TemperatureUnit>(
                entries: [
                  DropdownMenuEntry(value: .celsius, label: "°C"),
                  DropdownMenuEntry(value: .farenheit, label: "°F"),
                  DropdownMenuEntry(value: .kelvin, label: "K")
                ],
                onSelected: (value) {
                  if (value != null) {
                    setState(() {
                      temperatureUnit = value;
                    });
                  }
                }
              ) 
            ),
            SettingsContainerWidget(
              text: "Speed",
              control: SettingsDropdownWidget<SpeedUnit>(
                entries: [
                  DropdownMenuEntry(value: .mph, label: "mph"),
                  DropdownMenuEntry(value: .kmph, label: "kmph"),
                ],
                onSelected: (value) {
                  if (value != null) {
                    setState(() {
                      speedUnit = value;
                    });
                  }
                }
              ) 
            ),
            Divider(color: Color(0xFFF5AAB1)),

            // Notifications
            Text("Notifications", style: subheadingStyle),
            SettingsContainerWidget(
              text: "Upcoming events",
              control: SettingsSwitchWidget(
                value: sendEventNotifications,
                onChanged: (value) {
                  setState(() {
                    sendEventNotifications = value;
                  });
                }
              )
            ),
            SettingsContainerWidget(
              text: "Forecasts",
              control: SettingsSwitchWidget(
                value: sendForecastNotifications,
                onChanged: (value) {
                  setState(() {
                    sendForecastNotifications = value;
                  });
                }
              )
            ),
            Divider(color: Color(0xFFF5AAB1)),

            // Home widgets
            Text("Home widgets", style: subheadingStyle),
            SettingsContainerWidget(
              text: "Pollen count",
              control: SettingsSwitchWidget(
                value: enablePollenWidget,
                onChanged: (value) {
                  setState(() {
                    enablePollenWidget = value;
                  });
                }
              )
            ),
            SettingsContainerWidget(
              text: "UV index",
              control: SettingsSwitchWidget(
                value: enableUVWidget,
                onChanged: (value) {
                  setState(() {
                    enableUVWidget = value;
                  });
                }
              )
            ),
            Divider(color: Color(0xFFF5AAB1)),

            _SettingsAdvancedButtonWidget()
          ]
        )
      )
    );
  }
}


class _SettingsAdvancedButtonWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4.0, horizontal: 0.0),
      color: const Color(0xFF403A3A),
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
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white
                  )),
                Icon(Icons.arrow_right, size: 30),
              ],
            )
          )
        ),
        onTap: () {
          Navigator.push(
            context,
            SlideRightRoute(
              page: AdvancedSettingsView()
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