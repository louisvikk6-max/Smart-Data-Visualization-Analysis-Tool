import 'package:hive/hive.dart';

part 'analysis_history.g.dart';

@HiveType(typeId: 1)
class AnalysisHistory extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String fileName;

  @HiveField(2)
  final DateTime analyzedAt;

  @HiveField(3)
  final int totalRows;

  @HiveField(4)
  final int totalColumns;

  @HiveField(5)
  final int numericColumns;

  @HiveField(6)
  final int categoricalColumns;

  @HiveField(7)
  final int anomalyCount;

  @HiveField(8)
  final List<String> insights;

  @HiveField(9)
  final List<StatisticsSnapshot> statistics;

  @HiveField(10)
  final String? filePath;

  AnalysisHistory({
    required this.id,
    required this.fileName,
    required this.analyzedAt,
    required this.totalRows,
    required this.totalColumns,
    required this.numericColumns,
    required this.categoricalColumns,
    required this.anomalyCount,
    required this.insights,
    required this.statistics,
    this.filePath,
  });
}

@HiveType(typeId: 2)
class StatisticsSnapshot {
  @HiveField(0)
  final String columnName;

  @HiveField(1)
  final double mean;

  @HiveField(2)
  final double median;

  @HiveField(3)
  final double min;

  @HiveField(4)
  final double max;

  @HiveField(5)
  final double stdDev;

  @HiveField(6)
  final int count;

  StatisticsSnapshot({
    required this.columnName,
    required this.mean,
    required this.median,
    required this.min,
    required this.max,
    required this.stdDev,
    required this.count,
  });
}
