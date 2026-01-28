import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/analysis_providers.dart';
import '../../../../l10n/app_localizations.dart';

/// Card displaying data quality analysis results
class DataQualityCard extends ConsumerWidget {
  const DataQualityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final qualityAsync = ref.watch(dataQualityProvider);

    return qualityAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stack) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('${l10n.error}: $error'),
        ),
      ),
      data: (quality) {
        if (quality == null) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.noData),
            ),
          );
        }

        final ratingText = _getRatingText(quality.qualityRating, l10n);
        final ratingColor = _getRatingColor(quality.qualityRating);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Completeness score
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.completenessScore,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '${quality.completenessScore.toStringAsFixed(1)}%',
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: ratingColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: ratingColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  ratingText,
                                  style: TextStyle(
                                    color: ratingColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: quality.completenessScore / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(ratingColor),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 16),
                // Stats row
                Row(
                  children: [
                    _StatItem(
                      icon: Icons.content_copy,
                      label: l10n.duplicateRows,
                      value: '${quality.duplicateRows}',
                    ),
                    _StatItem(
                      icon: Icons.warning_amber,
                      label: l10n.missingValues,
                      value: '${quality.totalMissingValues}',
                    ),
                  ],
                ),
                // Column details
                if (quality.columnQualities.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  ...quality.columnQualities.entries
                      .where((e) => e.value.missingPercent > 0)
                      .take(5)
                      .map((entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    style: Theme.of(context).textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '${entry.value.missingPercent.toStringAsFixed(1)}% ${l10n.missingValues.toLowerCase()}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                          )),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String _getRatingText(String rating, AppLocalizations l10n) {
    switch (rating) {
      case 'excellent':
        return l10n.excellent;
      case 'good':
        return l10n.good;
      case 'fair':
        return l10n.fair;
      case 'poor':
        return l10n.poor;
      default:
        return rating;
    }
  }

  Color _getRatingColor(String rating) {
    switch (rating) {
      case 'excellent':
        return Colors.green;
      case 'good':
        return Colors.blue;
      case 'fair':
        return Colors.orange;
      case 'poor':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.outline),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
        ],
      ),
    );
  }
}
