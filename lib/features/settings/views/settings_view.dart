import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/settings_state.dart';
import '../view_models/settings_view_model.dart';

import 'advanced_settings_view.dart';
import 'common.dart';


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

class BasicSettings extends StatelessWidget {
  const BasicSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SettingsViewModel>();
    final state = viewModel.state;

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
                  if (value != null) viewModel.updateTemperatureUnit(value);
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
                  if (value != null) viewModel.updateSpeedUnit(value);
                }
              ) 
            ),
            Divider(color: Color(0xFFF5AAB1)),

            // Notifications
            Text("Notifications", style: subheadingStyle),
            SettingsContainerWidget(
              text: "Upcoming events",
              control: SettingsSwitchWidget(
                value: state.sendEventNotifications,
                onChanged: viewModel.toggleEventNotifications
              )
            ),
            SettingsContainerWidget(
              text: "Forecasts",
              control: SettingsSwitchWidget(
                value: state.sendForecastNotifications,
                onChanged: viewModel.toggleForecastNotifications
              )
            ),
            Divider(color: Color(0xFFF5AAB1)),

            // Home widgets
            Text("Home widgets", style: subheadingStyle),
            SettingsContainerWidget(
              text: "Pollen count",
              control: SettingsSwitchWidget(
                value: state.enablePollenWidget,
                onChanged: viewModel.togglePollenWidget
              )
            ),
            SettingsContainerWidget(
              text: "UV index",
              control: SettingsSwitchWidget(
                value: state.enableUVWidget,
                onChanged: viewModel.toggleUVWidget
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