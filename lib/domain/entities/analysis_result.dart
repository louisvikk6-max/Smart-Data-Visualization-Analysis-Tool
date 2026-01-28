/// Statistical analysis results for a numeric column
class StatisticsResult {
  final String columnName;
  final int count;
  final double mean;
  final double median;
  final double? mode;
  final double stdDev;
  final double variance;
  final double min;
  final double max;
  final double range;
  final double q1;
  final double q3;
  final double iqr;
  final double? skewness;
  final double? kurtosis;

  const StatisticsResult({
    required this.columnName,
    required this.count,
    required this.mean,
    required this.median,
    this.mode,
    required this.stdDev,
    required this.variance,
    required this.min,
    required this.max,
    required this.range,
    required this.q1,
    required this.q3,
    required this.iqr,
    this.skewness,
    this.kurtosis,
  });
}

/// Categorical column statistics
class CategoricalStatisticsResult {
  final String columnName;
  final int uniqueCount;
  final Map<String, int> frequencies;
  final String? mostFrequent;
  final int? mostFrequentCount;

  const CategoricalStatisticsResult({
    required this.columnName,
    required this.uniqueCount,
    required this.frequencies,
    this.mostFrequent,
    this.mostFrequentCount,
  });
}

/// Anomaly detected in data
class Anomaly {
  final int rowIndex;
  final String columnName;
  final double value;
  final AnomalyType type;
  final double deviation;

  const Anomaly({
    required this.rowIndex,
    required this.columnName,
    required this.value,
    required this.type,
    required this.deviation,
  });
}

enum AnomalyType {
  low,
  high,
}

/// Correlation matrix between numeric columns
class CorrelationMatrix {
  final List<String> columns;
  final Map<String, Map<String, double>> values;
  final List<CorrelationPair> strongPositive;
  final List<CorrelationPair> strongNegative;

  const CorrelationMatrix({
    required this.columns,
    required this.values,
    required this.strongPositive,
    required this.strongNegative,
  });

  double? getCorrelation(String col1, String col2) {
    return values[col1]?[col2];
  }
}

/// A pair of columns with their correlation
class CorrelationPair {
  final String column1;
  final String column2;
  final double correlation;

  const CorrelationPair({
    required this.column1,
    required this.column2,
    required this.correlation,
  });
}

/// Trend prediction result
class TrendPrediction {
  final double slope;
  final double intercept;
  final double rSquared;
  final List<PredictionPoint> predictions;
  final TrendDirection trendDirection;

  const TrendPrediction({
    required this.slope,
    required this.intercept,
    required this.rSquared,
    required this.predictions,
    required this.trendDirection,
  });

  /// Get predicted value for a given x
  double predict(double x) => slope * x + intercept;
}

/// A predicted data point
class PredictionPoint {
  final double x;
  final double y;
  final double? confidence;

  const PredictionPoint({
    required this.x,
    required this.y,
    this.confidence,
  });
}

enum TrendDirection {
  increasing,
  decreasing,
  stable,
}
