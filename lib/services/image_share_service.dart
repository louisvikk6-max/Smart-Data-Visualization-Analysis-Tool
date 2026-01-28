import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import '../presentation/providers/analysis_providers.dart';
import '../presentation/providers/chart_providers.dart';
import '../l10n/app_localizations.dart';
import '../domain/entities/distribution_result.dart';

final imageShareServiceProvider = Provider<ImageShareService>((ref) {
  return ImageShareService(ref);
});

class ImageShareService {
  final Ref _ref;
  final ScreenshotController _screenshotController = ScreenshotController();

  ImageShareService(this._ref);

  Future<void> shareAnalysisAsImage(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final data = _ref.read(currentParsedDataProvider);
    final summary = await _ref.read(analysisSummaryProvider.future);
    final dataQuality = await _ref.read(dataQualityProvider.future);
    final distributions = await _ref.read(allDistributionsProvider.future);

    if (data == null) {
      throw Exception('No data available');
    }

    // Generate localized insights
    final localizedInsights = _generateLocalizedInsights(l10n, summary, dataQuality, distributions);

    // Create a widget to capture
    final reportWidget = _buildReportWidget(
      context,
      l10n: l10n,
      fileName: data.fileName,
      totalRows: summary.totalRows,
      totalColumns: summary.totalColumns,
      numericColumns: summary.numericColumns,
      anomalyCount: summary.anomalyCount,
      insights: localizedInsights,
      completenessScore: dataQuality?.completenessScore,
    );

    // Capture the widget as an image
    final imageBytes = await _screenshotController.captureFromWidget(
      MediaQuery(
        data: MediaQuery.of(context),
        child: Theme(
          data: Theme.of(context),
          child: reportWidget,
        ),
      ),
      pixelRatio: 3.0,
      delay: const Duration(milliseconds: 100),
    );

    // Save to temp file and share
    final directory = await getTemporaryDirectory();
    final fileName =
        'analysis_report_${DateTime.now().millisecondsSinceEpoch}.png';
    final filePath = '${directory.path}/$fileName';
    final file = File(filePath);
    await file.writeAsBytes(imageBytes);

    await Share.shareXFiles(
      [XFile(filePath)],
      text: '${l10n.shareReportTitle} - ${data.fileName}',
    );
  }

  List<String> _generateLocalizedInsights(
    AppLocalizations l10n,
    AnalysisSummary summary,
    dynamic dataQuality,
    Map<String, DistributionResult> distributions,
  ) {
    final insights = <String>[];

    // Anomalies insight
    if (summary.anomalyCount > 0) {
      insights.add(l10n.shareReportAnomaliesFound(summary.anomalyCount));
    }

    // Data quality insight
    if (dataQuality != null) {
      for (final entry in dataQuality.columnQualities.entries) {
        if (entry.value.missingPercent > 10) {
          insights.add(l10n.shareReportMissingPercent(
            entry.key,
            entry.value.missingPercent,
          ));
        }
      }
    }

    // Distribution insights
    for (final entry in distributions.entries) {
      final typeText = _getDistributionTypeText(entry.value.type, l10n);
      insights.add(l10n.shareReportDistributionType(entry.key, typeText));
    }

    return insights.take(5).toList();
  }

  String _getDistributionTypeText(DistributionType type, AppLocalizations l10n) {
    switch (type) {
      case DistributionType.normal:
        return l10n.normalDistribution;
      case DistributionType.leftSkewed:
        return l10n.leftSkewed;
      case DistributionType.rightSkewed:
        return l10n.rightSkewed;
      case DistributionType.uniform:
        return l10n.uniform;
    }
  }

  Widget _buildReportWidget(
    BuildContext context, {
    required AppLocalizations l10n,
    required String fileName,
    required int totalRows,
    required int totalColumns,
    required int numericColumns,
    required int anomalyCount,
    required List<String> insights,
    double? completenessScore,
  }) {
    return Container(
      width: 400,
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(Icons.analytics, size: 32, color: Colors.blue[700]),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.shareReportTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      fileName,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Overview
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(Icons.grid_on, '$totalRows', l10n.shareReportRows),
                _StatItem(Icons.view_column, '$totalColumns', l10n.shareReportColumns),
                _StatItem(Icons.numbers, '$numericColumns', l10n.shareReportNumeric),
                _StatItem(Icons.warning_amber, '$anomalyCount', l10n.shareReportAnomalies),
              ],
            ),
          ),

          // Data Quality Score
          if (completenessScore != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green[700], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '${l10n.shareReportDataQuality}: ${completenessScore.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.green[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 24),

          // Insights
          if (insights.isNotEmpty) ...[
            Text(
              l10n.shareReportKeyInsights,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            ...insights.map((insight) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lightbulb_outline,
                          size: 18, color: Colors.amber[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          insight,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],

          const SizedBox(height: 16),

          // Footer
          Center(
            child: Text(
              l10n.shareReportGeneratedBy,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem(this.icon, this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 24, color: Colors.blue[700]),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
