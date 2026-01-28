import 'dart:math';
import '../../entities/parsed_data.dart';
import '../../entities/distribution_result.dart';

/// Use case for analyzing data distribution
class AnalyzeDistribution {
  /// Execute distribution analysis on a numeric column
  DistributionResult execute(ParsedData data, String columnName) {
    final values = data.getNumericValues(columnName);

    if (values.isEmpty) {
      throw ArgumentError('No numeric values found in column $columnName');
    }

    // Calculate statistics
    final n = values.length;
    final mean = values.reduce((a, b) => a + b) / n;

    // Calculate variance and standard deviation
    double sumSquaredDiff = 0;
    double sumCubedDiff = 0;
    double sumFourthDiff = 0;

    for (final value in values) {
      final diff = value - mean;
      sumSquaredDiff += diff * diff;
      sumCubedDiff += diff * diff * diff;
      sumFourthDiff += diff * diff * diff * diff;
    }

    final variance = sumSquaredDiff / n;
    final stdDev = sqrt(variance);

    // Calculate skewness
    final skewness = stdDev > 0
        ? (sumCubedDiff / n) / (stdDev * stdDev * stdDev)
        : 0.0;

    // Calculate kurtosis (excess kurtosis)
    final kurtosis = stdDev > 0
        ? ((sumFourthDiff / n) / (variance * variance)) - 3
        : 0.0;

    // Determine distribution type
    final type = _determineDistributionType(skewness, kurtosis);

    // Check if approximately normal
    final isNormal = skewness.abs() < 0.5 && kurtosis.abs() < 1;

    // Generate histogram
    final histogram = _generateHistogram(values, 10);

    return DistributionResult(
      columnName: columnName,
      type: type,
      skewness: skewness,
      kurtosis: kurtosis,
      histogram: histogram,
      isNormal: isNormal,
    );
  }

  /// Determine distribution type based on skewness and kurtosis
  DistributionType _determineDistributionType(double skewness, double kurtosis) {
    // Check for uniform distribution (low kurtosis, near-zero skewness)
    if (kurtosis < -1 && skewness.abs() < 0.5) {
      return DistributionType.uniform;
    }

    // Check skewness
    if (skewness < -0.5) {
      return DistributionType.leftSkewed;
    } else if (skewness > 0.5) {
      return DistributionType.rightSkewed;
    }

    return DistributionType.normal;
  }

  /// Generate histogram bins
  List<HistogramBin> _generateHistogram(List<double> values, int binCount) {
    if (values.isEmpty) return [];

    final minVal = values.reduce(min);
    final maxVal = values.reduce(max);

    // Handle case where all values are the same
    if (minVal == maxVal) {
      return [
        HistogramBin(
          start: minVal,
          end: maxVal,
          count: values.length,
          percent: 100.0,
        ),
      ];
    }

    final binWidth = (maxVal - minVal) / binCount;
    final bins = List<int>.filled(binCount, 0);

    for (final value in values) {
      int binIndex = ((value - minVal) / binWidth).floor();
      // Handle edge case where value equals maxVal
      if (binIndex >= binCount) binIndex = binCount - 1;
      bins[binIndex]++;
    }

    final total = values.length;
    return List.generate(binCount, (i) {
      return HistogramBin(
        start: minVal + i * binWidth,
        end: minVal + (i + 1) * binWidth,
        count: bins[i],
        percent: (bins[i] / total) * 100,
      );
    });
  }
}
