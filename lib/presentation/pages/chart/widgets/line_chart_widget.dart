import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../domain/entities/chart_data.dart';
import '../../../../domain/entities/parsed_data.dart';
import '../../../../core/theme/chart_theme.dart';

/// Line chart widget using fl_chart
class LineChartWidget extends StatelessWidget {
  final ChartConfig config;
  final ParsedData data;

  const LineChartWidget({
    super.key,
    required this.config,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final chartData = _prepareData();
    final theme = ChartTheme.of(context);

    return Column(
      children: [
        if (config.title != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              config.title!,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: config.showGrid,
                  horizontalInterval: (chartData.maxY - chartData.minY) / 5,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: theme.gridColor,
                    strokeWidth: 0.5,
                  ),
                  getDrawingVerticalLine: (value) => FlLine(
                    color: theme.gridColor,
                    strokeWidth: 0.5,
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      interval: (chartData.maxX - chartData.minX) / 5,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            _formatXLabel(value, chartData.xLabels),
                            style: TextStyle(
                              color: theme.labelColor,
                              fontSize: 10,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          _formatNumber(value),
                          style: TextStyle(
                            color: theme.labelColor,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: chartData.minX,
                maxX: chartData.maxX,
                minY: chartData.minY * 0.9,
                maxY: chartData.maxY * 1.1,
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => theme.tooltipBackground,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final seriesName = chartData.seriesNames[spot.barIndex];
                        return LineTooltipItem(
                          '$seriesName\n${spot.y.toStringAsFixed(2)}',
                          TextStyle(color: theme.tooltipText),
                        );
                      }).toList();
                    },
                  ),
                ),
                lineBarsData: chartData.lines,
              ),
              duration: const Duration(milliseconds: 300),
            ),
          ),
        ),
        if (config.showLegend && config.yColumns.length > 1)
          _buildLegend(chartData.seriesNames, theme),
      ],
    );
  }

  _LineChartData _prepareData() {
    final yColumns = config.yColumns;
    final lines = <LineChartBarData>[];
    final seriesNames = <String>[];
    final xLabels = <double, String>{};

    double minX = double.infinity;
    double maxX = double.negativeInfinity;
    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    for (int seriesIndex = 0; seriesIndex < yColumns.length; seriesIndex++) {
      final yCol = yColumns[seriesIndex];
      seriesNames.add(yCol);

      final spots = <FlSpot>[];

      for (int i = 0; i < data.rows.length; i++) {
        final row = data.rows[i];
        final yValue = row.values[yCol];

        if (yValue is num) {
          final x = i.toDouble();
          final y = yValue.toDouble();

          spots.add(FlSpot(x, y));
          xLabels[x] = config.xColumn != null
              ? row.values[config.xColumn]?.toString() ?? '$i'
              : '$i';

          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }

      final color = ChartTheme.defaultColors[seriesIndex % ChartTheme.defaultColors.length];

      lines.add(LineChartBarData(
        spots: spots,
        isCurved: config.smoothLine,
        color: color,
        barWidth: config.lineWidth,
        isStrokeCapRound: true,
        dotData: FlDotData(
          show: config.showDots,
          getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
            radius: 4,
            color: color,
            strokeWidth: 2,
            strokeColor: Colors.white,
          ),
        ),
        belowBarData: config.showArea
            ? BarAreaData(
                show: true,
                color: color.withOpacity(0.2),
              )
            : BarAreaData(show: false),
      ));
    }

    // Handle edge cases
    if (minX == double.infinity) minX = 0;
    if (maxX == double.negativeInfinity) maxX = 10;
    if (minY == double.infinity) minY = 0;
    if (maxY == double.negativeInfinity) maxY = 10;

    return _LineChartData(
      lines: lines,
      seriesNames: seriesNames,
      xLabels: xLabels,
      minX: minX,
      maxX: maxX,
      minY: minY,
      maxY: maxY,
    );
  }

  Widget _buildLegend(List<String> seriesNames, ChartTheme theme) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        children: seriesNames.asMap().entries.map((entry) {
          final index = entry.key;
          final name = entry.value;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 16,
                height: 3,
                decoration: BoxDecoration(
                  color: ChartTheme.defaultColors[index % ChartTheme.defaultColors.length],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 4),
              Text(name, style: TextStyle(fontSize: 12, color: theme.labelColor)),
            ],
          );
        }).toList(),
      ),
    );
  }

  String _formatXLabel(double value, Map<double, String> labels) {
    final label = labels[value.round().toDouble()];
    if (label != null && label.length > 8) {
      return '${label.substring(0, 8)}...';
    }
    return label ?? value.toStringAsFixed(0);
  }

  String _formatNumber(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toStringAsFixed(1);
  }
}

class _LineChartData {
  final List<LineChartBarData> lines;
  final List<String> seriesNames;
  final Map<double, String> xLabels;
  final double minX, maxX, minY, maxY;

  _LineChartData({
    required this.lines,
    required this.seriesNames,
    required this.xLabels,
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
  });
}
