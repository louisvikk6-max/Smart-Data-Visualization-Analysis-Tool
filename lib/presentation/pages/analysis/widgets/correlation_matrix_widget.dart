import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/analysis_providers.dart';

/// Widget to display correlation matrix
class CorrelationMatrixWidget extends ConsumerWidget {
  const CorrelationMatrixWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final correlationAsync = ref.watch(correlationMatrixProvider);

    return Card(
      child: correlationAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stack) => Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Error: $error'),
        ),
        data: (matrix) {
          if (matrix == null || matrix.columns.length < 2) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Not enough numeric columns for correlation analysis'),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Matrix visualization
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildMatrix(context, matrix),
                ),
              ),

              // Strong correlations list
              if (matrix.strongPositive.isNotEmpty ||
                  matrix.strongNegative.isNotEmpty) ...[
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notable Correlations',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      ...matrix.strongPositive.take(3).map((pair) => _CorrelationItem(
                        column1: pair.column1,
                        column2: pair.column2,
                        correlation: pair.correlation,
                        isPositive: true,
                      )),
                      ...matrix.strongNegative.take(3).map((pair) => _CorrelationItem(
                        column1: pair.column1,
                        column2: pair.column2,
                        correlation: pair.correlation,
                        isPositive: false,
                      )),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildMatrix(BuildContext context, matrix) {
    final columns = matrix.columns;
    final cellSize = 50.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row
        Row(
          children: [
            SizedBox(width: cellSize), // Empty corner
            ...columns.map((col) => SizedBox(
              width: cellSize,
              child: RotatedBox(
                quarterTurns: -1,
                child: Text(
                  _truncate(col, 8),
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )),
          ],
        ),
        const SizedBox(height: 8),
        // Matrix rows
        ...columns.asMap().entries.map((rowEntry) {
          final rowIndex = rowEntry.key;
          final rowName = rowEntry.value;

          return Row(
            children: [
              SizedBox(
                width: cellSize,
                child: Text(
                  _truncate(rowName, 8),
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ...columns.asMap().entries.map((colEntry) {
                final colIndex = colEntry.key;
                final colName = colEntry.value;
                final correlation = matrix.getCorrelation(rowName, colName) ?? 0;

                return Container(
                  width: cellSize,
                  height: cellSize,
                  margin: const EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    color: _getCorrelationColor(correlation),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      rowIndex == colIndex ? '1' : correlation.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 10,
                        color: correlation.abs() > 0.5 ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        }),
        const SizedBox(height: 16),
        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LegendItem(color: _getCorrelationColor(-1), label: '-1'),
            _LegendItem(color: _getCorrelationColor(-0.5), label: '-0.5'),
            _LegendItem(color: _getCorrelationColor(0), label: '0'),
            _LegendItem(color: _getCorrelationColor(0.5), label: '0.5'),
            _LegendItem(color: _getCorrelationColor(1), label: '1'),
          ],
        ),
      ],
    );
  }

  Color _getCorrelationColor(double correlation) {
    if (correlation > 0) {
      return Color.lerp(Colors.white, Colors.blue[700], correlation)!;
    } else {
      return Color.lerp(Colors.white, Colors.red[700], -correlation)!;
    }
  }

  String _truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
}

class _CorrelationItem extends StatelessWidget {
  final String column1;
  final String column2;
  final double correlation;
  final bool isPositive;

  const _CorrelationItem({
    required this.column1,
    required this.column2,
    required this.correlation,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            isPositive ? Icons.trending_up : Icons.trending_down,
            size: 16,
            color: isPositive ? Colors.blue : Colors.red,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$column1 & $column2',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Text(
            '${(correlation * 100).toStringAsFixed(0)}%',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: isPositive ? Colors.blue : Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
              border: Border.all(color: Colors.grey.shade300),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
