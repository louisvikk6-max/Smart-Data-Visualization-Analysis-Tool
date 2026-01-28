import 'dart:math';
import '../../entities/parsed_data.dart';
import '../../entities/analysis_result.dart';

/// Use case to calculate descriptive statistics
class CalculateStatistics {
  /// Calculate statistics for a numeric column
  StatisticsResult execute(ParsedData data, String columnName) {
    final values = data.getNumericValues(columnName);

    if (values.isEmpty) {
      throw ArgumentError('Column $columnName has no numeric values');
    }

    final sorted = List<double>.from(values)..sort();
    final count = values.length;

    final mean = _calculateMean(values);
    final median = _calculateMedian(sorted);
    final mode = _calculateMode(values);
    final variance = _calculateVariance(values, mean);
    final stdDev = sqrt(variance);

    final minVal = sorted.first;
    final maxVal = sorted.last;
    final range = maxVal - minVal;

    final q1 = _calculatePercentile(sorted, 25);
    final q3 = _calculatePercentile(sorted, 75);
    final iqr = q3 - q1;

    final skewness = _calculateSkewness(values, mean, stdDev);
    final kurtosis = _calculateKurtosis(values, mean, stdDev);

    return StatisticsResult(
      columnName: columnName,
      count: count,
      mean: mean,
      median: median,
      mode: mode,
      stdDev: stdDev,
      variance: variance,
      min: minVal,
      max: maxVal,
      range: range,
      q1: q1,
      q3: q3,
      iqr: iqr,
      skewness: skewness,
      kurtosis: kurtosis,
    );
  }

  /// Calculate statistics for a categorical column
  CategoricalStatisticsResult executeCategorical(
      ParsedData data, String columnName) {
    final values = data.getColumnValues(columnName)
        .where((v) => v != null)
        .map((v) => v.toString())
        .toList();

    if (values.isEmpty) {
      throw ArgumentError('Column $columnName has no values');
    }

    final frequencies = <String, int>{};
    for (final value in values) {
      frequencies[value] = (frequencies[value] ?? 0) + 1;
    }

    String? mostFrequent;
    int? mostFrequentCount;
    frequencies.forEach((key, value) {
      if (mostFrequentCount == null || value > mostFrequentCount!) {
        mostFrequent = key;
        mostFrequentCount = value;
      }
    });

    return CategoricalStatisticsResult(
      columnName: columnName,
      uniqueCount: frequencies.length,
      frequencies: frequencies,
      mostFrequent: mostFrequent,
      mostFrequentCount: mostFrequentCount,
    );
  }

  double _calculateMean(List<double> values) {
    return values.reduce((a, b) => a + b) / values.length;
  }

  double _calculateMedian(List<double> sorted) {
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) {
      return sorted[mid];
    }
    return (sorted[mid - 1] + sorted[mid]) / 2;
  }

  double? _calculateMode(List<double> values) {
    final frequencies = <double, int>{};
    for (final value in values) {
      frequencies[value] = (frequencies[value] ?? 0) + 1;
    }

    double? mode;
    int maxCount = 0;
    frequencies.forEach((value, count) {
      if (count > maxCount) {
        maxCount = count;
        mode = value;
      }
    });

    // No mode if all values appear once
    return maxCount > 1 ? mode : null;
  }

  double _calculateVariance(List<double> values, double mean) {
    final squaredDiffs = values.map((v) => pow(v - mean, 2));
    return squaredDiffs.reduce((a, b) => a + b) / values.length;
  }

  double _calculatePercentile(List<double> sorted, int percentile) {
    final index = (percentile / 100) * (sorted.length - 1);
    final lower = sorted[index.floor()];
    final upper = sorted[index.ceil()];
    return lower + (upper - lower) * (index - index.floor());
  }

  double _calculateSkewness(List<double> values, double mean, double stdDev) {
    if (stdDev == 0) return 0;

    final n = values.length;
    final sum = values.map((v) => pow((v - mean) / stdDev, 3)).reduce((a, b) => a + b);
    return (n / ((n - 1) * (n - 2))) * sum;
  }

  double _calculateKurtosis(List<double> values, double mean, double stdDev) {
    if (stdDev == 0) return 0;

    final n = values.length;
    final sum = values.map((v) => pow((v - mean) / stdDev, 4)).reduce((a, b) => a + b);
    return ((n * (n + 1)) / ((n - 1) * (n - 2) * (n - 3))) * sum -
        (3 * pow(n - 1, 2)) / ((n - 2) * (n - 3));
  }
}
