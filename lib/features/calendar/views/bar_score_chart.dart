import 'package:flutter/material.dart';

import '../../../core/services/weather_service.dart';
import '../../../features/map/repositories/field_repository.dart';
import '../../../features/settings/services/settings_service.dart';
import '../../../locator.dart';

class BarScoreChart extends StatefulWidget {
  final DateTime selectedDate;
  final TimeOfDay selectedTime;
  final String selectedLocation;
  final SettingsService settingsService;

  const BarScoreChart({
    super.key,
    required this.selectedDate,
    required this.selectedTime,
    required this.selectedLocation,
    required this.settingsService,
  });

  @override
  State<BarScoreChart> createState() => _BarScoreChartState();
}

class _BarScoreChartState extends State<BarScoreChart> {
  final double _itemWidth = 56.0;
  late ScrollController _scrollController;

  List<double>? _scores;
  bool _loading = false;
  bool _outOfRange = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(initialScrollOffset: 7 * _itemWidth);
    _fetchScores();
  }

  @override
  void didUpdateWidget(BarScoreChart old) {
    super.didUpdateWidget(old);
    if (old.selectedDate != widget.selectedDate ||
        old.selectedLocation != widget.selectedLocation) {
      _fetchScores();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchScores() async {
    final field = FieldRepository.findByName(widget.selectedLocation);
    if (field == null) return;

    if (!WeatherService.isWithinForecastWindow(widget.selectedDate)) {
      if (mounted) {
        setState(() {
          _scores = null;
          _loading = false;
          _outOfRange = true;
        });
      }
      return;
    }

    setState(() {
      _loading = true;
      _outOfRange = false;
    });

    try {
      final scores = await locator<WeatherService>().fetchDayScores(
        field.lat,
        field.lng,
        widget.selectedDate,
        widget.settingsService.state,
      );
      if (mounted) setState(() { _scores = scores; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Color _scoreColor(double score) {
    if (score >= 7) return const Color(0xFF42983A);
    if (score >= 4) return const Color(0xFFBC9C0A);
    return const Color(0xFFC6290D);
  }

  String _scoreLabel(double score) {
    if (score >= 9) return 'Great';
    if (score >= 7) return 'Good';
    if (score >= 4) return 'Fair';
    return 'Poor';
  }

  @override
  Widget build(BuildContext context) {
    if (_outOfRange) {
      return SizedBox(
        height: 140,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Forecast not available for this date.\nWe can only see up to ${WeatherService.forecastHorizonDays} days ahead.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ),
      );
    }

    if (_loading || _scores == null) {
      return const SizedBox(
        height: 140,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return SizedBox(
      height: 140,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.hardEdge,
        itemCount: _scores!.length,
        itemBuilder: (context, index) {
          final time = TimeOfDay(hour: index, minute: 0);
          final score = _scores![index];
          return SizedBox(width: _itemWidth, child: _buildBarColumn(time, score));
        },
      ),
    );
  }

  Widget _buildBarColumn(TimeOfDay time, double score) {
    const double barHeight = 70.0;
    final formattedTime = '${time.hour.toString().padLeft(2, '0')}:00';
    final fillRatio = (score + 1) / 11.0;
    final color = _scoreColor(score);
    final label = _scoreLabel(score);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          formattedTime,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
        ),
        const SizedBox(height: 8),
        Container(
          width: 4,
          height: barHeight,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(2),
          ),
          alignment: Alignment.bottomCenter,
          child: Container(
            width: 4,
            height: barHeight * fillRatio,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 10,
            height: 1.1,
          ),
        ),
      ],
    );
  }
}
