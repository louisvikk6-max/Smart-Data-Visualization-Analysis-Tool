import 'dart:math';
import '../../entities/parsed_data.dart';
import '../../entities/categorical_result.dart';

/// Use case for analyzing categorical variables
class AnalyzeCategorical {
  /// Execute categorical analysis on a column
  CategoricalResult execute(ParsedData data, String columnName) {
    final values = data.getColumnValues(columnName);

    // Count frequencies
    final frequencyMap = <String, int>{};
    int validCount = 0;

    for (final value in values) {
      if (value != null && value.toString().trim().isNotEmpty) {
        final strValue = value.toString();
        frequencyMap[strValue] = (frequencyMap[strValue] ?? 0) + 1;
        validCount++;
      }
    }

    // Sort by frequency (descending)
    final sortedEntries = frequencyMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Create frequency list
    final frequencies = sortedEntries.map((entry) {
      return CategoryFrequency(
        value: entry.key,
        count: entry.value,
        percent: validCount > 0 ? (entry.value / validCount) * 100 : 0,
      );
    }).toList();

    // Find mode (most common value)
    final mode = frequencies.isNotEmpty ? frequencies.first.value : null;

    // Calculate entropy
    final entropy = _calculateEntropy(frequencies, validCount);

    return CategoricalResult(
      columnName: columnName,
      uniqueCount: frequencyMap.length,
      totalCount: validCount,
      frequencies: frequencies,
      mode: mode,
      entropy: entropy,
    );
  }

  /// Calculate Shannon entropy
  double _calculateEntropy(List<CategoryFrequency> frequencies, int total) {
    if (total == 0 || frequencies.isEmpty) return 0;

    double entropy = 0;
    for (final freq in frequencies) {
      if (freq.count > 0) {
        final p = freq.count / total;
        entropy -= p * log(p);
      }
    }

    return entropy;
  }
}
