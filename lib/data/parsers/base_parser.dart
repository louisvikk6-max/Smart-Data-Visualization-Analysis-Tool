import 'dart:io';
import '../../domain/entities/parsed_data.dart';

/// Base class for all file parsers
abstract class BaseParser {
  /// Parse the file and return structured data
  Future<ParsedData> parse(File file);

  /// Check if this parser can handle the given file extension
  bool canParse(String extension);

  /// List of supported file extensions
  List<String> get supportedExtensions;

  /// Infer the column type based on sample values
  ColumnType inferColumnType(List<dynamic> values) {
    if (values.isEmpty) return ColumnType.text;

    int numericCount = 0;
    int dateCount = 0;
    int boolCount = 0;
    int validCount = 0;

    for (final value in values) {
      if (value == null || value.toString().trim().isEmpty) continue;
      validCount++;

      if (value is num) {
        numericCount++;
      } else if (value is DateTime) {
        dateCount++;
      } else if (value is bool) {
        boolCount++;
      } else {
        final str = value.toString().trim();
        // Try parsing as number
        if (double.tryParse(str) != null) {
          numericCount++;
        }
        // Try parsing as date
        else if (_tryParseDate(str) != null) {
          dateCount++;
        }
        // Try parsing as bool
        else if (_isBoolString(str)) {
          boolCount++;
        }
      }
    }

    if (validCount == 0) return ColumnType.text;

    final threshold = validCount * 0.8;

    if (numericCount >= threshold) return ColumnType.numeric;
    if (dateCount >= threshold) return ColumnType.datetime;
    if (boolCount >= threshold) return ColumnType.boolean;

    // Check if categorical (limited unique values)
    final uniqueValues = values.where((v) => v != null).map((v) => v.toString()).toSet();
    if (uniqueValues.length <= values.length * 0.5 && uniqueValues.length <= 20) {
      return ColumnType.categorical;
    }

    return ColumnType.text;
  }

  /// Try to parse a string as a date
  DateTime? _tryParseDate(String str) {
    // Common date formats
    final patterns = [
      RegExp(r'^\d{4}-\d{2}-\d{2}'),
      RegExp(r'^\d{2}/\d{2}/\d{4}'),
      RegExp(r'^\d{4}/\d{2}/\d{2}'),
    ];

    for (final pattern in patterns) {
      if (pattern.hasMatch(str)) {
        return DateTime.tryParse(str);
      }
    }
    return null;
  }

  /// Check if string represents a boolean
  bool _isBoolString(String str) {
    final lower = str.toLowerCase();
    return ['true', 'false', 'yes', 'no', '1', '0'].contains(lower);
  }

  /// Parse a value based on expected type
  dynamic parseValue(dynamic value, ColumnType type) {
    if (value == null) return null;

    switch (type) {
      case ColumnType.numeric:
        if (value is num) return value.toDouble();
        return double.tryParse(value.toString().trim());
      case ColumnType.datetime:
        if (value is DateTime) return value;
        return DateTime.tryParse(value.toString().trim());
      case ColumnType.boolean:
        if (value is bool) return value;
        final str = value.toString().toLowerCase();
        return str == 'true' || str == 'yes' || str == '1';
      default:
        return value.toString();
    }
  }
}

/// Factory to get the appropriate parser for a file
class ParserFactory {
  final List<BaseParser> _parsers = [];

  ParserFactory() {
    // Register parsers
    _parsers.add(ExcelParserImpl());
    _parsers.add(CsvParserImpl());
    _parsers.add(JsonParserImpl());
  }

  /// Get a parser that can handle the given file extension
  BaseParser? getParser(String extension) {
    final ext = extension.toLowerCase().replaceAll('.', '');
    for (final parser in _parsers) {
      if (parser.canParse(ext)) {
        return parser;
      }
    }
    return null;
  }

  /// Check if a file extension is supported
  bool isSupported(String extension) {
    return getParser(extension) != null;
  }

  /// Get all supported extensions
  List<String> get supportedExtensions {
    return _parsers.expand((p) => p.supportedExtensions).toList();
  }
}

// Forward declarations - implementations in separate files
class ExcelParserImpl extends BaseParser {
  @override
  List<String> get supportedExtensions => ['xlsx', 'xls'];

  @override
  bool canParse(String extension) => supportedExtensions.contains(extension.toLowerCase());

  @override
  Future<ParsedData> parse(File file) async {
    // Implementation in excel_parser.dart
    throw UnimplementedError('Use ExcelParser from excel_parser.dart');
  }
}

class CsvParserImpl extends BaseParser {
  @override
  List<String> get supportedExtensions => ['csv'];

  @override
  bool canParse(String extension) => supportedExtensions.contains(extension.toLowerCase());

  @override
  Future<ParsedData> parse(File file) async {
    // Implementation in csv_parser.dart
    throw UnimplementedError('Use CsvParser from csv_parser.dart');
  }
}

class JsonParserImpl extends BaseParser {
  @override
  List<String> get supportedExtensions => ['json'];

  @override
  bool canParse(String extension) => supportedExtensions.contains(extension.toLowerCase());

  @override
  Future<ParsedData> parse(File file) async {
    // Implementation in json_parser.dart
    throw UnimplementedError('Use JsonParser from json_parser.dart');
  }
}
