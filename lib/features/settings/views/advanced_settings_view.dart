import 'package:flutter/material.dart';
import 'package:frisbee_forecast/features/settings/models/settings_state.dart';
import 'package:frisbee_forecast/features/settings/view_models/settings_view_model.dart';
import 'package:provider/provider.dart';

import 'common.dart';

class AdvancedSettingsView extends StatelessWidget {
  const AdvancedSettingsView({super.key});

  @override
  Widget build(BuildContext context) {

    final viewModel = context.watch<SettingsViewModel>();
    final state = viewModel.state;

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
                  viewModel.updateScoreTemperatureWeight(.medium);
                  viewModel.updateScoreWindspeedWeight(.high);
                  viewModel.updateScorePrecipitationWeight(.high);
                  viewModel.updateScoreUVWeight(.low);
                  viewModel.updateScorePollenWeight(.disabled);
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
            SizedBox(height: 8),
            SettingsContainerWidget(
              text: "Temperature",
              control: _ScoreSliderWidget(
                key: ValueKey("temperature_slider"), // need to assign value keys here for some reason; otherwise sliders sometimes sync up
                value: state.temperatureWeight,
                onChanged: viewModel.updateScoreTemperatureWeight,
              )
            ),
            SettingsContainerWidget(
              text: "Wind speed",
              control: _ScoreSliderWidget(
                key: ValueKey("windspeed_slider"),
                value: state.windspeedWeight,
                onChanged: viewModel.updateScoreWindspeedWeight
              )
            ),
            SettingsContainerWidget(
              text: "Precipitation",
              control: _ScoreSliderWidget(
                key: ValueKey("precipitation_slider"),
                value: state.precipitationWeight,
                onChanged: viewModel.updateScorePrecipitationWeight
              )
            ),
            SettingsContainerWidget(
              text: "UV index",
              control: _ScoreSliderWidget(
                key: ValueKey("uv_slider"),
                value: state.uvWeight,
                onChanged: viewModel.updateScoreUVWeight
              )
            ),
            SettingsContainerWidget(
              text: "Pollen count",
              control: _ScoreSliderWidget(
                key: ValueKey("pollen_slider"),
                value: state.pollenWeight,
                onChanged: viewModel.updateScorePollenWeight
              )
            ),
          ]
        )
      )
    );
  }
}

class _ScoreSliderWidget extends StatelessWidget {
  const _ScoreSliderWidget({required this.value, required this.onChanged, super.key});

  final FrisbeeScoreSliderWeight value;
  final void Function(FrisbeeScoreSliderWeight) onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Slider(
        value: value.index.toDouble(),
        label: capitalise(value.name),
        min: 0,
        max: FrisbeeScoreSliderWeight.values.length - 1,
        divisions: FrisbeeScoreSliderWeight.values.length - 1,
        showValueIndicator: ShowValueIndicator.onDrag,
        thumbColor: Color(0xFFF5AAB1),
        inactiveColor: Colors.white,
        activeColor: Color(0xFFF5AAB1),
        onChanged: (v) => onChanged(FrisbeeScoreSliderWeight.values.elementAt(v.toInt())),
        secondaryActiveColor: Colors.white,
      ),
    );
  }
}

String capitalise(String s) {
  return s.substring(0,1).toUpperCase() + s.substring(1);
}