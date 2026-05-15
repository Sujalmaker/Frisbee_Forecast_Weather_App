import 'package:flutter/material.dart';

import 'common.dart';

class AdvancedSettingsView extends StatelessWidget {
  const AdvancedSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF222222),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(30,110,30,15),
        child: ListView(
          children: [
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.chevron_left, color: Colors.white, size: 32),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                Text(
                  "Advanced",
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight(900),
                    color: Colors.white
                  ),  
                )
              ]
            ),
            Divider(color: Color(0xFFF5AAB1)),
            Row(
              spacing: 8,
              children: [
                Text("Frisbee Score", style: subheadingStyle),
                Tooltip(
                  message: "Frisbee score is calculated by [TODO]",
                  triggerMode: TooltipTriggerMode.tap,
                  preferBelow: false,
                  child: Icon(Icons.help, color: Color(0x55FFFFFF), size: 16),
                )
              ]
            ),
            SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: () {

                },
                style: FilledButton.styleFrom(
                  fixedSize: Size(150, 40),
                  padding: EdgeInsets.symmetric(horizontal: 0.0),
                  backgroundColor: Color(0xFF2C2C2C),
                  overlayColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)
                  )
                ),
                child: Text("Reset to default", style: TextStyle(fontSize: 16, color: Colors.white))
              ),
            ),
            SettingsContainerWidget(
              text: "Temperature",
              control: SettingsSliderWidget(
                onChanged: (value) {
                  
                },
              )
            ),
            SettingsContainerWidget(
              text: "Wind speed",
              control: SettingsSliderWidget(onChanged: (value) {})
            ),
            SettingsContainerWidget(
              text: "Precipitation",
              control: SettingsSliderWidget(onChanged: (value) {})
            ),
            SettingsContainerWidget(
              text: "UV index",
              control: SettingsSliderWidget(onChanged: (value) {})
            ),
            SettingsContainerWidget(
              text: "Pollen count",
              control: SettingsSliderWidget(onChanged: (value) {})
            ),
          ]
        )
      )
    );
  }
  
}