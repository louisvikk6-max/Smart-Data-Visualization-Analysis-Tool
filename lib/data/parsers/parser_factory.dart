import 'base_parser.dart';
import 'excel_parser.dart';
import 'csv_parser.dart';
import 'json_parser.dart';

/// Factory to get the appropriate parser for a file
class ParserFactory {
  static final ParserFactory _instance = ParserFactory._internal();
  factory ParserFactory() => _instance;

  final List<BaseParser> _parsers = [];

  ParserFactory._internal() {
    // Register all parsers
    _parsers.add(ExcelParser());
    _parsers.add(CsvParser());
    _parsers.add(JsonParser());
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
