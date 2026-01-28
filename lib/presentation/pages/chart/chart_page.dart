import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/chart_providers.dart';
import '../../../domain/entities/chart_data.dart';
import '../../../domain/entities/parsed_data.dart';
import 'widgets/bar_chart_widget.dart';
import 'widgets/line_chart_widget.dart';
import 'widgets/pie_chart_widget.dart';
import 'widgets/scatter_chart_widget.dart';
import 'widgets/radar_chart_widget.dart';

/// Chart page - displays and configures charts
class ChartPage extends ConsumerStatefulWidget {
  const ChartPage({super.key});

  @override
  ConsumerState<ChartPage> createState() => _ChartPageState();
}

class _ChartPageState extends ConsumerState<ChartPage> {
  @override
  void initState() {
    super.initState();
    // Auto-select first recommendation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final recommendations = ref.read(chartRecommendationsProvider);
      if (recommendations.isNotEmpty) {
        _applyRecommendation(recommendations.first);
      }
    });
  }

  void _applyRecommendation(ChartRecommendation rec) {
    ref.read(selectedChartTypeProvider.notifier).state = rec.chartType;
    ref.read(selectedXColumnProvider.notifier).state = rec.xColumn;
    ref.read(selectedYColumnsProvider.notifier).state = rec.yColumns;
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(currentParsedDataProvider);
    final recommendations = ref.watch(chartRecommendationsProvider);
    final chartType = ref.watch(selectedChartTypeProvider);
    final xColumn = ref.watch(selectedXColumnProvider);
    final yColumns = ref.watch(selectedYColumnsProvider);
    final options = ref.watch(chartOptionsProvider);

    if (data == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chart')),
        body: const Center(child: Text('No data available')),
      );
    }

    final chartConfig = ChartConfig(
      type: chartType,
      xColumn: xColumn,
      yColumns: yColumns,
      title: ref.watch(chartTitleProvider),
      showLegend: options.showLegend,
      showGrid: options.showGrid,
      showDots: options.showDots,
      smoothLine: options.smoothLine,
      showArea: options.showArea,
      lineWidth: options.lineWidth,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Visualization'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () => _showOptionsSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: Export/share chart
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Chart type selector
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: ChartType.values
                  .where((t) => t != ChartType.boxPlot && t != ChartType.gauge)
                  .map((type) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_getChartTypeName(type)),
                    selected: chartType == type,
                    onSelected: (selected) {
                      if (selected) {
                        ref.read(selectedChartTypeProvider.notifier).state = type;
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // Recommendations
          if (recommendations.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      recommendations.first.reason,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

          // Chart
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Card(
                child: yColumns.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.show_chart,
                              size: 64,
                              color: Theme.of(context).colorScheme.outline,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Select columns to visualize',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                      )
                    : _buildChart(chartConfig, data),
              ),
            ),
          ),

          // Column selector
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // X axis selector
                if (_needsXAxis(chartType)) ...[
                  Text(
                    'X Axis',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: data.columns.map((col) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(col.name),
                            selected: xColumn == col.name,
                            onSelected: (selected) {
                              ref.read(selectedXColumnProvider.notifier).state =
                                  selected ? col.name : null;
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Y axis selector
                Text(
                  'Values',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: data.numericColumns.map((colName) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(colName),
                          selected: yColumns.contains(colName),
                          onSelected: (selected) {
                            final current = ref.read(selectedYColumnsProvider);
                            if (selected) {
                              ref.read(selectedYColumnsProvider.notifier).state = [
                                ...current,
                                colName,
                              ];
                            } else {
                              ref.read(selectedYColumnsProvider.notifier).state =
                                  current.where((c) => c != colName).toList();
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(ChartConfig config, ParsedData data) {
    switch (config.type) {
      case ChartType.bar:
        return BarChartWidget(config: config, data: data);
      case ChartType.line:
      case ChartType.area:
        return LineChartWidget(
          config: config.copyWith(showArea: config.type == ChartType.area),
          data: data,
        );
      case ChartType.pie:
      case ChartType.donut:
        return PieChartWidget(config: config, data: data);
      case ChartType.scatter:
        return ScatterChartWidget(config: config, data: data);
      case ChartType.radar:
        return RadarChartWidget(config: config, data: data);
      default:
        return Center(
          child: Text('${config.type.name} chart coming soon'),
        );
    }
  }

  bool _needsXAxis(ChartType type) {
    return type != ChartType.radar && type != ChartType.heatmap;
  }

  String _getChartTypeName(ChartType type) {
    switch (type) {
      case ChartType.bar:
        return 'Bar';
      case ChartType.line:
        return 'Line';
      case ChartType.pie:
        return 'Pie';
      case ChartType.donut:
        return 'Donut';
      case ChartType.scatter:
        return 'Scatter';
      case ChartType.radar:
        return 'Radar';
      case ChartType.heatmap:
        return 'Heatmap';
      case ChartType.gauge:
        return 'Gauge';
      case ChartType.boxPlot:
        return 'Box Plot';
      case ChartType.area:
        return 'Area';
    }
  }

  void _showOptionsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, child) {
          final options = ref.watch(chartOptionsProvider);
          final notifier = ref.read(chartOptionsProvider.notifier);

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chart Options',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Show Legend'),
                  value: options.showLegend,
                  onChanged: notifier.setShowLegend,
                ),
                SwitchListTile(
                  title: const Text('Show Grid'),
                  value: options.showGrid,
                  onChanged: notifier.setShowGrid,
                ),
                SwitchListTile(
                  title: const Text('Show Dots'),
                  value: options.showDots,
                  onChanged: notifier.setShowDots,
                ),
                SwitchListTile(
                  title: const Text('Smooth Line'),
                  value: options.smoothLine,
                  onChanged: notifier.setSmoothLine,
                ),
                SwitchListTile(
                  title: const Text('Show Area'),
                  value: options.showArea,
                  onChanged: notifier.setShowArea,
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}
