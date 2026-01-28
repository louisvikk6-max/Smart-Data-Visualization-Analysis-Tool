import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/analysis_history.dart';

class HistoryRepository {
  static const _boxName = 'analysis_history';

  Future<Box<AnalysisHistory>> _getBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox<AnalysisHistory>(_boxName);
    }
    return Hive.box<AnalysisHistory>(_boxName);
  }

  Future<List<AnalysisHistory>> getAllHistory() async {
    final box = await _getBox();
    final list = box.values.toList();
    list.sort((a, b) => b.analyzedAt.compareTo(a.analyzedAt));
    return list;
  }

  Future<AnalysisHistory?> getHistoryById(String id) async {
    final box = await _getBox();
    try {
      return box.values.firstWhere((h) => h.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> saveHistory(AnalysisHistory history) async {
    final box = await _getBox();
    await box.put(history.id, history);
  }

  Future<void> deleteHistory(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }

  Future<void> clearAllHistory() async {
    final box = await _getBox();
    await box.clear();
  }

  Future<AnalysisHistory> createFromCurrentAnalysis({
    required String fileName,
    required int totalRows,
    required int totalColumns,
    required int numericColumns,
    required int categoricalColumns,
    required int anomalyCount,
    required List<String> insights,
    required List<StatisticsSnapshot> statistics,
    String? filePath,
  }) async {
    final history = AnalysisHistory(
      id: const Uuid().v4(),
      fileName: fileName,
      analyzedAt: DateTime.now(),
      totalRows: totalRows,
      totalColumns: totalColumns,
      numericColumns: numericColumns,
      categoricalColumns: categoricalColumns,
      anomalyCount: anomalyCount,
      insights: insights,
      statistics: statistics,
      filePath: filePath,
    );

    await saveHistory(history);
    return history;
  }
}
