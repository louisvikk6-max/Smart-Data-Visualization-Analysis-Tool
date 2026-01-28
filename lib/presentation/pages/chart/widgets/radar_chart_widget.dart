import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../domain/entities/chart_data.dart';
import '../../../../domain/entities/parsed_data.dart';
import '../../../../core/theme/chart_theme.dart';

/// Radar chart widget using fl_chart
class RadarChartWidget extends StatelessWidget {
  final ChartConfig config;
  final ParsedData data;

  const RadarChartWidget({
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
            padding: const EdgeInsets.all(32),
            child: RadarChart(
              RadarChartData(
                dataSets: chartData.dataSets,
                radarBackgroundColor: Colors.transparent,
                borderData: FlBorderData(show: false),
                radarBorderData: BorderSide(
                  color: theme.gridColor,
                  width: 1,
                ),
                titlePositionPercentageOffset: 0.2,
                titleTextStyle: TextStyle(
                  color: theme.labelColor,
                  fontSize: 12,
                ),
                getTitle: (index, angle) {
                  if (index < chartData.axes.length) {
                    return RadarChartTitle(
                      text: _truncateLabel(chartData.axes[index]),
                    );
                  }
                  return const RadarChartTitle(text: '');
                },
                tickCount: 4,
                ticksTextStyle: TextStyle(
                  color: theme.labelColor.withOpacity(0.5),
                  fontSize: 10,
                ),
                tickBorderData: BorderSide(
                  color: theme.gridColor.withOpacity(0.5),
                  width: 0.5,
                ),
                gridBorderData: BorderSide(
                  color: theme.gridColor,
                  width: 0.5,
                ),
              ),
            ),
          ),
        ),
        if (config.showLegend && chartData.seriesNames.length > 1)
          _buildLegend(chartData.seriesNames, theme),
      ],
    );
  }

  _RadarChartData _prepareData() {
    final yColumns = config.yColumns;
    final categoryColumn = config.xColumn;

    if (yColumns.isEmpty) {
      return _RadarChartData(
        dataSets: [],
        axes: [],
        seriesNames: [],
      );
    }

    final axes = yColumns;
    final dataSets = <RadarDataSet>[];
    final seriesNames = <String>[];

    // If we have a category column, create multiple data sets
    if (categoryColumn != null) {
      // Group by category
      final categories = <String>{};
      for (final row in data.rows) {
        final cat = row.values[categoryColumn]?.toString();
        if (cat != null) categories.add(cat);
      }

      // Limit to 5 categories
      final displayCategories = categories.take(5).toList();

      for (int catIndex = 0; catIndex < displayCategories.length; catIndex++) {
        final category = displayCategories[catIndex];
        seriesNames.add(category);

        // Calculate average for each axis in this category
        final entries = <RadarEntry>[];
        for (final axis in axes) {
          final values = data.rows
              .where((r) => r.values[categoryColumn]?.toString() == category)
              .map((r) => r.values[axis])
              .whereType<num>()
              .map((n) => n.toDouble())
              .toList();

          final avg = values.isNotEmpty
              ? values.reduce((a, b) => a + b) / values.length
              : 0.0;

          entries.add(RadarEntry(value: avg));
        }

        final color = ChartTheme.defaultColors[catIndex % ChartTheme.defaultColors.length];
        dataSets.add(RadarDataSet(
          dataEntries: entries,
          fillColor: color.withOpacity(0.2),
          borderColor: color,
          borderWidth: 2,
          entryRadius: 3,
        ));
      }
    } else {
      // Single data set with first row or averages
      seriesNames.add('Values');
      final entries = <RadarEntry>[];

      for (final axis in axes) {
        final values = data.getNumericValues(axis);
        final avg = values.isNotEmpty
            ? values.reduce((a, b) => a + b) / values.length
            : 0.0;
        entries.add(RadarEntry(value: avg));
      }

      dataSets.add(RadarDataSet(
        dataEntries: entries,
        fillColor: ChartTheme.defaultColors[0].withOpacity(0.2),
        borderColor: ChartTheme.defaultColors[0],
        borderWidth: 2,
        entryRadius: 3,
      ));
    }

    return _RadarChartData(
      dataSets: dataSets,
      axes: axes,
      seriesNames: seriesNames,
    );
  }

  Widget _buildLegend(List<String> seriesNames, ChartTheme theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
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
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: ChartTheme.defaultColors[index % ChartTheme.defaultColors.length],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                name,
                style: TextStyle(fontSize: 12, color: theme.labelColor),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  String _truncateLabel(String label) {
    return label.length > 10 ? '${label.substring(0, 10)}...' : label;
  }
}

class _RadarChartData {
  final List<RadarDataSet> dataSets;
  final List<String> axes;
  final List<String> seriesNames;

  _RadarChartData({
    required this.dataSets,
    required this.axes,
    required this.seriesNames,
  });
}
