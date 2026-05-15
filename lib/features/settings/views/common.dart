import 'package:flutter/material.dart';

import '../models/settings_state.dart';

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


class SettingsDivider extends StatelessWidget {
  const SettingsDivider({super.key});

  @override Widget build(BuildContext context) {
    return Divider(color: Color(0xFFF5AAB1));
  }
}

class SettingsContainerWidget extends StatelessWidget {
  const SettingsContainerWidget({
    required this.text,
    required this.control,
    super.key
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
class SettingsDropdownWidget<T> extends StatelessWidget {
  const SettingsDropdownWidget({
    required this.entries,
    this.onSelected,
    super.key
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

class SettingsSwitchWidget extends StatelessWidget {
  const SettingsSwitchWidget({
    required this.value,
    required this.onChanged,
    super.key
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

class SettingsSliderWidget extends StatelessWidget {
  const SettingsSliderWidget({required this.value, this.onChanged, super.key});

  final double value;
  final void Function(double)? onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Slider(
        value: value,
        min: 0,
        // divisions: FrisbeeScoreSliderWeight.values.length - 1,
        // max: FrisbeeScoreSliderWeight.values.length - 1,
        max: 100,
        showValueIndicator: ShowValueIndicator.alwaysVisible,
        thumbColor: Color(0xFFF5AAB1),
        inactiveColor: Colors.white,
        onChanged: onChanged,
      ),
    );
  }
}