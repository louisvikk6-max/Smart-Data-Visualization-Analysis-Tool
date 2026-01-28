/// Distribution type enumeration
enum DistributionType {
  normal,
  leftSkewed,
  rightSkewed,
  uniform,
}

/// Result of distribution analysis for a numeric column
class DistributionResult {
  final String columnName;
  final DistributionType type;
  final double skewness;
  final double kurtosis;
  final List<HistogramBin> histogram;
  final bool isNormal;

  const DistributionResult({
    required this.columnName,
    required this.type,
    required this.skewness,
    required this.kurtosis,
    required this.histogram,
    required this.isNormal,
  });

  /// Get localization key for distribution type
  String get typeKey {
    switch (type) {
      case DistributionType.normal:
        return 'normalDistribution';
      case DistributionType.leftSkewed:
        return 'leftSkewed';
      case DistributionType.rightSkewed:
        return 'rightSkewed';
      case DistributionType.uniform:
        return 'uniform';
    }
  }
}

/// A single bin in a histogram
class HistogramBin {
  final double start;
  final double end;
  final int count;
  final double percent;

  const HistogramBin({
    required this.start,
    required this.end,
    required this.count,
    required this.percent,
  });
}
