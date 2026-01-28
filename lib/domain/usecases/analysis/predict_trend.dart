import 'dart:math';
import '../../entities/parsed_data.dart';
import '../../entities/analysis_result.dart';

/// Use case to predict trends using linear regression
class PredictTrend {
  /// Perform linear regression and predict future values
  TrendPrediction execute(
    ParsedData data,
    String xColumn,
    String yColumn, {
    int periodsToPredict = 5,
  }) {
    final xValues = data.getNumericValues(xColumn);
    final yValues = data.getNumericValues(yColumn);

    if (xValues.length != yValues.length || xValues.length < 2) {
      throw ArgumentError('Insufficient data for trend prediction');
    }

    // Calculate linear regression using least squares
    final regression = _linearRegression(xValues, yValues);
    final slope = regression['slope']!;
    final intercept = regression['intercept']!;

    // Calculate R-squared
    final rSquared = _calculateRSquared(xValues, yValues, slope, intercept);

    // Generate predictions
    final predictions = <PredictionPoint>[];
    final lastX = xValues.reduce(max);
    final xStep = xValues.length > 1
        ? (xValues.reduce(max) - xValues.reduce(min)) / (xValues.length - 1)
        : 1.0;

    for (int i = 1; i <= periodsToPredict; i++) {
      final futureX = lastX + (xStep * i);
      final predictedY = slope * futureX + intercept;

      // Calculate prediction confidence (decreases with distance)
      final confidence = max(0.0, 1.0 - (i * 0.1));

      predictions.add(PredictionPoint(
        x: futureX,
        y: predictedY,
        confidence: confidence,
      ));
    }

    // Determine trend direction
    TrendDirection direction;
    if (slope.abs() < 0.001) {
      direction = TrendDirection.stable;
    } else if (slope > 0) {
      direction = TrendDirection.increasing;
    } else {
      direction = TrendDirection.decreasing;
    }

    return TrendPrediction(
      slope: slope,
      intercept: intercept,
      rSquared: rSquared,
      predictions: predictions,
      trendDirection: direction,
    );
  }

  /// Perform simple linear regression with row index as X
  TrendPrediction executeWithIndex(
    ParsedData data,
    String yColumn, {
    int periodsToPredict = 5,
  }) {
    final yValues = data.getNumericValues(yColumn);
    final xValues = List.generate(yValues.length, (i) => i.toDouble());

    if (yValues.length < 2) {
      throw ArgumentError('Insufficient data for trend prediction');
    }

    final regression = _linearRegression(xValues, yValues);
    final slope = regression['slope']!;
    final intercept = regression['intercept']!;
    final rSquared = _calculateRSquared(xValues, yValues, slope, intercept);

    final predictions = <PredictionPoint>[];
    final lastIndex = yValues.length - 1;

    for (int i = 1; i <= periodsToPredict; i++) {
      final futureX = (lastIndex + i).toDouble();
      final predictedY = slope * futureX + intercept;
      final confidence = max(0.0, 1.0 - (i * 0.1));

      predictions.add(PredictionPoint(
        x: futureX,
        y: predictedY,
        confidence: confidence,
      ));
    }

    TrendDirection direction;
    if (slope.abs() < 0.001) {
      direction = TrendDirection.stable;
    } else if (slope > 0) {
      direction = TrendDirection.increasing;
    } else {
      direction = TrendDirection.decreasing;
    }

    return TrendPrediction(
      slope: slope,
      intercept: intercept,
      rSquared: rSquared,
      predictions: predictions,
      trendDirection: direction,
    );
  }

  /// Linear regression using least squares method
  Map<String, double> _linearRegression(List<double> x, List<double> y) {
    final n = x.length;
    final meanX = x.reduce((a, b) => a + b) / n;
    final meanY = y.reduce((a, b) => a + b) / n;

    double numerator = 0;
    double denominator = 0;

    for (int i = 0; i < n; i++) {
      numerator += (x[i] - meanX) * (y[i] - meanY);
      denominator += (x[i] - meanX) * (x[i] - meanX);
    }

    final slope = denominator != 0 ? numerator / denominator : 0.0;
    final intercept = meanY - slope * meanX;

    return {
      'slope': slope.toDouble(),
      'intercept': intercept.toDouble(),
    };
  }

  /// Calculate R-squared (coefficient of determination)
  double _calculateRSquared(
    List<double> x,
    List<double> y,
    double slope,
    double intercept,
  ) {
    final n = y.length;
    final meanY = y.reduce((a, b) => a + b) / n;

    double ssRes = 0; // Sum of squared residuals
    double ssTot = 0; // Total sum of squares

    for (int i = 0; i < n; i++) {
      final predicted = slope * x[i] + intercept;
      ssRes += pow(y[i] - predicted, 2);
      ssTot += pow(y[i] - meanY, 2);
    }

    if (ssTot == 0) return 1.0; // Perfect fit (all same values)
    return 1 - (ssRes / ssTot);
  }
}
