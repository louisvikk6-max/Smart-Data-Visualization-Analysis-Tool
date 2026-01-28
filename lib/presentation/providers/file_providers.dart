import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/parsed_data.dart';
import '../../data/parsers/parser_factory.dart';

/// Model for a received file
class ReceivedFile {
  final String path;
  final String name;
  final String extension;
  final String mimeType;
  final DateTime receivedAt;
  final ParsedData? parsedData;

  const ReceivedFile({
    required this.path,
    required this.name,
    required this.extension,
    required this.mimeType,
    required this.receivedAt,
    this.parsedData,
  });

  ReceivedFile copyWith({ParsedData? parsedData}) {
    return ReceivedFile(
      path: path,
      name: name,
      extension: extension,
      mimeType: mimeType,
      receivedAt: receivedAt,
      parsedData: parsedData ?? this.parsedData,
    );
  }
}

/// Provider for received files list
final receivedFilesProvider =
    StateNotifierProvider<ReceivedFilesNotifier, List<ReceivedFile>>((ref) {
  return ReceivedFilesNotifier();
});

class ReceivedFilesNotifier extends StateNotifier<List<ReceivedFile>> {
  ReceivedFilesNotifier() : super([]);

  void addFile(ReceivedFile file) {
    state = [...state, file];
  }

  void removeFile(String path) {
    state = state.where((f) => f.path != path).toList();
  }

  void updateFile(String path, ReceivedFile updatedFile) {
    state = state.map((f) => f.path == path ? updatedFile : f).toList();
  }

  void clearAll() {
    state = [];
  }
}

/// Provider for the currently selected file
final selectedFileProvider = StateProvider<ReceivedFile?>((ref) => null);

/// Provider for parsed data of selected file
final parsedDataProvider = FutureProvider.autoDispose<ParsedData?>((ref) async {
  final selectedFile = ref.watch(selectedFileProvider);
  if (selectedFile == null) return null;

  // If already parsed, return cached data
  if (selectedFile.parsedData != null) {
    return selectedFile.parsedData;
  }

  // Parse the file
  final file = File(selectedFile.path);
  if (!await file.exists()) {
    throw Exception('File not found: ${selectedFile.path}');
  }

  final parser = ParserFactory().getParser(selectedFile.extension);
  if (parser == null) {
    throw Exception('Unsupported file type: ${selectedFile.extension}');
  }

  final parsedData = await parser.parse(file);

  // Update the received file with parsed data
  ref.read(receivedFilesProvider.notifier).updateFile(
    selectedFile.path,
    selectedFile.copyWith(parsedData: parsedData),
  );

  return parsedData;
});

/// Provider for parser factory
final parserFactoryProvider = Provider<ParserFactory>((ref) {
  return ParserFactory();
});

/// Provider to check if a file is being parsed
final isParsingProvider = StateProvider<bool>((ref) => false);
