import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/analysis_providers.dart';
import '../../../../domain/entities/distribution_result.dart';
import '../../../../l10n/app_localizations.dart';

/// Card displaying distribution analysis results
class DistributionCard extends ConsumerWidget {
  const DistributionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final distributionsAsync = ref.watch(allDistributionsProvider);

    return distributionsAsync.when(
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
      data: (distributions) {
        if (distributions.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.noData),
            ),
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: distributions.entries.map((entry) {
                final dist = entry.value;
                final typeText = _getDistributionTypeText(dist.type, l10n);
                final typeColor = _getDistributionColor(dist.type);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          entry.key,
                          style: Theme.of(context).textTheme.bodyMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: typeColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getDistributionIcon(dist.type),
                              size: 14,
                              color: typeColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              typeText,
                              style: TextStyle(
                                color: typeColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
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

  Color _getDistributionColor(DistributionType type) {
    switch (type) {
      case DistributionType.normal:
        return Colors.green;
      case DistributionType.leftSkewed:
        return Colors.orange;
      case DistributionType.rightSkewed:
        return Colors.blue;
      case DistributionType.uniform:
        return Colors.purple;
    }
  }

  IconData _getDistributionIcon(DistributionType type) {
    switch (type) {
      case DistributionType.normal:
        return Icons.show_chart;
      case DistributionType.leftSkewed:
        return Icons.trending_down;
      case DistributionType.rightSkewed:
        return Icons.trending_up;
      case DistributionType.uniform:
        return Icons.horizontal_rule;
    }
  }
}
