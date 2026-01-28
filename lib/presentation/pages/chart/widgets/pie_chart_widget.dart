import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../domain/entities/chart_data.dart';
import '../../../../domain/entities/parsed_data.dart';
import '../../../../core/theme/chart_theme.dart';

/// Pie chart widget using fl_chart
class PieChartWidget extends StatefulWidget {
  final ChartConfig config;
  final ParsedData data;

  const PieChartWidget({
    super.key,
    required this.config,
    required this.data,
  });

  @override
  State<PieChartWidget> createState() => _PieChartWidgetState();
}

class _PieChartWidgetState extends State<PieChartWidget> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final chartData = _prepareData();
    final theme = ChartTheme.of(context);

    return Column(
      children: [
        if (widget.config.title != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.config.title!,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: PieChart(
                  PieChartData(
                    pieTouchData: PieTouchData(
                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              pieTouchResponse == null ||
                              pieTouchResponse.touchedSection == null) {
                            touchedIndex = -1;
                            return;
                          }
                          touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                        });
                      },
                    ),
                    borderData: FlBorderData(show: false),
                    sectionsSpace: 2,
                    centerSpaceRadius: widget.config.type == ChartType.donut ? 60 : 0,
                    sections: _buildSections(chartData, theme),
                  ),
                ),
              ),
              if (widget.config.showLegend)
                Expanded(
                  flex: 2,
                  child: _buildLegend(chartData, theme),
                ),
            ],
          ),
        ),
      ],
    );
  }

  _PieChartData _prepareData() {
    final xColumn = widget.config.xColumn;
    final yColumns = widget.config.yColumns;

    if (xColumn == null || yColumns.isEmpty) {
      return _PieChartData(sections: [], total: 0);
    }

    final yCol = yColumns.first;

    // Aggregate by category
    final aggregated = <String, double>{};
    for (final row in widget.data.rows) {
      final category = row.values[xColumn]?.toString() ?? 'Unknown';
      final value = row.values[yCol];
      if (value is num) {
        aggregated[category] = (aggregated[category] ?? 0) + value.toDouble();
      }
    }

    // Sort by value and limit to top 10
    final sortedEntries = aggregated.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topEntries = sortedEntries.take(10).toList();

    // Group remaining as "Other"
    if (sortedEntries.length > 10) {
      final otherSum = sortedEntries
          .skip(10)
          .fold<double>(0, (sum, e) => sum + e.value);
      if (otherSum > 0) {
        topEntries.add(MapEntry('Other', otherSum));
      }
    }

    final total = topEntries.fold<double>(0, (sum, e) => sum + e.value);

    final sections = topEntries.asMap().entries.map((entry) {
      final index = entry.key;
      final category = entry.value.key;
      final value = entry.value.value;
      final percentage = total > 0 ? (value / total * 100) : 0;

      return _PieSection(
        label: category,
        value: value,
        percentage: percentage.toDouble(),
        color: ChartTheme.defaultColors[index % ChartTheme.defaultColors.length],
      );
    }).toList();

    return _PieChartData(sections: sections, total: total);
  }

  List<PieChartSectionData> _buildSections(_PieChartData chartData, ChartTheme theme) {
    return chartData.sections.asMap().entries.map((entry) {
      final index = entry.key;
      final section = entry.value;
      final isTouched = index == touchedIndex;
      final radius = isTouched ? 110.0 : 100.0;
      final fontSize = isTouched ? 14.0 : 12.0;

      return PieChartSectionData(
        color: section.color,
        value: section.value,
        title: '${section.percentage.toStringAsFixed(1)}%',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: const [Shadow(color: Colors.black26, blurRadius: 2)],
        ),
        titlePositionPercentageOffset: 0.6,
      );
    }).toList();
  }

  Widget _buildLegend(_PieChartData chartData, ChartTheme theme) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: chartData.sections.map((section) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: section.color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      section.label,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.labelColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    _formatValue(section.value),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: theme.labelColor,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  String _formatValue(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toStringAsFixed(0);
  }
}

class _PieChartData {
  final List<_PieSection> sections;
  final double total;

  _PieChartData({required this.sections, required this.total});
}

class _PieSection {
  final String label;
  final double value;
  final double percentage;
  final Color color;

  _PieSection({
    required this.label,
    required this.value,
    required this.percentage,
    required this.color,
  });
}
