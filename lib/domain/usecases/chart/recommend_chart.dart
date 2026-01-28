import '../../entities/parsed_data.dart';
import '../../entities/chart_data.dart';

/// Use case to recommend charts based on data characteristics
class RecommendChart {
  /// Analyze data and recommend suitable chart types
  List<ChartRecommendation> execute(ParsedData data) {
    final recommendations = <ChartRecommendation>[];

    final numericCols = data.columns
        .where((c) => c.type == ColumnType.numeric)
        .toList();
    final categoricalCols = data.columns
        .where((c) => c.type == ColumnType.categorical)
        .toList();
    final datetimeCols = data.columns
        .where((c) => c.type == ColumnType.datetime)
        .toList();

    // Rule 1: Time series + numeric -> Line chart
    if (datetimeCols.isNotEmpty && numericCols.isNotEmpty) {
      recommendations.add(ChartRecommendation(
        chartType: ChartType.line,
        priority: 1,
        xColumn: datetimeCols.first.name,
        yColumns: numericCols.map((c) => c.name).toList(),
        reason: '时间序列数据适合使用折线图展示趋势',
      ));
    }

    // Rule 2: Categorical + numeric -> Bar chart
    if (categoricalCols.isNotEmpty && numericCols.isNotEmpty) {
      final catCol = categoricalCols.first;
      final uniqueCount = _getUniqueCount(data, catCol.name);

      if (uniqueCount <= 15) {
        recommendations.add(ChartRecommendation(
          chartType: ChartType.bar,
          priority: 2,
          xColumn: catCol.name,
          yColumns: [numericCols.first.name],
          reason: '分类数据适合使用柱状图比较各类别数值',
        ));

        // Rule 3: Few categories -> Pie chart
        if (uniqueCount <= 8) {
          recommendations.add(ChartRecommendation(
            chartType: ChartType.pie,
            priority: 3,
            xColumn: catCol.name,
            yColumns: [numericCols.first.name],
            reason: '少量分类适合使用饼图展示占比',
          ));
        }
      }
    }

    // Rule 4: Two numeric variables -> Scatter plot
    if (numericCols.length >= 2) {
      recommendations.add(ChartRecommendation(
        chartType: ChartType.scatter,
        priority: 4,
        xColumn: numericCols[0].name,
        yColumns: [numericCols[1].name],
        reason: '两个数值变量适合使用散点图探索相关性',
      ));
    }

    // Rule 5: Multiple numeric variables -> Radar chart
    if (numericCols.length >= 3 && numericCols.length <= 8) {
      recommendations.add(ChartRecommendation(
        chartType: ChartType.radar,
        priority: 5,
        xColumn: categoricalCols.isNotEmpty ? categoricalCols.first.name : null,
        yColumns: numericCols.map((c) => c.name).toList(),
        reason: '多维数值数据适合使用雷达图进行对比',
      ));
    }

    // Rule 6: Numeric matrix -> Heatmap
    if (numericCols.length >= 3) {
      recommendations.add(ChartRecommendation(
        chartType: ChartType.heatmap,
        priority: 6,
        xColumn: null,
        yColumns: numericCols.map((c) => c.name).toList(),
        reason: '多变量相关性适合使用热力图展示',
      ));
    }

    // Rule 7: Single numeric -> Gauge (for single value display)
    if (numericCols.isNotEmpty && data.rowCount == 1) {
      recommendations.add(ChartRecommendation(
        chartType: ChartType.gauge,
        priority: 7,
        xColumn: null,
        yColumns: [numericCols.first.name],
        reason: '单一数值适合使用仪表盘展示',
      ));
    }

    // Rule 8: Time series with area
    if (datetimeCols.isNotEmpty && numericCols.isNotEmpty) {
      recommendations.add(ChartRecommendation(
        chartType: ChartType.area,
        priority: 8,
        xColumn: datetimeCols.first.name,
        yColumns: numericCols.take(3).map((c) => c.name).toList(),
        reason: '时间序列可使用面积图展示累积效果',
      ));
    }

    // Sort by priority
    recommendations.sort((a, b) => a.priority.compareTo(b.priority));

    return recommendations;
  }

  /// Get unique value count for a column
  int _getUniqueCount(ParsedData data, String columnName) {
    final values = data.rows
        .map((r) => r.values[columnName])
        .where((v) => v != null)
        .map((v) => v.toString())
        .toSet();
    return values.length;
  }
}
