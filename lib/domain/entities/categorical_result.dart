import 'dart:math';

/// Result of categorical variable analysis
class CategoricalResult {
  final String columnName;
  final int uniqueCount;
  final int totalCount;
  final List<CategoryFrequency> frequencies;
  final String? mode; // Most common value
  final double entropy; // Information entropy

  const CategoricalResult({
    required this.columnName,
    required this.uniqueCount,
    required this.totalCount,
    required this.frequencies,
    required this.mode,
    required this.entropy,
  });

  /// Get top N categories by frequency
  List<CategoryFrequency> topCategories(int n) {
    return frequencies.take(n).toList();
  }

  /// Calculate normalized entropy (0-1)
  double get normalizedEntropy {
    if (uniqueCount <= 1) return 0;
    return entropy / log(uniqueCount);
  }
}

/// Frequency information for a single category value
class CategoryFrequency {
  final String value;
  final int count;
  final double percent;

  const CategoryFrequency({
    required this.value,
    required this.count,
    required this.percent,
  });
}
