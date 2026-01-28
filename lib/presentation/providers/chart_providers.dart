import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/parsed_data.dart';
import '../../domain/entities/chart_data.dart';
import '../../domain/usecases/chart/recommend_chart.dart';

/// Provider for the current parsed data being analyzed
final currentParsedDataProvider = StateProvider<ParsedData?>((ref) => null);

/// Provider for chart recommendations
final chartRecommendationsProvider = Provider<List<ChartRecommendation>>((ref) {
  final data = ref.watch(currentParsedDataProvider);
  if (data == null) return [];

  final recommender = RecommendChart();
  return recommender.execute(data);
});

/// Provider for the selected chart configuration
final selectedChartConfigProvider = StateProvider<ChartConfig?>((ref) => null);

/// Provider for chart type selection
final selectedChartTypeProvider = StateProvider<ChartType>((ref) => ChartType.bar);

/// Provider for X column selection
final selectedXColumnProvider = StateProvider<String?>((ref) => null);

/// Provider for Y columns selection (multiple)
final selectedYColumnsProvider = StateProvider<List<String>>((ref) => []);

/// Provider for chart title
final chartTitleProvider = StateProvider<String?>((ref) => null);

/// Combined chart config provider
final currentChartConfigProvider = Provider<ChartConfig?>((ref) {
  final chartType = ref.watch(selectedChartTypeProvider);
  final xColumn = ref.watch(selectedXColumnProvider);
  final yColumns = ref.watch(selectedYColumnsProvider);
  final title = ref.watch(chartTitleProvider);

  if (yColumns.isEmpty) return null;

  return ChartConfig(
    type: chartType,
    xColumn: xColumn,
    yColumns: yColumns,
    title: title,
    showLegend: true,
    showGrid: true,
    showDots: true,
    smoothLine: false,
    showArea: false,
  );
});

/// Provider for chart config options
final chartOptionsProvider = StateNotifierProvider<ChartOptionsNotifier, ChartOptions>((ref) {
  return ChartOptionsNotifier();
});

class ChartOptions {
  final bool showLegend;
  final bool showGrid;
  final bool showDots;
  final bool smoothLine;
  final bool showArea;
  final double lineWidth;

  const ChartOptions({
    this.showLegend = true,
    this.showGrid = true,
    this.showDots = true,
    this.smoothLine = false,
    this.showArea = false,
    this.lineWidth = 2.0,
  });

  ChartOptions copyWith({
    bool? showLegend,
    bool? showGrid,
    bool? showDots,
    bool? smoothLine,
    bool? showArea,
    double? lineWidth,
  }) {
    return ChartOptions(
      showLegend: showLegend ?? this.showLegend,
      showGrid: showGrid ?? this.showGrid,
      showDots: showDots ?? this.showDots,
      smoothLine: smoothLine ?? this.smoothLine,
      showArea: showArea ?? this.showArea,
      lineWidth: lineWidth ?? this.lineWidth,
    );
  }
}

class ChartOptionsNotifier extends StateNotifier<ChartOptions> {
  ChartOptionsNotifier() : super(const ChartOptions());

  void setShowLegend(bool value) => state = state.copyWith(showLegend: value);
  void setShowGrid(bool value) => state = state.copyWith(showGrid: value);
  void setShowDots(bool value) => state = state.copyWith(showDots: value);
  void setSmoothLine(bool value) => state = state.copyWith(smoothLine: value);
  void setShowArea(bool value) => state = state.copyWith(showArea: value);
  void setLineWidth(double value) => state = state.copyWith(lineWidth: value);
}
