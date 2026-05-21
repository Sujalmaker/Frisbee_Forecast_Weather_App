import 'package:flutter/material.dart';
import 'package:frisbee_forecast/features/settings/models/settings_state.dart';
import 'package:frisbee_forecast/features/settings/services/settings_service.dart';

import 'common.dart';

class AdvancedSettingsView extends StatelessWidget {
  const AdvancedSettingsView({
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
            padding: const EdgeInsets.fromLTRB(30, 110, 30, 15),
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
                      style: theme.textTheme.displaySmall,
                    )
                  ]
                ),
                SettingsDivider(),
                Row(
                  spacing: 8,
                  children: [
                    Text("Frisbee Score", style: theme.textTheme.titleLarge),
                    Tooltip(
                      message: "Frisbee score is calculated by taking a weighted sum of the factors below",
                      triggerMode: TooltipTriggerMode.tap,
                      preferBelow: false,
                      child: Icon(Icons.help, color: Color(0x55FFFFFF), size: 16),
                    )
                  ]
                ),
                Text(
                  "Move each slider to change how important it is in determining frisbee score",
                  style: theme.textTheme.labelMedium
                ),
                SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton(
                    onPressed: settingsService.resetScoreWeights,
                    style: FilledButton.styleFrom(
                      fixedSize: Size(150, 40),
                      padding: EdgeInsets.symmetric(horizontal: 0.0),
                      backgroundColor: theme.colorScheme.surfaceContainer,
                      overlayColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)
                      )
                    ),
                    child: Text("Reset to default", style: theme.textTheme.bodyLarge)
                  ),
                ),
                SizedBox(height: 8),
                SettingsContainerWidget(
                  text: "Temperature",
                  control: _ScoreSliderWidget(
                    value: state.temperatureWeight,
                    onChanged: settingsService.updateScoreTemperatureWeight,
                  )
                ),
                SettingsContainerWidget(
                  text: "Wind speed",
                  control: _ScoreSliderWidget(
                    value: state.windspeedWeight,
                    onChanged: settingsService.updateScoreWindspeedWeight
                  )
                ),
                SettingsContainerWidget(
                  text: "Precipitation",
                  control: _ScoreSliderWidget(
                    value: state.precipitationWeight,
                    onChanged: settingsService.updateScorePrecipitationWeight
                  )
                ),
                SettingsContainerWidget(
                  text: "UV index",
                  control: _ScoreSliderWidget(
                    value: state.uvWeight,
                    onChanged: settingsService.updateScoreUVWeight
                  )
                ),
                SettingsContainerWidget(
                  text: "Pollen count",
                  control: _ScoreSliderWidget(
                    value: state.pollenWeight,
                    onChanged: settingsService.updateScorePollenWeight
                  )
                ),
              ]
            )
          )
        );
      },
    );
  }
}

class _ScoreSliderWidget extends StatelessWidget {
  const _ScoreSliderWidget({
    required this.value,
    required this.onChanged,
  });

  final FrisbeeScoreSliderWeight value;
  final void Function(FrisbeeScoreSliderWeight) onChanged;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 200),
        child: Slider(
          value: value.index.toDouble(),
          label: capitalise(value.name),
          min: 0,
          max: FrisbeeScoreSliderWeight.values.length - 1,
          divisions: FrisbeeScoreSliderWeight.values.length - 1,
          showValueIndicator: ShowValueIndicator.onDrag,
          onChanged: (v) => onChanged(FrisbeeScoreSliderWeight.values.elementAt(v.toInt())),
        ),
      ),
    );
  }
}

String capitalise(String s) {
  return s.substring(0,1).toUpperCase() + s.substring(1);
}
