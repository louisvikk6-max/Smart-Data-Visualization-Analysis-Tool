/// Result of data quality analysis
class DataQualityResult {
  final int totalRows;
  final int totalColumns;
  final int duplicateRows;
  final double completenessScore; // 0-100
  final Map<String, ColumnQuality> columnQualities;

  const DataQualityResult({
    required this.totalRows,
    required this.totalColumns,
    required this.duplicateRows,
    required this.completenessScore,
    required this.columnQualities,
  });

  /// Get quality rating based on completeness score
  String get qualityRating {
    if (completenessScore >= 95) return 'excellent';
    if (completenessScore >= 80) return 'good';
    if (completenessScore >= 60) return 'fair';
    return 'poor';
  }

  /// Total missing values across all columns
  int get totalMissingValues {
    return columnQualities.values.fold(0, (sum, col) => sum + col.missingCount);
  }
}

/// Quality metrics for a single column
class ColumnQuality {
  final String columnName;
  final int missingCount;
  final double missingPercent;
  final int uniqueCount;
  final String dataType; // numeric, categorical, datetime, mixed

  const ColumnQuality({
    required this.columnName,
    required this.missingCount,
    required this.missingPercent,
    required this.uniqueCount,
    required this.dataType,
  });
}
