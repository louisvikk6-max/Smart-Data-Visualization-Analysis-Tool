import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/analysis_history.dart';
import '../../data/repositories/history_repository.dart';
import '../../services/image_share_service.dart';
import '../../services/pdf_share_service.dart';
import 'analysis_providers.dart';
import 'chart_providers.dart';
import 'file_providers.dart';

// Re-export share services
export '../../services/image_share_service.dart';
export '../../services/pdf_share_service.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepository();
});

final historyListProvider = FutureProvider<List<AnalysisHistory>>((ref) async {
  final repository = ref.watch(historyRepositoryProvider);
  return repository.getAllHistory();
});

final selectedHistoryProvider = StateProvider<AnalysisHistory?>((ref) => null);

final saveCurrentAnalysisProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    final data = ref.read(currentParsedDataProvider);
    final summary = await ref.read(analysisSummaryProvider.future);
    final allStats = await ref.read(allStatisticsProvider.future);
    final selectedFile = ref.read(selectedFileProvider);

    if (data == null) {
      throw Exception('No data to save');
    }

    final statistics = <StatisticsSnapshot>[];
    for (final entry in allStats.entries) {
      statistics.add(StatisticsSnapshot(
        columnName: entry.key,
        mean: entry.value.mean,
        median: entry.value.median,
        min: entry.value.min,
        max: entry.value.max,
        stdDev: entry.value.stdDev,
        count: entry.value.count,
      ));
    }

    final repository = ref.read(historyRepositoryProvider);
    await repository.createFromCurrentAnalysis(
      fileName: data.fileName,
      totalRows: summary.totalRows,
      totalColumns: summary.totalColumns,
      numericColumns: summary.numericColumns,
      categoricalColumns: summary.categoricalColumns,
      anomalyCount: summary.anomalyCount,
      insights: summary.insights,
      statistics: statistics,
      filePath: selectedFile?.path,
    );

    ref.invalidate(historyListProvider);
  };
});

final deleteHistoryProvider =
    Provider.family<Future<void> Function(), String>((ref, id) {
  return () async {
    final repository = ref.read(historyRepositoryProvider);
    await repository.deleteHistory(id);
    ref.invalidate(historyListProvider);
  };
});

final clearAllHistoryProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    final repository = ref.read(historyRepositoryProvider);
    await repository.clearAllHistory();
    ref.invalidate(historyListProvider);
  };
});
