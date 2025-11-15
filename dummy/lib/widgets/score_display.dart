import 'package:flutter/material.dart';
import 'dart:math' as math;

class ScoreDisplay extends StatelessWidget {
  final double accuracy;

  const ScoreDisplay({
    super.key,
    required this.accuracy,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getAccuracyColor(accuracy);
    final percentage = (accuracy * 100).round();

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            width: 150,
            height: 150,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 150,
                  height: 150,
                  child: CircularProgressIndicator(
                    value: accuracy / 100,
                    strokeWidth: 12,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$percentage%',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                    ),
                    Text(
                      _getScoreLabel(accuracy),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getAccuracyColor(double accuracy) {
    if (accuracy >= 80) return Colors.green;
    if (accuracy >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getScoreLabel(double accuracy) {
    if (accuracy >= 90) return 'Excellent!';
    if (accuracy >= 80) return 'Great!';
    if (accuracy >= 70) return 'Good!';
    if (accuracy >= 60) return 'Keep Trying!';
    return 'Practice More!';
  }
}

