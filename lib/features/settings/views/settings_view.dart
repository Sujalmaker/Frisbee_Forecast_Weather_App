import 'package:flutter/material.dart';

import '../view_models/settings_view_model.dart';

enum TemperatureUnit {
  celcius,
  farenheit,
  kelvin
}

enum SpeedUnit {
  mph,
  kmph,
}

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<StatefulWidget> createState() => _SettingsState();
}

class _SettingsState extends State<SettingsView> {

  TemperatureUnit temperatureUnit = .celcius;
  SpeedUnit speedUnit = .mph;

  bool sendEventNotifications = true;
  bool sendForecastNotifications = false;
  bool enablePollenWidget = false;
  bool enableUVWidget = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // TODO: move these into app_theme?
    final headingStyle = TextStyle(
      color: Colors.white,
      fontSize: 64,
      fontWeight: FontWeight(900),
    );
    final subheadingStyle = TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight(900)
    );

    return Scaffold(
      backgroundColor: const Color(0xFF222222),
      body: Padding(
        padding: const EdgeInsetsGeometry.fromLTRB(30,80,30,15),
        child: ListView(
          children: [
            Text("Settings", style: headingStyle),
            Text("Units", style: subheadingStyle),
            _SettingsContainerWidget(
              text: "Temperature",
              control: _SettingsDropdownWidget<TemperatureUnit>(
                entries: [
                  DropdownMenuEntry(value: .celcius, label: "°C"),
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
            _SettingsContainerWidget(
              text: "Speed",
              control: _SettingsDropdownWidget<SpeedUnit>(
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
            _SettingsContainerWidget(
              text: "Upcoming events",
              control: _SettingsSwitchWidget(
                value: sendEventNotifications,
                onChanged: (value) {
                  setState(() {
                    sendEventNotifications = value;
                  });
                }
              )
            ),
            _SettingsContainerWidget(
              text: "Forecasts",
              control: _SettingsSwitchWidget(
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
            _SettingsContainerWidget(
              text: "Pollen count",
              control: _SettingsSwitchWidget(
                value: enablePollenWidget,
                onChanged: (value) {
                  setState(() {
                    enablePollenWidget = value;
                  });
                }
              )
            ),
            _SettingsContainerWidget(
              text: "UV",
              control: _SettingsSwitchWidget(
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

class _SettingsContainerWidget extends StatelessWidget {
  const _SettingsContainerWidget({
    required this.text,
    required this.control,
    }
  );

  // Text label (left)
  final String text;
  // Control widget (right)
  final Widget control;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4.0, horizontal: 0.0),
      color: const Color(0xFF403A3A),
      child: SizedBox(
        height: 54,
        child: Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white
                )),
              control
            ],
          )
        )
      )
    );
  }
}

/// Dropdown widget for settings page
/// Provide a list of entries: the first one will be the default 
class _SettingsDropdownWidget<T> extends StatelessWidget {
  const _SettingsDropdownWidget({
    required this.entries,
    this.onSelected
  });

  final List<DropdownMenuEntry<T>> entries;
  final ValueChanged<T?>? onSelected;

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<T>(
      initialSelection: entries.first.value,
      enableSearch: false,
      requestFocusOnTap: false,
      width: 122,
      textStyle: TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight(500)
      ),
      trailingIcon: Icon(
        Icons.arrow_drop_down,
        color: Colors.white
      ),
      selectedTrailingIcon: Icon(
        Icons.arrow_drop_up,
        color: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        constraints: BoxConstraints.tight(Size.fromHeight(40)),
        filled: true,
        fillColor: Color(0xFFF5AAB1),
        contentPadding: EdgeInsets.symmetric(horizontal: 4),
        hintStyle: TextStyle(color: Colors.white),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none
        ),
      ),
      dropdownMenuEntries: entries,
      onSelected: onSelected,
    );
  }
}

class _SettingsSwitchWidget extends StatelessWidget {
  const _SettingsSwitchWidget({
    required this.value,
    required this.onChanged,
  });

  final ValueChanged<bool> onChanged;
  final bool value;

  @override
  Widget build(BuildContext context) {
    return Switch(
      activeThumbColor: Color(0xFFFFFFFF),
      activeTrackColor: Color(0xFFF5AAB1),
      value: value,
      onChanged: onChanged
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
          
        },
      )
    );
  }
}