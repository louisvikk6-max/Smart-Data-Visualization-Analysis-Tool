import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/analysis_providers.dart';

/// Card showing statistics for a numeric column
class StatisticsCard extends ConsumerWidget {
  final String columnName;

  const StatisticsCard({super.key, required this.columnName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statisticsProvider(columnName));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: statsAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stack) => Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Error: $error'),
        ),
        data: (stats) {
          if (stats == null) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Text('No statistics available for $columnName'),
            );
          }

          return ExpansionTile(
            title: Text(
              columnName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Mean: ${_formatNumber(stats.mean)} | Median: ${_formatNumber(stats.median)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _StatRow('Count', stats.count.toString()),
                    _StatRow('Mean', _formatNumber(stats.mean)),
                    _StatRow('Median', _formatNumber(stats.median)),
                    if (stats.mode != null)
                      _StatRow('Mode', _formatNumber(stats.mode!)),
                    const Divider(),
                    _StatRow('Std Dev', _formatNumber(stats.stdDev)),
                    _StatRow('Variance', _formatNumber(stats.variance)),
                    const Divider(),
                    _StatRow('Min', _formatNumber(stats.min)),
                    _StatRow('Max', _formatNumber(stats.max)),
                    _StatRow('Range', _formatNumber(stats.range)),
                    const Divider(),
                    _StatRow('Q1 (25%)', _formatNumber(stats.q1)),
                    _StatRow('Q3 (75%)', _formatNumber(stats.q3)),
                    _StatRow('IQR', _formatNumber(stats.iqr)),
                    if (stats.skewness != null) ...[
                      const Divider(),
                      _StatRow('Skewness', _formatNumber(stats.skewness!)),
                      if (stats.kurtosis != null)
                        _StatRow('Kurtosis', _formatNumber(stats.kurtosis!)),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatNumber(double value) {
    if (value.abs() >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(2)}M';
    } else if (value.abs() >= 1000) {
      return '${(value / 1000).toStringAsFixed(2)}K';
    } else if (value.abs() < 0.01 && value != 0) {
      return value.toStringAsExponential(2);
    }
    return value.toStringAsFixed(2);
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
