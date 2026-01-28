import 'package:flutter/material.dart';

/// Chart types supported by the app
enum ChartType {
  bar,
  line,
  pie,
  donut,
  scatter,
  radar,
  heatmap,
  gauge,
  boxPlot,
  area,
}

/// Configuration for a chart
class ChartConfig {
  final ChartType type;
  final String? xColumn;
  final List<String> yColumns;
  final String? title;
  final String? subtitle;
  final bool showLegend;
  final bool showGrid;
  final bool showDots;
  final bool smoothLine;
  final bool showArea;
  final double lineWidth;
  final double? gridInterval;
  final List<Color>? customColors;

  const ChartConfig({
    required this.type,
    this.xColumn,
    required this.yColumns,
    this.title,
    this.subtitle,
    this.showLegend = true,
    this.showGrid = true,
    this.showDots = true,
    this.smoothLine = false,
    this.showArea = false,
    this.lineWidth = 2.0,
    this.gridInterval,
    this.customColors,
  });

  ChartConfig copyWith({
    ChartType? type,
    String? xColumn,
    List<String>? yColumns,
    String? title,
    String? subtitle,
    bool? showLegend,
    bool? showGrid,
    bool? showDots,
    bool? smoothLine,
    bool? showArea,
    double? lineWidth,
    double? gridInterval,
    List<Color>? customColors,
  }) {
    return ChartConfig(
      type: type ?? this.type,
      xColumn: xColumn ?? this.xColumn,
      yColumns: yColumns ?? this.yColumns,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      showLegend: showLegend ?? this.showLegend,
      showGrid: showGrid ?? this.showGrid,
      showDots: showDots ?? this.showDots,
      smoothLine: smoothLine ?? this.smoothLine,
      showArea: showArea ?? this.showArea,
      lineWidth: lineWidth ?? this.lineWidth,
      gridInterval: gridInterval ?? this.gridInterval,
      customColors: customColors ?? this.customColors,
    );
  }
}

/// Data for rendering charts
class ChartData {
  final List<ChartSeries> series;
  final List<String>? xLabels;
  final Range xRange;
  final Range yRange;

  const ChartData({
    required this.series,
    this.xLabels,
    required this.xRange,
    required this.yRange,
  });
}

/// A series of data points
class ChartSeries {
  final String name;
  final List<ChartPoint> points;
  final Color? color;

  const ChartSeries({
    required this.name,
    required this.points,
    this.color,
  });
}

/// A single data point
class ChartPoint {
  final double x;
  final double y;
  final String? label;

  const ChartPoint({
    required this.x,
    required this.y,
    this.label,
  });
}

/// Range of values
class Range {
  final double min;
  final double max;

  const Range({required this.min, required this.max});

  double get span => max - min;
}

/// Chart recommendation with reasoning
class ChartRecommendation {
  final ChartType chartType;
  final int priority;
  final String? xColumn;
  final List<String> yColumns;
  final String reason;

  const ChartRecommendation({
    required this.chartType,
    required this.priority,
    this.xColumn,
    required this.yColumns,
    required this.reason,
  });
}
