/// Represents parsed data from a file
class ParsedData {
  final String fileName;
  final List<DataColumn> columns;
  final List<DataRow> rows;
  final Map<String, ColumnType> columnTypes;
  final DateTime parsedAt;

  const ParsedData({
    required this.fileName,
    required this.columns,
    required this.rows,
    required this.columnTypes,
    required this.parsedAt,
  });

  /// Get all numeric column names
  List<String> get numericColumns =>
      columns.where((c) => c.type == ColumnType.numeric).map((c) => c.name).toList();

  /// Get all categorical column names
  List<String> get categoricalColumns =>
      columns.where((c) => c.type == ColumnType.categorical).map((c) => c.name).toList();

  /// Get all datetime column names
  List<String> get datetimeColumns =>
      columns.where((c) => c.type == ColumnType.datetime).map((c) => c.name).toList();

  /// Get values for a specific column
  List<dynamic> getColumnValues(String columnName) {
    return rows.map((r) => r.values[columnName]).toList();
  }

  /// Get numeric values for a column (filters out non-numeric)
  List<double> getNumericValues(String columnName) {
    return rows
        .map((r) => r.values[columnName])
        .whereType<num>()
        .map((n) => n.toDouble())
        .toList();
  }

  /// Total row count
  int get rowCount => rows.length;

  /// Total column count
  int get columnCount => columns.length;
}

/// Represents a column in the data
class DataColumn {
  final String name;
  final ColumnType type;
  final int index;
  final String? description;

  const DataColumn({
    required this.name,
    required this.type,
    required this.index,
    this.description,
  });
}

/// Represents a row of data
class DataRow {
  final int index;
  final Map<String, dynamic> values;

  const DataRow({
    required this.index,
    required this.values,
  });

  dynamic operator [](String key) => values[key];
}

/// Column data types
enum ColumnType {
  numeric,
  categorical,
  datetime,
  text,
  boolean,
}
