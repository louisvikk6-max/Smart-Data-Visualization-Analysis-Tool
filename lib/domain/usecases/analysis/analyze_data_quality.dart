import '../../entities/parsed_data.dart';
import '../../entities/data_quality_result.dart';

/// Use case for analyzing data quality
class AnalyzeDataQuality {
  /// Execute data quality analysis on parsed data
  DataQualityResult execute(ParsedData data) {
    final columnQualities = <String, ColumnQuality>{};
    int totalMissing = 0;
    final totalCells = data.rowCount * data.columnCount;

    // Analyze each column
    for (final column in data.columns) {
      final values = data.getColumnValues(column.name);
      int missingCount = 0;
      final uniqueValues = <dynamic>{};

      for (final value in values) {
        if (_isMissing(value)) {
          missingCount++;
        } else {
          uniqueValues.add(value);
        }
      }

      totalMissing += missingCount;

      columnQualities[column.name] = ColumnQuality(
        columnName: column.name,
        missingCount: missingCount,
        missingPercent: data.rowCount > 0
            ? (missingCount / data.rowCount) * 100
            : 0,
        uniqueCount: uniqueValues.length,
        dataType: _columnTypeToString(column.type),
      );
    }

    // Count duplicate rows
    final duplicateRows = _countDuplicateRows(data);

    // Calculate completeness score
    final completenessScore = totalCells > 0
        ? ((totalCells - totalMissing) / totalCells) * 100
        : 100.0;

    return DataQualityResult(
      totalRows: data.rowCount,
      totalColumns: data.columnCount,
      duplicateRows: duplicateRows,
      completenessScore: completenessScore,
      columnQualities: columnQualities,
    );
  }

  /// Check if a value is considered missing
  bool _isMissing(dynamic value) {
    if (value == null) return true;
    if (value is String && value.trim().isEmpty) return true;
    if (value is double && value.isNaN) return true;
    return false;
  }

  /// Count duplicate rows in the data
  int _countDuplicateRows(ParsedData data) {
    final seen = <String>{};
    int duplicates = 0;

    for (final row in data.rows) {
      final key = row.values.values.map((v) => v?.toString() ?? '').join('|');
      if (seen.contains(key)) {
        duplicates++;
      } else {
        seen.add(key);
      }
    }

    return duplicates;
  }

  /// Convert column type to string
  String _columnTypeToString(ColumnType type) {
    switch (type) {
      case ColumnType.numeric:
        return 'numeric';
      case ColumnType.categorical:
        return 'categorical';
      case ColumnType.datetime:
        return 'datetime';
      case ColumnType.text:
        return 'text';
      case ColumnType.boolean:
        return 'boolean';
    }
  }
}
