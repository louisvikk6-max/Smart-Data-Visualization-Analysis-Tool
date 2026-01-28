import 'dart:math';
import '../../entities/parsed_data.dart';
import '../../entities/analysis_result.dart';

/// Use case to analyze correlations between numeric columns
class AnalyzeCorrelation {
  /// Calculate correlation matrix for all numeric columns
  CorrelationMatrix execute(ParsedData data) {
    final numericColumns = data.columns
        .where((c) => c.type == ColumnType.numeric)
        .map((c) => c.name)
        .toList();

    if (numericColumns.length < 2) {
      return CorrelationMatrix(
        columns: numericColumns,
        values: {},
        strongPositive: [],
        strongNegative: [],
      );
    }

    final matrix = <String, Map<String, double>>{};

    for (final col1 in numericColumns) {
      matrix[col1] = {};
      for (final col2 in numericColumns) {
        if (col1 == col2) {
          matrix[col1]![col2] = 1.0;
        } else {
          final correlation = _pearsonCorrelation(
            data.getNumericValues(col1),
            data.getNumericValues(col2),
          );
          matrix[col1]![col2] = correlation;
        }
      }
    }

    // Find strong correlations
    final strongPositive = <CorrelationPair>[];
    final strongNegative = <CorrelationPair>[];

    for (int i = 0; i < numericColumns.length; i++) {
      for (int j = i + 1; j < numericColumns.length; j++) {
        final col1 = numericColumns[i];
        final col2 = numericColumns[j];
        final corr = matrix[col1]![col2]!;

        if (corr >= 0.7) {
          strongPositive.add(CorrelationPair(
            column1: col1,
            column2: col2,
            correlation: corr,
          ));
        } else if (corr <= -0.7) {
          strongNegative.add(CorrelationPair(
            column1: col1,
            column2: col2,
            correlation: corr,
          ));
        }
      }
    }

    // Sort by absolute correlation strength
    strongPositive.sort((a, b) => b.correlation.compareTo(a.correlation));
    strongNegative.sort((a, b) => a.correlation.compareTo(b.correlation));

    return CorrelationMatrix(
      columns: numericColumns,
      values: matrix,
      strongPositive: strongPositive,
      strongNegative: strongNegative,
    );
  }

  /// Calculate Pearson correlation coefficient between two columns
  double calculatePairwise(ParsedData data, String col1, String col2) {
    return _pearsonCorrelation(
      data.getNumericValues(col1),
      data.getNumericValues(col2),
    );
  }

  /// Pearson correlation coefficient
  double _pearsonCorrelation(List<double> x, List<double> y) {
    if (x.length != y.length || x.isEmpty) {
      return double.nan;
    }

    final n = x.length;
    final meanX = x.reduce((a, b) => a + b) / n;
    final meanY = y.reduce((a, b) => a + b) / n;

    double numerator = 0;
    double denomX = 0;
    double denomY = 0;

    for (int i = 0; i < n; i++) {
      final dx = x[i] - meanX;
      final dy = y[i] - meanY;
      numerator += dx * dy;
      denomX += dx * dx;
      denomY += dy * dy;
    }

    final denom = sqrt(denomX) * sqrt(denomY);
    if (denom == 0) return 0;

    return numerator / denom;
  }
}
