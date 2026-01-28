import 'dart:io';
import 'dart:math';
import 'package:excel/excel.dart';
import '../../domain/entities/parsed_data.dart';
import 'base_parser.dart';

/// Parser for Excel files (.xlsx, .xls)
class ExcelParser extends BaseParser {
  @override
  List<String> get supportedExtensions => ['xlsx', 'xls'];

  @override
  bool canParse(String extension) =>
      supportedExtensions.contains(extension.toLowerCase());

  @override
  Future<ParsedData> parse(File file) async {
    final bytes = await file.readAsBytes();
    final excel = Excel.decodeBytes(bytes);

    final List<DataColumn> columns = [];
    final List<DataRow> rows = [];

    // Get the first sheet
    if (excel.tables.isEmpty) {
      throw FormatException('Excel file has no sheets');
    }

    final sheetName = excel.tables.keys.first;
    final sheet = excel.tables[sheetName]!;

    if (sheet.rows.isEmpty) {
      throw FormatException('Excel sheet is empty');
    }

    // Parse header row
    final headerRow = sheet.rows.first;
    final columnNames = <String>[];

    for (int i = 0; i < headerRow.length; i++) {
      final cell = headerRow[i];
      final name = cell?.value?.toString() ?? 'Column_$i';
      columnNames.add(name);
    }

    // Collect sample data for type inference (first 100 rows)
    final sampleSize = min(100, sheet.rows.length - 1);
    final columnSamples = <int, List<dynamic>>{};

    for (int i = 0; i < columnNames.length; i++) {
      columnSamples[i] = [];
    }

    for (int rowIndex = 1; rowIndex <= sampleSize; rowIndex++) {
      if (rowIndex >= sheet.rows.length) break;
      final row = sheet.rows[rowIndex];

      for (int colIndex = 0; colIndex < columnNames.length; colIndex++) {
        if (colIndex < row.length && row[colIndex] != null) {
          columnSamples[colIndex]!.add(_getCellValue(row[colIndex]!));
        }
      }
    }

    // Infer column types
    final columnTypes = <String, ColumnType>{};
    for (int i = 0; i < columnNames.length; i++) {
      final type = inferColumnType(columnSamples[i] ?? []);
      columnTypes[columnNames[i]] = type;

      columns.add(DataColumn(
        name: columnNames[i],
        type: type,
        index: i,
      ));
    }

    // Parse all data rows
    for (int rowIndex = 1; rowIndex < sheet.rows.length; rowIndex++) {
      final row = sheet.rows[rowIndex];
      final values = <String, dynamic>{};

      for (int colIndex = 0; colIndex < columns.length; colIndex++) {
        final column = columns[colIndex];
        dynamic rawValue;

        if (colIndex < row.length && row[colIndex] != null) {
          rawValue = _getCellValue(row[colIndex]!);
        }

        values[column.name] = parseValue(rawValue, column.type);
      }

      rows.add(DataRow(index: rowIndex - 1, values: values));
    }

    return ParsedData(
      fileName: file.path.split(Platform.pathSeparator).last,
      columns: columns,
      rows: rows,
      columnTypes: columnTypes,
      parsedAt: DateTime.now(),
    );
  }

  /// Extract value from Excel cell
  dynamic _getCellValue(Data cell) {
    final value = cell.value;

    if (value == null) return null;

    // Handle different cell value types
    if (value is TextCellValue) {
      return value.value;
    } else if (value is IntCellValue) {
      return value.value;
    } else if (value is DoubleCellValue) {
      return value.value;
    } else if (value is BoolCellValue) {
      return value.value;
    } else if (value is DateCellValue) {
      return DateTime(value.year, value.month, value.day);
    } else if (value is DateTimeCellValue) {
      return DateTime(
        value.year,
        value.month,
        value.day,
        value.hour,
        value.minute,
        value.second,
      );
    } else if (value is TimeCellValue) {
      return '${value.hour}:${value.minute}:${value.second}';
    }

    return value.toString();
  }
}
