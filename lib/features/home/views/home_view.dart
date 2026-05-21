import 'dart:math' show pi, cos, sin;
import 'package:flutter/material.dart';

import '../models/home_summary.dart';
import '../view_models/home_view_model.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final data = const HomeViewModel().summaryData;

    return Scaffold(
      backgroundColor: const Color(0xFF161616),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(top: 20, bottom: 40),
                      child: Column(
                        children: [
                          // ── TOP SECTION (Absolute Positioning for exact match) ──
                          SizedBox(
                            height: 230, // Fixed height prevents layout shifting
                            child: Stack(
                              children: [
                                // TOP LEFT: Temperature
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  child: Text(
                                    '${data.temperature}°',
                                    style: const TextStyle(
                                      fontSize: 92,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      height: 1.0,
                                      letterSpacing: -3,
                                    ),
                                  ),
                                ),
                                
                                // MID LEFT: Weather Description
                                Positioned(
                                  top: 100, // Sits exactly under the 12°
                                  left: 0,
                                  child: Text(
                                    data.weatherDescription,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                                
                                // TOP RIGHT: Weekly Average
                                Positioned(
                                  top: 12,
                                  right: 0,
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Weekly Average\n',
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.8),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            height: 1.4,
                                          ),
                                        ),
                                        TextSpan(
                                          text: '${data.weeklyAverageTemp}°',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.end,
                                  ),
                                ),

                                // ABSOLUTE CENTER: Frisbee Score Badge
                                Positioned(
                                  top: 48, // Pushed down to sit perfectly between the elements
                                  left: 0,
                                  right: 0,
                                  child: Center(
                                    child: _CircularScoreBadge(
                                      score: data.frisbeeScore,
                                      rating: data.scoreRating,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // FORECAST CARD
                          _GlassCard(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2F4C4D), Color(0xFF344747)],
                            ),
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: data.hourlyForecast
                                  .map((f) => _ForecastItem(forecast: f))
                                  .toList(),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // WIND CARD
                          _GlassCard(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF40383D), Color(0xFF4A4345)],
                            ),
                            padding: const EdgeInsets.symmetric(
                                vertical: 20, horizontal: 0),
                            child: IntrinsicHeight(
                              child: Row(
                                children: [
                                  // ── Compass Side ──────────────────────────
                                  Expanded(
                                    flex: 4,
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: const [
                                            Icon(Icons.air,
                                                color: Colors.white, size: 16),
                                            SizedBox(width: 6),
                                            Text(
                                              'Wind',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        SizedBox(
                                          width: 90,
                                          height: 90,
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              CustomPaint(
                                                size: const Size(90, 90),
                                                painter: _CompassPainter(),
                                              ),
                                              const Positioned(
                                                top: 12,
                                                child: Text(
                                                  'N',
                                                  style: TextStyle(
                                                    color: Colors.redAccent,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                              Transform.rotate(
                                                angle: data.windDirectionAngle,
                                                child: const Icon(
                                                  Icons.navigation,
                                                  color: Colors.white,
                                                  size: 32,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        const Text(
                                          'High',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          '${data.windSpeed} mph',
                                          style: TextStyle(
                                            color: Colors.white
                                                .withValues(alpha: 0.5),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Divider
                                  Container(
                                    width: 1,
                                    color:
                                        Colors.white.withValues(alpha: 0.15),
                                  ),

                                  // ── Graph Side ────────────────────────────
                                  Expanded(
                                    flex: 6,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      child: Column(
                                        children: [
                                          const Text(
                                            'Forecast',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          Expanded(
                                            child: SizedBox(
                                              width: double.infinity,
                                              child: CustomPaint(
                                                painter: _GraphPainter(
                                                  values: data.windForecast,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // TIP CARD
                          _GlassCard(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF445F3B), Color(0xFF274430)],
                            ),
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: Colors.lightGreen.shade300,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.lightbulb_outline,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Tip',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        data.tip,
                                        style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.85),
                                          fontSize: 12,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({
    required this.child,
    required this.gradient,
    required this.padding,
  });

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
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ForecastItem extends StatelessWidget {
  const _ForecastItem({required this.forecast});

  final HourlyForecast forecast;

  IconData get icon {
    switch (forecast.iconType) {
      case WeatherIconType.rain:
        return Icons.cloudy_snowing;
      case WeatherIconType.storm:
        return Icons.thunderstorm_outlined;
      case WeatherIconType.sun:
        return Icons.wb_sunny_outlined;
    }
  }

  Color get iconColor {
    switch (forecast.iconType) {
      case WeatherIconType.sun:
        return Colors.amber;
      default:
        return Colors.white70;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          forecast.time,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Icon(icon, color: iconColor, size: 26),
        const SizedBox(height: 8),
        Text(
          '${forecast.temperature}°',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${forecast.rainChance}%',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CircularScoreBadge extends StatelessWidget {
  const _CircularScoreBadge({
    required this.score,
    required this.rating,
  });

  final int score;
  final String rating;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150, 
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 150,
            height: 150,
            child: CircularProgressIndicator(
              value: score / 10,
              strokeWidth: 14, // Thick stroke to match reference
              strokeCap: StrokeCap.round,
              backgroundColor: Colors.white.withValues(alpha: 0.2), // Prominent track
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '$score',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 60, // Much larger number
                  fontWeight: FontWeight.bold,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'FRISBEE SCORE',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  letterSpacing: 0.8,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                rating,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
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
    final tickPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 36; i++) {
      final angle = i * (pi / 18);
      final innerRadius = radius - 6;
      final p1 = Offset(
        center.dx + innerRadius * cos(angle),
        center.dy + innerRadius * sin(angle),
      );
      final p2 = Offset(
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );
      canvas.drawLine(p1, p2, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GraphPainter extends CustomPainter {
  const _GraphPainter({required this.values});

  final List<int> values;

  @override
  void paint(Canvas canvas, Size size) {
    const double leftLabelOffset = 24.0;
    const double bottomLabelOffset = 20.0;

    final graphWidth = size.width - leftLabelOffset;
    final graphHeight = size.height - bottomLabelOffset;

    final gridPaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final textStyle = TextStyle(
        color: Colors.white.withValues(alpha: 0.5), fontSize: 9);

    for (int i = 0; i <= 6; i++) {
      final yVal = 60 - (i * 10);
      final dy = (i / 6) * graphHeight;

      final tp = TextPainter(
        text: TextSpan(text: '$yVal', style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas,
          Offset(leftLabelOffset - tp.width - 6, dy - tp.height / 2));

      double startX = leftLabelOffset;
      while (startX < size.width) {
        canvas.drawLine(
            Offset(startX, dy), Offset(startX + 4, dy), gridPaint);
        startX += 8;
      }
    }

    for (int i = 1; i <= 6; i++) {
      final dx = leftLabelOffset + (i / 6) * graphWidth;

      double startY = 0;
      while (startY < graphHeight) {
        canvas.drawLine(
            Offset(dx, startY), Offset(dx, startY + 4), gridPaint);
        startY += 8;
      }

      final tp = TextPainter(
        text: TextSpan(text: '+$i:00', style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(dx - tp.width / 2, graphHeight + 6));
    }

    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final x = leftLabelOffset + (i / (values.length - 1)) * graphWidth;
      final y = graphHeight - ((values[i] / 60) * graphHeight);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFA9D8DB)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
