import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/parsed_data.dart';
import '../../domain/entities/analysis_result.dart';
import '../../domain/entities/data_quality_result.dart';
import '../../domain/entities/distribution_result.dart';
import '../../domain/entities/categorical_result.dart';
import '../../domain/usecases/analysis/calculate_statistics.dart';
import '../../domain/usecases/analysis/detect_anomalies.dart';
import '../../domain/usecases/analysis/analyze_correlation.dart';
import '../../domain/usecases/analysis/predict_trend.dart';
import '../../domain/usecases/analysis/analyze_data_quality.dart';
import '../../domain/usecases/analysis/analyze_distribution.dart';
import '../../domain/usecases/analysis/analyze_categorical.dart';
import 'chart_providers.dart';

/// Provider for statistics results
final statisticsProvider = FutureProvider.family<StatisticsResult?, String>((ref, columnName) async {
  final data = ref.watch(currentParsedDataProvider);
  if (data == null) return null;

  try {
    final calculator = CalculateStatistics();
    return calculator.execute(data, columnName);
  } catch (e) {
    return null;
  }
});

/// Provider for all statistics
final allStatisticsProvider = FutureProvider<Map<String, StatisticsResult>>((ref) async {
  final data = ref.watch(currentParsedDataProvider);
  if (data == null) return {};

  final calculator = CalculateStatistics();
  final results = <String, StatisticsResult>{};

  for (final colName in data.numericColumns) {
    try {
      results[colName] = calculator.execute(data, colName);
    } catch (e) {
      // Skip columns that can't be analyzed
    }
  }

  return results;
});

/// Provider for anomaly detection
final anomaliesProvider = FutureProvider.family<List<Anomaly>, String>((ref, columnName) async {
  final data = ref.watch(currentParsedDataProvider);
  if (data == null) return [];

  final detector = DetectAnomalies();
  return detector.execute(data, columnName);
});

/// Provider for all anomalies
final allAnomaliesProvider = FutureProvider<Map<String, List<Anomaly>>>((ref) async {
  final data = ref.watch(currentParsedDataProvider);
  if (data == null) return {};

  final detector = DetectAnomalies();
  final results = <String, List<Anomaly>>{};

  for (final colName in data.numericColumns) {
    final anomalies = detector.execute(data, colName);
    if (anomalies.isNotEmpty) {
      results[colName] = anomalies;
    }
  }

  return results;
});

/// Provider for correlation matrix
final correlationMatrixProvider = FutureProvider<CorrelationMatrix?>((ref) async {
  final data = ref.watch(currentParsedDataProvider);
  if (data == null) return null;

  if (data.numericColumns.length < 2) return null;

  final analyzer = AnalyzeCorrelation();
  return analyzer.execute(data);
});

/// Provider for trend prediction
final trendPredictionProvider = FutureProvider.family<TrendPrediction?, String>((ref, columnName) async {
  final data = ref.watch(currentParsedDataProvider);
  if (data == null) return null;

  try {
    final predictor = PredictTrend();
    return predictor.executeWithIndex(data, columnName, periodsToPredict: 5);
  } catch (e) {
    return null;
  }
});

/// Provider for selected column for detailed analysis
final selectedAnalysisColumnProvider = StateProvider<String?>((ref) => null);

/// Provider for data quality analysis
final dataQualityProvider = FutureProvider<DataQualityResult?>((ref) async {
  final data = ref.watch(currentParsedDataProvider);
  if (data == null) return null;

  try {
    final analyzer = AnalyzeDataQuality();
    return analyzer.execute(data);
  } catch (e) {
    return null;
  }
});

/// Provider for distribution analysis of a specific column
final distributionProvider = FutureProvider.family<DistributionResult?, String>((ref, columnName) async {
  final data = ref.watch(currentParsedDataProvider);
  if (data == null) return null;

  try {
    final analyzer = AnalyzeDistribution();
    return analyzer.execute(data, columnName);
  } catch (e) {
    return null;
  }
});

/// Provider for all distributions
final allDistributionsProvider = FutureProvider<Map<String, DistributionResult>>((ref) async {
  final data = ref.watch(currentParsedDataProvider);
  if (data == null) return {};

  final analyzer = AnalyzeDistribution();
  final results = <String, DistributionResult>{};

  for (final colName in data.numericColumns) {
    try {
      results[colName] = analyzer.execute(data, colName);
    } catch (e) {
      // Skip columns that can't be analyzed
    }
  }

  return results;
});

/// Provider for categorical analysis of a specific column
final categoricalProvider = FutureProvider.family<CategoricalResult?, String>((ref, columnName) async {
  final data = ref.watch(currentParsedDataProvider);
  if (data == null) return null;

  try {
    final analyzer = AnalyzeCategorical();
    return analyzer.execute(data, columnName);
  } catch (e) {
    return null;
  }
});

/// Provider for all categorical analyses
final allCategoricalProvider = FutureProvider<Map<String, CategoricalResult>>((ref) async {
  final data = ref.watch(currentParsedDataProvider);
  if (data == null) return {};

  final analyzer = AnalyzeCategorical();
  final results = <String, CategoricalResult>{};

  for (final colName in data.categoricalColumns) {
    try {
      results[colName] = analyzer.execute(data, colName);
    } catch (e) {
      // Skip columns that can't be analyzed
    }
  }

  return results;
});

/// Provider for analysis summary
final analysisSummaryProvider = FutureProvider<AnalysisSummary>((ref) async {
  final data = ref.watch(currentParsedDataProvider);
  if (data == null) {
    return AnalysisSummary(
      totalRows: 0,
      totalColumns: 0,
      numericColumns: 0,
      categoricalColumns: 0,
      anomalyCount: 0,
      insights: [],
    );
  }

  final allStats = await ref.watch(allStatisticsProvider.future);
  final allAnomalies = await ref.watch(allAnomaliesProvider.future);
  final correlation = await ref.watch(correlationMatrixProvider.future);

  final insights = <String>[];
  int totalAnomalies = 0;

  // Count anomalies
  for (final anomalies in allAnomalies.values) {
    totalAnomalies += anomalies.length;
  }
  if (totalAnomalies > 0) {
    insights.add('Found $totalAnomalies potential anomalies in the data');
  }

  // Strong correlations
  if (correlation != null) {
    for (final pair in correlation.strongPositive) {
      insights.add(
        '${pair.column1} and ${pair.column2} are strongly positively correlated (${(pair.correlation * 100).toStringAsFixed(0)}%)',
      );
    }
    for (final pair in correlation.strongNegative) {
      insights.add(
        '${pair.column1} and ${pair.column2} are strongly negatively correlated (${(pair.correlation * 100).toStringAsFixed(0)}%)',
      );
    }
  }

  // Highest variance columns
  if (allStats.isNotEmpty) {
    final sortedByStdDev = allStats.entries.toList()
      ..sort((a, b) => b.value.stdDev.compareTo(a.value.stdDev));

    if (sortedByStdDev.isNotEmpty) {
      insights.add(
        '${sortedByStdDev.first.key} has the highest variability (std dev: ${sortedByStdDev.first.value.stdDev.toStringAsFixed(2)})',
      );
    }
  }

  return AnalysisSummary(
    totalRows: data.rowCount,
    totalColumns: data.columnCount,
    numericColumns: data.numericColumns.length,
    categoricalColumns: data.categoricalColumns.length,
    anomalyCount: totalAnomalies,
    insights: insights,
  );
});

/// Summary of analysis results
class AnalysisSummary {
  final int totalRows;
  final int totalColumns;
  final int numericColumns;
  final int categoricalColumns;
  final int anomalyCount;
  final List<String> insights;

  const AnalysisSummary({
    required this.totalRows,
    required this.totalColumns,
    required this.numericColumns,
    required this.categoricalColumns,
    required this.anomalyCount,
    required this.insights,
  });
}
