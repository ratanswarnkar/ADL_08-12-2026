import 'package:flutter/material.dart';

/// Utility class for handling test result scoring and display logic
class ResultUtils {
  /// Get color based on score percentage
  static Color getScoreColor(int percent) {
    if (percent >= 80) return Colors.green;
    if (percent >= 60) return Colors.orange;
    return Colors.red;
  }

  /// Get performance text based on score percentage
  static String getPerformanceText(int percent) {
    if (percent >= 80) return 'Great';
    if (percent >= 60) return 'Good';
    return 'Needs\nWork';
  }

  /// Get performance rating text based on percentage
  static String getPerformanceRating(int percent) {
    if (percent >= 80) return 'Excellent';
    if (percent >= 60) return 'Good';
    return 'Poor';
  }

  /// Get gradient colors for score visualization
  static List<Color> getScoreGradientColors(int percent) {
    final baseColor = getScoreColor(percent);
    return [
      baseColor.withValues(alpha:0.8),
      baseColor.withValues(alpha:0.4),
    ];
  }

  /// Check if score is considered passing
  static bool isPassingScore(int percent, {int threshold = 60}) {
    return percent >= threshold;
  }
}