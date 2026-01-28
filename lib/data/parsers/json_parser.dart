import 'dart:convert';
import 'dart:io';
import 'dart:math';
import '../../domain/entities/parsed_data.dart';
import 'base_parser.dart';

/// Parser for JSON files
class JsonParser extends BaseParser {
  @override
  List<String> get supportedExtensions => ['json'];

  @override
  bool canParse(String extension) =>
      supportedExtensions.contains(extension.toLowerCase());

  @override
  Future<ParsedData> parse(File file) async {
    final content = await file.readAsString();
    final dynamic jsonData = json.decode(content);

    List<Map<String, dynamic>> records;

    if (jsonData is List) {
      // Array of objects
      records = jsonData.cast<Map<String, dynamic>>();
    } else if (jsonData is Map<String, dynamic>) {
      // Single object or object with data array
      if (jsonData.containsKey('data') && jsonData['data'] is List) {
        records = (jsonData['data'] as List).cast<Map<String, dynamic>>();
      } else if (jsonData.containsKey('records') && jsonData['records'] is List) {
        records = (jsonData['records'] as List).cast<Map<String, dynamic>>();
      } else if (jsonData.containsKey('items') && jsonData['items'] is List) {
        records = (jsonData['items'] as List).cast<Map<String, dynamic>>();
      } else {
        // Single record
        records = [jsonData];
      }
    } else {
      throw FormatException('Unsupported JSON structure');
    }

    if (records.isEmpty) {
      throw FormatException('JSON file has no records');
    }

    // Flatten nested objects
    records = records.map((r) => _flattenObject(r)).toList();

    // Collect all unique keys as columns
    final allKeys = <String>{};
    for (final record in records) {
      allKeys.addAll(record.keys);
    }

    final columnNames = allKeys.toList()..sort();

    // Collect sample data for type inference
    final sampleSize = min(100, records.length);
    final columnSamples = <String, List<dynamic>>{};

    for (final key in columnNames) {
      columnSamples[key] = [];
    }

    for (int i = 0; i < sampleSize; i++) {
      final record = records[i];
      for (final key in columnNames) {
        if (record.containsKey(key) && record[key] != null) {
          columnSamples[key]!.add(record[key]);
        }
      }
    }

    // Infer column types
    final columns = <DataColumn>[];
    final columnTypes = <String, ColumnType>{};

    for (int i = 0; i < columnNames.length; i++) {
      final name = columnNames[i];
      final type = inferColumnType(columnSamples[name] ?? []);
      columnTypes[name] = type;

      columns.add(DataColumn(
        name: name,
        type: type,
        index: i,
      ));
    }

    // Parse all records
    final rows = <DataRow>[];
    for (int i = 0; i < records.length; i++) {
      final record = records[i];
      final values = <String, dynamic>{};

      for (final column in columns) {
        final rawValue = record[column.name];
        values[column.name] = parseValue(rawValue, column.type);
      }

      rows.add(DataRow(index: i, values: values));
    }

    return ParsedData(
      fileName: file.path.split(Platform.pathSeparator).last,
      columns: columns,
      rows: rows,
      columnTypes: columnTypes,
      parsedAt: DateTime.now(),
    );
  }

  /// Flatten nested objects into dot-notation keys
  Map<String, dynamic> _flattenObject(Map<String, dynamic> obj, [String prefix = '']) {
    final result = <String, dynamic>{};

    obj.forEach((key, value) {
      final newKey = prefix.isEmpty ? key : '$prefix.$key';

      if (value is Map<String, dynamic>) {
        result.addAll(_flattenObject(value, newKey));
      } else if (value is List) {
        // For arrays, store as JSON string or take first element if simple
        if (value.isNotEmpty && value.first is! Map && value.first is! List) {
          result[newKey] = value.join(', ');
        } else {
          result[newKey] = json.encode(value);
        }
      } else {
        result[newKey] = value;
      }
    });

    return result;
  }
}
