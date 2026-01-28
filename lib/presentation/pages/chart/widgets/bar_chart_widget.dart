import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../domain/entities/chart_data.dart';
import '../../../../domain/entities/parsed_data.dart';
import '../../../../core/theme/chart_theme.dart';

/// Bar chart widget using fl_chart
class BarChartWidget extends StatelessWidget {
  final ChartConfig config;
  final ParsedData data;

  const BarChartWidget({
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
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: chartData.maxY * 1.1,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => theme.tooltipBackground,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${chartData.labels[group.x.toInt()]}\n${rod.toY.toStringAsFixed(2)}',
                        TextStyle(color: theme.tooltipText),
                      );
                    },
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
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < chartData.labels.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _truncateLabel(chartData.labels[index]),
                              style: TextStyle(
                                color: theme.labelColor,
                                fontSize: 10,
                              ),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                      reservedSize: 32,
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
                gridData: FlGridData(
                  show: config.showGrid,
                  horizontalInterval: chartData.maxY / 5,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: theme.gridColor,
                    strokeWidth: 0.5,
                  ),
                  drawVerticalLine: false,
                ),
                borderData: FlBorderData(show: false),
                barGroups: chartData.groups,
              ),
            ),
          ),
        ),
        if (config.showLegend && config.yColumns.length > 1)
          _buildLegend(theme),
      ],
    );
  }

  _BarChartData _prepareData() {
    final xColumn = config.xColumn;
    final yColumns = config.yColumns;

    if (xColumn == null || yColumns.isEmpty) {
      return _BarChartData(
        groups: [],
        labels: [],
        maxY: 0,
      );
    }

    final labels = <String>[];
    final groups = <BarChartGroupData>[];
    double maxY = 0;

    // Group by x column values
    final groupedData = <String, List<double>>{};
    for (final row in data.rows) {
      final xValue = row.values[xColumn]?.toString() ?? '';
      if (!groupedData.containsKey(xValue)) {
        groupedData[xValue] = [];
        labels.add(xValue);
      }

      for (final yCol in yColumns) {
        final yValue = row.values[yCol];
        if (yValue is num) {
          if (groupedData[xValue]!.length < yColumns.indexOf(yCol) + 1) {
            groupedData[xValue]!.add(yValue.toDouble());
          } else {
            groupedData[xValue]![yColumns.indexOf(yCol)] += yValue.toDouble();
          }
        }
      }
    }

    // Limit to first 20 categories
    final displayLabels = labels.take(20).toList();

    for (int i = 0; i < displayLabels.length; i++) {
      final label = displayLabels[i];
      final values = groupedData[label] ?? [];

      final rods = <BarChartRodData>[];
      for (int j = 0; j < yColumns.length; j++) {
        final value = j < values.length ? values[j] : 0.0;
        maxY = value > maxY ? value : maxY;

        rods.add(BarChartRodData(
          toY: value,
          color: ChartTheme.defaultColors[j % ChartTheme.defaultColors.length],
          width: 16,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ));
      }

      groups.add(BarChartGroupData(
        x: i,
        barRods: rods,
        barsSpace: 4,
      ));
    }

    return _BarChartData(
      groups: groups,
      labels: displayLabels,
      maxY: maxY,
    );
  }

  Widget _buildLegend(ChartTheme theme) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        children: config.yColumns.asMap().entries.map((entry) {
          final index = entry.key;
          final name = entry.value;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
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

  String _truncateLabel(String label) {
    return label.length > 8 ? '${label.substring(0, 8)}...' : label;
  }

  String _formatNumber(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toStringAsFixed(0);
  }
}

class _BarChartData {
  final List<BarChartGroupData> groups;
  final List<String> labels;
  final double maxY;

  _BarChartData({
    required this.groups,
    required this.labels,
    required this.maxY,
  });
}
