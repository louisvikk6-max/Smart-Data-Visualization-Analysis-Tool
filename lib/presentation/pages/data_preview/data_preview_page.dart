import 'package:flutter/material.dart' hide DataColumn, DataRow;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/file_providers.dart';
import '../../providers/chart_providers.dart';
import '../../../domain/entities/parsed_data.dart';
import 'package:flutter/material.dart' as material show DataColumn, DataRow, DataTable, DataCell;

/// Data preview page - shows parsed data and allows chart/analysis selection
class DataPreviewPage extends ConsumerWidget {
  const DataPreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFile = ref.watch(selectedFileProvider);
    final parsedDataAsync = ref.watch(parsedDataProvider);

    if (selectedFile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Data Preview')),
        body: const Center(
          child: Text('No file selected'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(selectedFile.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(parsedDataProvider),
          ),
        ],
      ),
      body: parsedDataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error parsing file',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Go Back'),
                ),
              ],
            ),
          ),
        ),
        data: (data) {
          if (data == null) {
            return const Center(child: Text('No data'));
          }
          return _DataPreviewContent(data: data);
        },
      ),
    );
  }
}

class _DataPreviewContent extends ConsumerWidget {
  final ParsedData data;

  const _DataPreviewContent({required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // Data summary
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Row(
            children: [
              _SummaryChip(
                icon: Icons.grid_on,
                label: '${data.rowCount} rows',
              ),
              const SizedBox(width: 12),
              _SummaryChip(
                icon: Icons.view_column,
                label: '${data.columnCount} columns',
              ),
              const SizedBox(width: 12),
              _SummaryChip(
                icon: Icons.numbers,
                label: '${data.numericColumns.length} numeric',
              ),
            ],
          ),
        ),

        // Data table
        Expanded(
          child: SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: material.DataTable(
                columns: data.columns.map((col) {
                  return material.DataColumn(
                    label: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          col.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          _getTypeLabel(col.type),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                rows: data.rows.take(100).map((row) {
                  return material.DataRow(
                    cells: data.columns.map((col) {
                      final value = row.values[col.name];
                      return material.DataCell(
                        Text(
                          _formatValue(value),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                  );
                }).toList(),
              ),
            ),
          ),
        ),

        // Action buttons
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref.read(currentParsedDataProvider.notifier).state = data;
                    context.goNamed('analysis');
                  },
                  icon: const Icon(Icons.analytics),
                  label: const Text('Analyze'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    ref.read(currentParsedDataProvider.notifier).state = data;
                    context.pushNamed('chart');
                  },
                  icon: const Icon(Icons.bar_chart),
                  label: const Text('Visualize'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getTypeLabel(ColumnType type) {
    switch (type) {
      case ColumnType.numeric:
        return 'Number';
      case ColumnType.categorical:
        return 'Category';
      case ColumnType.datetime:
        return 'Date';
      case ColumnType.text:
        return 'Text';
      case ColumnType.boolean:
        return 'Boolean';
    }
  }

  String _formatValue(dynamic value) {
    if (value == null) return '-';
    if (value is double) {
      if (value == value.toInt()) {
        return value.toInt().toString();
      }
      return value.toStringAsFixed(2);
    }
    if (value is DateTime) {
      return '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
    }
    return value.toString();
  }
}

class _SummaryChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SummaryChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
