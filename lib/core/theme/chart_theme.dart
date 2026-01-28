import 'package:flutter/material.dart';

/// Chart theme configuration
class ChartTheme {
  final Color gridColor;
  final Color labelColor;
  final Color tooltipBackground;
  final Color tooltipText;
  final Color primaryColor;
  final List<Color> seriesColors;

  const ChartTheme({
    required this.gridColor,
    required this.labelColor,
    required this.tooltipBackground,
    required this.tooltipText,
    required this.primaryColor,
    required this.seriesColors,
  });

  /// Default chart colors
  static const List<Color> defaultColors = [
    Color(0xFF6750A4), // Primary purple
    Color(0xFF03DAC5), // Teal
    Color(0xFFFF6B6B), // Coral red
    Color(0xFF4ECDC4), // Turquoise
    Color(0xFFFFE66D), // Yellow
    Color(0xFF95E1D3), // Mint
    Color(0xFFF38181), // Salmon
    Color(0xFFAA96DA), // Light purple
    Color(0xFFFCBF49), // Orange
    Color(0xFF00B4D8), // Sky blue
  ];

  /// Light theme
  static const ChartTheme light = ChartTheme(
    gridColor: Color(0xFFE0E0E0),
    labelColor: Color(0xFF666666),
    tooltipBackground: Color(0xFF333333),
    tooltipText: Colors.white,
    primaryColor: Color(0xFF6750A4),
    seriesColors: defaultColors,
  );

  /// Dark theme
  static const ChartTheme dark = ChartTheme(
    gridColor: Color(0xFF404040),
    labelColor: Color(0xFFAAAAAA),
    tooltipBackground: Color(0xFFE0E0E0),
    tooltipText: Color(0xFF333333),
    primaryColor: Color(0xFFD0BCFF),
    seriesColors: defaultColors,
  );

  /// Get theme based on context brightness
  static ChartTheme of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
