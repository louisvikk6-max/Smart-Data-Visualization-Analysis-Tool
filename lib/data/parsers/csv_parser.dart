import 'dart:io';
import 'dart:math';
import 'package:csv/csv.dart';
import '../../domain/entities/parsed_data.dart';
import 'base_parser.dart';

/// Parser for CSV files
class CsvParser extends BaseParser {
  @override
  List<String> get supportedExtensions => ['csv'];

  @override
  bool canParse(String extension) =>
      supportedExtensions.contains(extension.toLowerCase());

  @override
  Future<ParsedData> parse(File file) async {
    final content = await file.readAsString();

    // Detect delimiter (comma, semicolon, tab)
    final delimiter = _detectDelimiter(content);

    final converter = CsvToListConverter(
      fieldDelimiter: delimiter,
      shouldParseNumbers: true,
    );

    final List<List<dynamic>> csvData = converter.convert(content);

    if (csvData.isEmpty) {
      throw FormatException('CSV file is empty');
    }

    final List<DataColumn> columns = [];
    final List<DataRow> rows = [];

    // Parse header row
    final headerRow = csvData.first;
    final columnNames = <String>[];

    for (int i = 0; i < headerRow.length; i++) {
      final name = headerRow[i]?.toString().trim() ?? 'Column_$i';
      columnNames.add(name.isEmpty ? 'Column_$i' : name);
    }

    // Collect sample data for type inference
    final sampleSize = min(100, csvData.length - 1);
    final columnSamples = <int, List<dynamic>>{};

    for (int i = 0; i < columnNames.length; i++) {
      columnSamples[i] = [];
    }

    for (int rowIndex = 1; rowIndex <= sampleSize; rowIndex++) {
      if (rowIndex >= csvData.length) break;
      final row = csvData[rowIndex];

      for (int colIndex = 0; colIndex < columnNames.length; colIndex++) {
        if (colIndex < row.length && row[colIndex] != null) {
          final value = row[colIndex];
          if (value.toString().trim().isNotEmpty) {
            columnSamples[colIndex]!.add(value);
          }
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
    for (int rowIndex = 1; rowIndex < csvData.length; rowIndex++) {
      final row = csvData[rowIndex];
      final values = <String, dynamic>{};

      for (int colIndex = 0; colIndex < columns.length; colIndex++) {
        final column = columns[colIndex];
        dynamic rawValue;

        if (colIndex < row.length) {
          rawValue = row[colIndex];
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

  /// Detect the delimiter used in the CSV file
  String _detectDelimiter(String content) {
    final firstLine = content.split('\n').first;

    final commaCount = ','.allMatches(firstLine).length;
    final semicolonCount = ';'.allMatches(firstLine).length;
    final tabCount = '\t'.allMatches(firstLine).length;

    if (tabCount > commaCount && tabCount > semicolonCount) {
      return '\t';
    } else if (semicolonCount > commaCount) {
      return ';';
    }
    return ',';
  }
}
