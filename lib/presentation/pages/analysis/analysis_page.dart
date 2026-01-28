import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/chart_providers.dart';
import '../../providers/analysis_providers.dart';
import '../../providers/history_providers.dart';
import 'widgets/statistics_card.dart';
import 'widgets/correlation_matrix_widget.dart';
import 'widgets/anomaly_list_widget.dart';
import 'widgets/insights_card.dart';
import 'widgets/data_quality_card.dart';
import 'widgets/distribution_card.dart';
import 'widgets/categorical_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/image_share_service.dart';
import '../../../services/pdf_share_service.dart';

/// Analysis page - shows data analysis results
class AnalysisPage extends ConsumerWidget {
  const AnalysisPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(currentParsedDataProvider);
    final summaryAsync = ref.watch(analysisSummaryProvider);

    if (data == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.analysis)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.noDataToAnalyze,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.importFileFirst,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.analysis),
        actions: [
          // Save to history button
          IconButton(
            icon: const Icon(Icons.save_outlined),
            tooltip: l10n.save,
            onPressed: () => _saveToHistory(context, ref),
          ),
          // Share button
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: l10n.share,
            onPressed: () => _showShareOptions(context, ref),
          ),
        ],
      ),
      body: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('${l10n.error}: $error')),
        data: (summary) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Overview card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.dataOverview,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _OverviewItem(
                            icon: Icons.grid_on,
                            value: '${summary.totalRows}',
                            label: l10n.rows,
                          ),
                          _OverviewItem(
                            icon: Icons.view_column,
                            value: '${summary.totalColumns}',
                            label: l10n.columns,
                          ),
                          _OverviewItem(
                            icon: Icons.numbers,
                            value: '${summary.numericColumns}',
                            label: l10n.numeric,
                          ),
                          _OverviewItem(
                            icon: Icons.warning_amber,
                            value: '${summary.anomalyCount}',
                            label: l10n.anomalies,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Insights
              if (summary.insights.isNotEmpty)
                InsightsCard(insights: summary.insights),

              const SizedBox(height: 16),

              // Data Quality
              Text(
                l10n.dataQuality,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              const DataQualityCard(),

              const SizedBox(height: 16),

              // Distribution Analysis
              if (data.numericColumns.isNotEmpty) ...[
                Text(
                  l10n.distribution,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                const DistributionCard(),
                const SizedBox(height: 16),
              ],

              // Categorical Analysis
              if (data.categoricalColumns.isNotEmpty) ...[
                Text(
                  l10n.categoryAnalysis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                const CategoricalCard(),
                const SizedBox(height: 16),
              ],

              // Statistics
              Text(
                l10n.statistics,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),

              if (data.numericColumns.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l10n.noNumericColumns,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: data.numericColumns.length,
                  itemBuilder: (context, index) {
                    final columnName = data.numericColumns[index];
                    return StatisticsCard(columnName: columnName);
                  },
                ),

              const SizedBox(height: 16),

              // Correlation matrix
              if (data.numericColumns.length >= 2) ...[
                Text(
                  l10n.correlations,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                const CorrelationMatrixWidget(),
                const SizedBox(height: 16),
              ],

              // Anomalies
              Text(
                l10n.anomalies,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              const AnomalyListWidget(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveToHistory(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      final saveFunction = ref.read(saveCurrentAnalysisProvider);
      await saveFunction();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.analysisSaved)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.errorSavingData}: $e')),
        );
      }
    }
  }

  void _showShareOptions(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.shareAs,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ShareOption(
                    icon: Icons.image,
                    label: l10n.exportAsImage,
                    onTap: () {
                      Navigator.pop(context);
                      _shareAsImage(context, ref);
                    },
                  ),
                  _ShareOption(
                    icon: Icons.picture_as_pdf,
                    label: l10n.exportAsPdf,
                    onTap: () {
                      Navigator.pop(context);
                      _shareAsPdf(context, ref);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareAsImage(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      final shareService = ref.read(imageShareServiceProvider);
      await shareService.shareAnalysisAsImage(context, ref);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.reportShared)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.errorGeneratingReport}: $e')),
        );
      }
    }
  }

  Future<void> _shareAsPdf(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      final shareService = ref.read(pdfShareServiceProvider);
      await shareService.shareAnalysisAsPdf(ref, context: context);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.reportShared)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.errorGeneratingReport}: $e')),
        );
      }
    }
  }
}

class _ShareOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ShareOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 32,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _OverviewItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}
