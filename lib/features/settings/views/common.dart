import 'package:flutter/material.dart';

class SettingsDivider extends StatelessWidget {
  const SettingsDivider({super.key});

  @override Widget build(BuildContext context){
      return Divider(
        color: Color(0xFFF5AAB1)  ,
        height: 24,
      );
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
    final theme = Theme.of(context);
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
              SizedBox(
                width: 140,
                child: Text(
                  text,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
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
    required this.selectedValue,
    this.onSelected,
    super.key
  });

  final List<DropdownMenuEntry<T>> entries;
  final T selectedValue;
  final ValueChanged<T?>? onSelected;

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<T>(
      key: ValueKey<T>(selectedValue),
      initialSelection: selectedValue,
      enableSearch: false,
      requestFocusOnTap: false,
      width: 122,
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
