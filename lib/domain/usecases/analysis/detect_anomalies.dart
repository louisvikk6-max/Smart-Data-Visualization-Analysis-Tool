import '../../entities/parsed_data.dart';
import '../../entities/analysis_result.dart';

/// Use case to detect anomalies/outliers in numeric data
class DetectAnomalies {
  /// Detect anomalies using the IQR method
  List<Anomaly> execute(ParsedData data, String columnName) {
    final values = data.getNumericValues(columnName);

    if (values.isEmpty) {
      return [];
    }

    final sorted = List<double>.from(values)..sort();

    // Calculate quartiles
    final q1 = _percentile(sorted, 25);
    final q3 = _percentile(sorted, 75);
    final iqr = q3 - q1;

    // Calculate bounds (1.5 * IQR rule)
    final lowerBound = q1 - 1.5 * iqr;
    final upperBound = q3 + 1.5 * iqr;

    final anomalies = <Anomaly>[];

    for (int i = 0; i < data.rows.length; i++) {
      final value = data.rows[i].values[columnName];
      if (value == null || value is! num) continue;

      final numValue = value.toDouble();

      if (numValue < lowerBound) {
        anomalies.add(Anomaly(
          rowIndex: i,
          columnName: columnName,
          value: numValue,
          type: AnomalyType.low,
          deviation: (lowerBound - numValue) / (iqr > 0 ? iqr : 1),
        ));
      } else if (numValue > upperBound) {
        anomalies.add(Anomaly(
          rowIndex: i,
          columnName: columnName,
          value: numValue,
          type: AnomalyType.high,
          deviation: (numValue - upperBound) / (iqr > 0 ? iqr : 1),
        ));
      }
    }

    // Sort by deviation (most extreme first)
    anomalies.sort((a, b) => b.deviation.compareTo(a.deviation));

    return anomalies;
  }

  /// Detect anomalies using Z-score method
  List<Anomaly> executeZScore(
    ParsedData data,
    String columnName, {
    double threshold = 3.0,
  }) {
    final values = data.getNumericValues(columnName);

    if (values.length < 2) {
      return [];
    }

    // Calculate mean and standard deviation
    final mean = values.reduce((a, b) => a + b) / values.length;
    final variance = values.map((v) => (v - mean) * (v - mean)).reduce((a, b) => a + b) / values.length;
    final stdDev = variance > 0 ? variance.sqrt() : 0.0;

    if (stdDev == 0) {
      return []; // All values are the same
    }

    final anomalies = <Anomaly>[];

    for (int i = 0; i < data.rows.length; i++) {
      final value = data.rows[i].values[columnName];
      if (value == null || value is! num) continue;

      final numValue = value.toDouble();
      final zScore = (numValue - mean) / stdDev;

      if (zScore.abs() > threshold) {
        anomalies.add(Anomaly(
          rowIndex: i,
          columnName: columnName,
          value: numValue,
          type: zScore < 0 ? AnomalyType.low : AnomalyType.high,
          deviation: zScore.abs(),
        ));
      }
    }

    anomalies.sort((a, b) => b.deviation.compareTo(a.deviation));

    return anomalies;
  }

  double _percentile(List<double> sorted, int percentile) {
    final index = (percentile / 100) * (sorted.length - 1);
    final lower = sorted[index.floor()];
    final upper = sorted[index.ceil()];
    return lower + (upper - lower) * (index - index.floor());
  }
}

extension on double {
  double sqrt() {
    if (this < 0) return double.nan;
    if (this == 0) return 0;

    double guess = this / 2;
    for (int i = 0; i < 20; i++) {
      guess = (guess + this / guess) / 2;
    }
    return guess;
  }
}
