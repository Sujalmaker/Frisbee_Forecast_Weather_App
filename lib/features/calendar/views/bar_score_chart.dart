import 'package:flutter/material.dart';
import 'dart:math';

class BarScoreChart extends StatefulWidget {
  final DateTime selectedDate;
  // --- ADDED missing variables to constructor ---
  final TimeOfDay selectedTime;
  final String selectedLocation; 

  const BarScoreChart({
    super.key, 
    required this.selectedDate,
    required this.selectedTime,
    required this.selectedLocation,
  });

  @override
  State<BarScoreChart> createState() => _BarScoreChartState();
}

class _BarScoreChartState extends State<BarScoreChart> {
  late ScrollController _scrollController;
  final double _itemWidth = 56.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(initialScrollOffset: 7 * _itemWidth);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients && _scrollController.offset == 0.0) {
        _scrollController.jumpTo(7 * _itemWidth);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // --- CHANGED to accept location and factor it into the score ---
  int getFrisbeeScore(DateTime date, TimeOfDay time, String location) {
    // Adding the location's hashcode makes the score dynamically change based on location chosen!
    int seed = date.day + time.hour + location.hashCode;
    var random = Random(seed);
    return random.nextInt(11);
  }

  Color _getScoreColor(int score) {
    if (score >= 7) return const Color(0xFF42983A);
    if (score >= 4) return const Color(0xFFBC9C0A);
    return const Color(0xFFC6290D);
  }

  String _getScoreLabel(int score) {
    if (score >= 9) return 'Great';
    if (score >= 7) return 'Good';
    if (score >= 4) return 'Fair';
    return 'Poor';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.hardEdge, 
        itemCount: 24, 
        itemBuilder: (context, index) {
          final time = TimeOfDay(hour: index, minute: 0);
          // --- CHANGED to pass location into the scoring function ---
          final score = getFrisbeeScore(widget.selectedDate, time, widget.selectedLocation);
          
          return SizedBox(
            width: _itemWidth, 
            child: _buildBarColumn(time, score),
          );
        },
      ),
    );
  }

  Widget _buildBarColumn(TimeOfDay time, int score) {
    const double barHeight = 70.0;
    
    final formattedTime = '${time.hour.toString().padLeft(2, '0')}:00';
    final fillRatio = (score+1) / 11.0; 
    final color = _getScoreColor(score);
    final label = _getScoreLabel(score);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          formattedTime,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 12,
          ),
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
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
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