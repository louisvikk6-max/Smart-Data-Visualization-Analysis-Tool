import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../domain/entities/chart_data.dart';
import '../../../../domain/entities/parsed_data.dart';
import '../../../../core/theme/chart_theme.dart';

/// Scatter chart widget using fl_chart
class ScatterChartWidget extends StatelessWidget {
  final ChartConfig config;
  final ParsedData data;

  const ScatterChartWidget({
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
            child: ScatterChart(
              ScatterChartData(
                minX: chartData.minX - chartData.paddingX,
                maxX: chartData.maxX + chartData.paddingX,
                minY: chartData.minY - chartData.paddingY,
                maxY: chartData.maxY + chartData.paddingY,
                gridData: FlGridData(
                  show: config.showGrid,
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
                    axisNameWidget: Text(
                      config.xColumn ?? 'X',
                      style: TextStyle(color: theme.labelColor, fontSize: 12),
                    ),
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          _formatNumber(value),
                          style: TextStyle(color: theme.labelColor, fontSize: 10),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    axisNameWidget: Text(
                      config.yColumns.isNotEmpty ? config.yColumns.first : 'Y',
                      style: TextStyle(color: theme.labelColor, fontSize: 12),
                    ),
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          _formatNumber(value),
                          style: TextStyle(color: theme.labelColor, fontSize: 10),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(color: theme.gridColor),
                ),
                scatterSpots: chartData.spots,
                scatterTouchData: ScatterTouchData(
                  enabled: true,
                  touchTooltipData: ScatterTouchTooltipData(
                    getTooltipColor: (_) => theme.tooltipBackground,
                    getTooltipItems: (touchedSpot) {
                      return ScatterTooltipItem(
                        '(${touchedSpot.x.toStringAsFixed(2)}, ${touchedSpot.y.toStringAsFixed(2)})',
                        textStyle: TextStyle(color: theme.tooltipText),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  _ScatterChartData _prepareData() {
    final xColumn = config.xColumn;
    final yColumns = config.yColumns;

    if (xColumn == null || yColumns.isEmpty) {
      return _ScatterChartData(
        spots: [],
        minX: 0, maxX: 10,
        minY: 0, maxY: 10,
        paddingX: 1, paddingY: 1,
      );
    }

    final yCol = yColumns.first;
    final spots = <ScatterSpot>[];

    double minX = double.infinity;
    double maxX = double.negativeInfinity;
    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    for (int i = 0; i < data.rows.length; i++) {
      final row = data.rows[i];
      final xValue = row.values[xColumn];
      final yValue = row.values[yCol];

      if (xValue is num && yValue is num) {
        final x = xValue.toDouble();
        final y = yValue.toDouble();

        spots.add(ScatterSpot(
          x,
          y,
          dotPainter: FlDotCirclePainter(
            radius: 6,
            color: ChartTheme.defaultColors[0].withOpacity(0.7),
            strokeWidth: 1,
            strokeColor: ChartTheme.defaultColors[0],
          ),
        ));

        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
    }

    // Handle edge cases
    if (minX == double.infinity) minX = 0;
    if (maxX == double.negativeInfinity) maxX = 10;
    if (minY == double.infinity) minY = 0;
    if (maxY == double.negativeInfinity) maxY = 10;

    final rangeX = maxX - minX;
    final rangeY = maxY - minY;

    return _ScatterChartData(
      spots: spots,
      minX: minX,
      maxX: maxX,
      minY: minY,
      maxY: maxY,
      paddingX: rangeX * 0.1,
      paddingY: rangeY * 0.1,
    );
  }

  String _formatNumber(double value) {
    if (value.abs() >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value.abs() >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toStringAsFixed(1);
  }
}

class _ScatterChartData {
  final List<ScatterSpot> spots;
  final double minX, maxX, minY, maxY;
  final double paddingX, paddingY;

  _ScatterChartData({
    required this.spots,
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    required this.paddingX,
    required this.paddingY,
  });
}
