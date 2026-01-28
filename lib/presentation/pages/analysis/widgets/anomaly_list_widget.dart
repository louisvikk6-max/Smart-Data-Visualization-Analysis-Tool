import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/analysis_providers.dart';
import '../../../../domain/entities/analysis_result.dart';

/// Widget to display detected anomalies
class AnomalyListWidget extends ConsumerWidget {
  const AnomalyListWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final anomaliesAsync = ref.watch(allAnomaliesProvider);

    return Card(
      child: anomaliesAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stack) => Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Error: $error'),
        ),
        data: (anomaliesMap) {
          if (anomaliesMap.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No anomalies detected',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          'Your data appears to be consistent',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          // Flatten all anomalies and sort by deviation
          final allAnomalies = <Anomaly>[];
          anomaliesMap.forEach((column, anomalies) {
            allAnomalies.addAll(anomalies);
          });
          allAnomalies.sort((a, b) => b.deviation.compareTo(a.deviation));

          // Take top 20
          final displayAnomalies = allAnomalies.take(20).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${allAnomalies.length} potential anomalies found',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: displayAnomalies.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final anomaly = displayAnomalies[index];
                  return _AnomalyItem(anomaly: anomaly);
                },
              ),
              if (allAnomalies.length > 20) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '... and ${allAnomalies.length - 20} more',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _AnomalyItem extends StatelessWidget {
  final Anomaly anomaly;

  const _AnomalyItem({required this.anomaly});

  @override
  Widget build(BuildContext context) {
    final isHigh = anomaly.type == AnomalyType.high;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isHigh
            ? Colors.red.withOpacity(0.1)
            : Colors.blue.withOpacity(0.1),
        child: Icon(
          isHigh ? Icons.arrow_upward : Icons.arrow_downward,
          color: isHigh ? Colors.red : Colors.blue,
          size: 20,
        ),
      ),
      title: Text(
        'Row ${anomaly.rowIndex + 1}: ${anomaly.columnName}',
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        'Value: ${_formatValue(anomaly.value)}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _getDeviationColor(anomaly.deviation).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          '${anomaly.deviation.toStringAsFixed(1)}x IQR',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: _getDeviationColor(anomaly.deviation),
          ),
        ),
      ),
    );
  }

  String _formatValue(double value) {
    if (value.abs() >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(2)}M';
    } else if (value.abs() >= 1000) {
      return '${(value / 1000).toStringAsFixed(2)}K';
    }
    return value.toStringAsFixed(2);
  }

  Color _getDeviationColor(double deviation) {
    if (deviation > 3) return Colors.red;
    if (deviation > 2) return Colors.orange;
    return Colors.amber;
  }
}
