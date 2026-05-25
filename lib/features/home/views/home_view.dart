import 'dart:math' show pi, cos, sin;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../locator.dart';
import '../../../core/repositories/weather_repositories.dart';
import '../../settings/services/settings_service.dart';
import '../view_models/home_view_model.dart';
import '../models/home_summary.dart';
import '../../../core/services/unit_conversion.dart';

class HomeView extends StatelessWidget {
  const HomeView({
    required this.settingsService,
    super.key,
  });

  final SettingsService settingsService;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel(
        repository: locator<WeatherRepository>(),
        settingsService: settingsService,
      ),
      child: _HomeViewContent(settingsService: settingsService),
    );
  }
}

class _HomeViewContent extends StatelessWidget {
  const _HomeViewContent({required this.settingsService});

  final SettingsService settingsService;

  double _getWindAngle(String direction) {
    const directions = ['N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE', 'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW'];
    int index = directions.indexOf(direction);
    return index >= 0 ? index * (pi / 8) : 0.0;
  }

  String _getUvDescription(double uv) {
    if (uv <= 2) return 'Low';
    if (uv <= 5) return 'Moderate';
    if (uv <= 7) return 'High';
    if (uv <= 10) return 'Very High';
    return 'Extreme';
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();

    if (viewModel.isLoading) {
      return const Scaffold(backgroundColor: Color(0xFF161616), body: Center(child: CircularProgressIndicator(color: Colors.white)));
    }
    if (viewModel.errorMessage != null) {
      return Scaffold(backgroundColor: const Color(0xFF161616), body: Center(child: Text(viewModel.errorMessage!, style: const TextStyle(color: Colors.redAccent))));
    }

    final data = viewModel.summaryData!;
    final settings = settingsService.state;
    
    final activeForecast = viewModel.showSevenDay ? data.dailyForecast : data.hourlyForecast;
    final activeWind = viewModel.showSevenDay ? data.dailyWindForecast : data.windForecast;
    final activeTimes = activeForecast.map((f) => f.time).toList();

    final screenWidth = MediaQuery.of(context).size.width;
    const headerStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white);

    return Scaffold(
      backgroundColor: const Color(0xFF161616),
      body: Stack(
        children: [
          SafeArea(
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                child: Column(
                  children: [
                    // TOP SECTION
                    SizedBox(
                      height: 260, 
                      child: Stack(
                        children: [
                          Positioned(top: 0, left: 0, child: Text(UnitConversion.getTemperatureString(data.temperature.toDouble(), settings), style: const TextStyle(fontSize: 76, fontWeight: FontWeight.bold, color: Colors.white, height: 1.0, letterSpacing: -3))),
                          Positioned(top: 95, left: 0, child: Text(data.weatherDescription, style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 16, fontWeight: FontWeight.w500, height: 1.2))),
                          Positioned(top: 12, right: 0, child: Text.rich(TextSpan(children: [TextSpan(text: 'Weekly Average\n', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14, fontWeight: FontWeight.w600, height: 1.4)), TextSpan(text: UnitConversion.getTemperatureString(data.weeklyAverageTemp.toDouble(), settings), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))]), textAlign: TextAlign.end)),
                          Positioned(top: 80, left: 0, right: 0, child: Center(child: _CircularScoreBadge(score: data.frisbeeScore, rating: data.scoreRating))),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0, right: 8.0),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () => viewModel.toggleForecastMode(),
                          child: Icon(
                            viewModel.showSevenDay ? Icons.access_time_filled : Icons.calendar_month, 
                            color: Colors.white, 
                            size: 32
                          ),
                        ),
                      ),
                    ),

                    // FORECAST CARD
                    _GlassCard(
                      gradient: const LinearGradient(colors: [Color(0xFF2F4C4D), Color(0xFF344747)]),
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(viewModel.showSevenDay ? '7-Day Outlook' : '24-Hour Forecast', style: headerStyle),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 165,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.only(left: 20, right: 8),
                              itemCount: activeForecast.length,
                              itemBuilder: (context, index) {
                                return SizedBox(
                                  width: (screenWidth - 40) / 4.5,
                                  child: _ForecastItem(forecast: activeForecast[index], settings: settingsService),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // WIND CARD
                    _GlassCard(
                      gradient: const LinearGradient(colors: [Color(0xFF40383D), Color(0xFF4A4345)]),
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                      child: SizedBox(
                        height: 250,
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [Icon(Icons.air, color: Colors.white, size: 16), SizedBox(width: 6), Text('Wind', style: headerStyle)],
                                  ),
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: 120, height: 120,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        CustomPaint(size: const Size(120, 120), painter: _CompassPainter()),
                                        Transform.rotate(
                                          angle: _getWindAngle(data.windDirection),
                                          child: const Icon(Icons.navigation, color: Colors.white, size: 44),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(data.windDirection, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                                  Text(UnitConversion.getSpeedString(data.windSpeed.toDouble(), settings), style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12, fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                            
                            Container(
                              width: 1,
                              margin: const EdgeInsets.symmetric(horizontal: 16),
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                            
                            Expanded(
                              flex: 6,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center, 
                                children: [
                                  Text(viewModel.showSevenDay ? 'Daily Max Wind' : 'Hourly Forecast', style: headerStyle),
                                  const SizedBox(height: 12),
                                  Expanded(
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: CustomPaint(
                                        painter: _GraphPainter(
                                          values: activeWind.map((speed) => UnitConversion.convertSpeed(speed.toDouble(), settings).round()).toList(),
                                          times: activeTimes,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // TIP CARD 
                    _GlassCard(
                      gradient: const LinearGradient(colors: [Color(0xFF445F3B), Color(0xFF274430)]),
                      padding: const EdgeInsets.all(20),
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(width: 32, height: 32, decoration: BoxDecoration(color: Colors.lightGreen.shade300, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.lightbulb_outline, color: Colors.white, size: 18)),
                                const SizedBox(width: 12),
                                const Text('Pro Tip', style: headerStyle),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(data.tip, style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 15, height: 1.5)),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // UV & HUMIDITY ROW
                    SizedBox(
                      height: 185,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (settings.enableUVWidget)
                            Expanded(
                              child: _GlassCard(
                                gradient: const LinearGradient(colors: [Color(0xFF5B4265), Color(0xFF3D2D44)]),
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: const [Icon(Icons.wb_sunny, color: Colors.white70, size: 18), SizedBox(width: 8), Text('UV Index', style: headerStyle)]
                                    ),
                                    const SizedBox(height: 12),
                                    Text('${data.uvIndex}', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                                    Text(_getUvDescription(data.uvIndex), style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 14, fontWeight: FontWeight.w500)),
                                    
                                    const Spacer(), 
                                    LayoutBuilder(
                                      builder: (context, constraints) {
                                        double uvPercent = (data.uvIndex / 11.0).clamp(0.0, 1.0);
                                        return Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Container(
                                              height: 6,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(3),
                                                gradient: const LinearGradient(
                                                  colors: [Colors.green, Colors.yellow, Colors.orange, Colors.red, Colors.purple],
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              left: constraints.maxWidth * uvPercent - 4,
                                              top: -3,
                                              child: Container(
                                                width: 8, height: 12,
                                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.black26, width: 1)),
                                              ),
                                            )
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (settings.enableUVWidget) const SizedBox(width: 16),
                          
                          Expanded(
                            child: _GlassCard(
                              gradient: const LinearGradient(colors: [Color(0xFF3B5F75), Color(0xFF273F50)]),
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Icon(Icons.water_drop_outlined, color: Colors.white70, size: 18), 
                                      SizedBox(width: 8), 
                                      Text('Humidity', style: headerStyle)
                                    ]
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    '${data.humidity}%', 
                                    style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold), 
                                    textAlign: TextAlign.center
                                  ),
                                  
                                  const Spacer(),
                                  
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      double humPercent = (data.humidity / 100.0).clamp(0.0, 1.0);
                                      return Stack(
                                        children: [
                                          Container(
                                            height: 6,
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(3),
                                              color: Colors.white24, 
                                            ),
                                          ),
                                          Container(
                                            height: 6,
                                            width: constraints.maxWidth * humPercent,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(3),
                                              color: Colors.lightBlueAccent, 
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// PRIVATE WIDGETS

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child, required this.gradient, required this.padding});
  final Widget child;
  final Gradient gradient;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: gradient, 
        borderRadius: BorderRadius.circular(24), 
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35), 
            blurRadius: 16, 
            offset: const Offset(0, 8),
          )
        ]
      ),
      child: child,
    );
  }
}

class _ForecastItem extends StatelessWidget {
  const _ForecastItem({required this.forecast, required this.settings});
  final HourlyForecast forecast;
  final SettingsService settings;

  IconData get icon {
    switch (forecast.iconType) {
      case WeatherIconType.sun:          return Icons.wb_sunny_outlined;
      case WeatherIconType.night:        return Icons.nightlight_round;
      case WeatherIconType.partlyCloudy: return Icons.wb_cloudy;
      case WeatherIconType.cloudy:       return Icons.cloud_outlined;
      case WeatherIconType.rain:         return Icons.cloudy_snowing;
      case WeatherIconType.storm:        return Icons.thunderstorm_outlined;
    }
  }

  Color get iconColor {
    switch (forecast.iconType) {
      case WeatherIconType.sun:          return Colors.amber;
      case WeatherIconType.night:        return const Color(0xFFB0C4DE);
      case WeatherIconType.partlyCloudy: return Colors.white70;
      case WeatherIconType.cloudy:       return Colors.white54;
      case WeatherIconType.rain:         return const Color(0xFF90CAF9);
      case WeatherIconType.storm:        return Colors.white70;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(forecast.time, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        const SizedBox(height: 6),
        Icon(icon, color: iconColor, size: 48),
        const SizedBox(height: 6),
        Text(UnitConversion.getTemperatureString(forecast.temperature.toDouble(), settings.state), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text('${forecast.rainChance}%', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _CircularScoreBadge extends StatelessWidget {
  const _CircularScoreBadge({required this.score, required this.rating});
  final int score;
  final String rating;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150, height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(width: 150, height: 150, child: CircularProgressIndicator(value: score / 10, strokeWidth: 14, strokeCap: StrokeCap.round, backgroundColor: Colors.white.withValues(alpha: 0.2), valueColor: const AlwaysStoppedAnimation(Colors.white))),
          Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$score', style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold, height: 1.0)),
              const SizedBox(height: 4),
              Text('FRISBEE SCORE', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), letterSpacing: 0.8, fontSize: 8, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(rating, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final tickPaint = Paint()..color = Colors.white..strokeWidth = 1.5..strokeCap = StrokeCap.round;
    for (int i = 0; i < 36; i++) {
      final angle = i * (pi / 18);
      final p1 = Offset(center.dx + (radius - 10) * cos(angle), center.dy + (radius - 10) * sin(angle));
      final p2 = Offset(center.dx + radius * cos(angle), center.dy + radius * sin(angle));
      canvas.drawLine(p1, p2, tickPaint);
    }

    final labelRadius = size.width / 2 - 16;
    const labels = ['N', 'E', 'S', 'W'];
    const angles = [-pi / 2, 0.0, pi / 2, pi];
    for (int i = 0; i < 4; i++) {
      final isNorth = labels[i] == 'N';
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            color: isNorth ? Colors.redAccent : Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = center.dx + labelRadius * cos(angles[i]) - tp.width / 2;
      final y = center.dy + labelRadius * sin(angles[i]) - tp.height / 2;
      tp.paint(canvas, Offset(x, y));
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GraphPainter extends CustomPainter {
  const _GraphPainter({required this.values, required this.times});
  final List<int> values;
  final List<String> times;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const double leftLabelOffset = 22.0;
    const double bottomLabelOffset = 18.0;
    final graphWidth = size.width - leftLabelOffset;
    final graphHeight = size.height - bottomLabelOffset;

    final textStyle = TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 9);

    int maxWind = values.reduce((a, b) => a > b ? a : b);
    int maxScale = maxWind <= 15 ? 15 : ((maxWind + 9) ~/ 10) * 10;

    for (int i = 0; i <= 3; i++) {
      final yVal = maxScale - (i * (maxScale ~/ 3));
      final dy = (i / 3) * graphHeight;
      final tp = TextPainter(text: TextSpan(text: '$yVal', style: textStyle), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, Offset(leftLabelOffset - tp.width - 4, dy - tp.height / 2));
    }

    int dataPoints = values.length - 1;
    if (dataPoints <= 0) return;

    int labelInterval = dataPoints >= 12 ? 3 : 1;
    for (int i = labelInterval; i <= dataPoints; i += labelInterval) {
      final dx = leftLabelOffset + (i / dataPoints) * graphWidth;
      final label = times.length > i ? times[i] : '';
      final tp = TextPainter(text: TextSpan(text: label, style: textStyle), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, Offset(dx - tp.width / 2, graphHeight + 4));
    }

    final linePath = Path();
    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = leftLabelOffset + (i / dataPoints) * graphWidth;
      final y = graphHeight - ((values[i] / maxScale) * graphHeight);
      points.add(Offset(x, y));
      i == 0 ? linePath.moveTo(x, y) : linePath.lineTo(x, y);
    }

    final fillPath = Path()..addPath(linePath, Offset.zero)
      ..lineTo(points.last.dx, graphHeight)
      ..lineTo(points.first.dx, graphHeight)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFA9D8DB).withValues(alpha: 0.35),
            const Color(0xFFA9D8DB).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, graphHeight)),
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = const Color(0xFFA9D8DB)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}