import 'app_localizations.dart';

class AppLocalizationsEn implements AppLocalizations {
  // App
  @override
  String get appName => 'DataViz';

  // Common
  @override
  String get settings => 'Settings';
  @override
  String get language => 'Language';
  @override
  String get cancel => 'Cancel';
  @override
  String get confirm => 'Confirm';
  @override
  String get delete => 'Delete';
  @override
  String get share => 'Share';
  @override
  String get save => 'Save';
  @override
  String get close => 'Close';
  @override
  String get loading => 'Loading...';
  @override
  String get error => 'Error';
  @override
  String get success => 'Success';
  @override
  String get retry => 'Retry';
  @override
  String get noData => 'No data';

  // Navigation
  @override
  String get home => 'Home';
  @override
  String get import => 'Import';
  @override
  String get analysis => 'Analysis';
  @override
  String get history => 'History';

  // Home Page
  @override
  String get welcomeTitle => 'Welcome to DataViz';
  @override
  String get welcomeSubtitle => 'Import data files to visualize and analyze';
  @override
  String get quickActions => 'Quick Actions';
  @override
  String get importFile => 'Import File';
  @override
  String get selectFromDevice => 'Select from device';
  @override
  String get viewInsights => 'View insights';
  @override
  String get recentFiles => 'Recent Files';
  @override
  String get clearAll => 'Clear All';
  @override
  String get noRecentFiles => 'No recent files';
  @override
  String get shareFileHint => 'Share files from WeChat or QQ to import';

  // Import Page
  @override
  String get importData => 'Import Data';
  @override
  String get dragDropHint => 'Drag and drop files here';
  @override
  String get orText => 'or';
  @override
  String get browseFiles => 'Browse Files';
  @override
  String get supportedFormats => 'Supported formats: Excel, CSV, JSON';
  @override
  String get fileSelected => 'File selected';
  @override
  String get parseFile => 'Parse File';
  @override
  String get parsing => 'Parsing...';

  // Analysis Page
  @override
  String get dataOverview => 'Data Overview';
  @override
  String get rows => 'Rows';
  @override
  String get columns => 'Columns';
  @override
  String get numeric => 'Numeric';
  @override
  String get anomalies => 'Anomalies';
  @override
  String get keyInsights => 'Key Insights';
  @override
  String get statistics => 'Statistics';
  @override
  String get correlations => 'Correlations';
  @override
  String get noDataToAnalyze => 'No data to analyze';
  @override
  String get importFileFirst => 'Import a file first to see analysis';
  @override
  String get noNumericColumns => 'No numeric columns found for statistical analysis';
  @override
  String get mean => 'Mean';
  @override
  String get median => 'Median';
  @override
  String get mode => 'Mode';
  @override
  String get stdDev => 'Std Dev';
  @override
  String get variance => 'Variance';
  @override
  String get min => 'Min';
  @override
  String get max => 'Max';
  @override
  String get range => 'Range';
  @override
  String get count => 'Count';
  @override
  String get q1 => 'Q1';
  @override
  String get q3 => 'Q3';
  @override
  String get iqr => 'IQR';
  @override
  String get skewness => 'Skewness';
  @override
  String get kurtosis => 'Kurtosis';
  @override
  String get strongPositiveCorrelation => 'Strong Positive Correlations';
  @override
  String get strongNegativeCorrelation => 'Strong Negative Correlations';
  @override
  String get anomalyDetected => 'Anomaly Detected';
  @override
  String get highAnomaly => 'High';
  @override
  String get lowAnomaly => 'Low';
  @override
  String get deviationFromNormal => 'deviation from normal';

  // Settings Page
  @override
  String get languageSettings => 'Language Settings';
  @override
  String get chinese => 'Chinese';
  @override
  String get english => 'English';
  @override
  String get themeSettings => 'Theme Settings';
  @override
  String get darkMode => 'Dark Mode';
  @override
  String get about => 'About';
  @override
  String get version => 'Version';

  // History Page
  @override
  String get analysisHistory => 'Analysis History';
  @override
  String get noHistory => 'No analysis history yet';
  @override
  String get deleteHistory => 'Delete History';
  @override
  String get viewDetails => 'View Details';
  @override
  String get clearHistory => 'Clear History';
  @override
  String get confirmClearHistory => 'Are you sure you want to clear all history?';
  @override
  String get historyDeleted => 'History deleted';
  @override
  String get savedAt => 'Saved at';
  @override
  String get reloadFile => 'Reload File';
  @override
  String get fileNotFound => 'Original file not found';

  // Report
  @override
  String get generateReport => 'Generate Report';
  @override
  String get shareReport => 'Share Report';
  @override
  String get exportAsPdf => 'Export as PDF';
  @override
  String get exportAsImage => 'Export as Image';
  @override
  String get reportGenerated => 'Report generated successfully';
  @override
  String get shareAs => 'Share as';
  @override
  String get dataAnalysisReport => 'Data Analysis Report';
  @override
  String get generatedAt => 'Generated at';
  @override
  String get summary => 'Summary';
  @override
  String get insights => 'Insights';

  // Chart
  @override
  String get chart => 'Chart';
  @override
  String get selectChartType => 'Select Chart Type';
  @override
  String get barChart => 'Bar Chart';
  @override
  String get lineChart => 'Line Chart';
  @override
  String get pieChart => 'Pie Chart';
  @override
  String get scatterChart => 'Scatter Chart';
  @override
  String get radarChart => 'Radar Chart';

  // Data Preview
  @override
  String get dataPreview => 'Data Preview';
  @override
  String get analyze => 'Analyze';
  @override
  String get visualize => 'Visualize';

  // Errors
  @override
  String get errorLoadingData => 'Error loading data';
  @override
  String get errorParsingFile => 'Error parsing file';
  @override
  String get errorSavingData => 'Error saving data';
  @override
  String get errorGeneratingReport => 'Error generating report';

  // Messages
  @override
  String get analysisSaved => 'Analysis saved to history';
  @override
  String get reportShared => 'Report shared successfully';
  @override
  String get fileParsedSuccessfully => 'File parsed successfully';

  // Formats
  @override
  String rowsCount(int count) => '$count rows';
  @override
  String columnsCount(int count) => '$count columns';
  @override
  String anomaliesCount(int count) => '$count anomalies';
  @override
  String correlationValue(double value) => '${(value * 100).toStringAsFixed(0)}%';

  // Import Page - Additional
  @override
  String get selectFile => 'Select File';
  @override
  String get chooseFromDeviceStorage => 'Choose from device storage';
  @override
  String get fromWeChatQQ => 'From WeChat/QQ';
  @override
  String get shareFromMessagingApp => 'Share a file from messaging app';
  @override
  String get supportedFormatsTitle => 'Supported Formats';
  @override
  String get tips => 'Tips';
  @override
  String get tipHeader => 'Ensure your data has headers in the first row';
  @override
  String get tipConsistentTypes => 'Use consistent data types in each column';
  @override
  String get tipRemoveEmptyRows => 'Remove empty rows for better analysis';
  @override
  String get howToShareTitle => 'How to Share from WeChat/QQ';
  @override
  String get shareStep1 => 'Open the file in WeChat or QQ';
  @override
  String get shareStep2 => 'Tap the share button';
  @override
  String get shareStep3 => 'Select "Open with other app"';
  @override
  String get shareStep4 => 'Choose DataViz';
  @override
  String get gotIt => 'Got it';

  // Settings - Author
  @override
  String get authorEmail => 'Author Email';

  // Data Quality
  @override
  String get dataQuality => 'Data Quality';
  @override
  String get completenessScore => 'Completeness Score';
  @override
  String get duplicateRows => 'Duplicate Rows';
  @override
  String get missingValues => 'Missing Values';
  @override
  String get dataType => 'Data Type';
  @override
  String get excellent => 'Excellent';
  @override
  String get good => 'Good';
  @override
  String get fair => 'Fair';
  @override
  String get poor => 'Poor';

  // Distribution Analysis
  @override
  String get distribution => 'Distribution';
  @override
  String get normalDistribution => 'Normal Distribution';
  @override
  String get leftSkewed => 'Left Skewed';
  @override
  String get rightSkewed => 'Right Skewed';
  @override
  String get uniform => 'Uniform';

  // Categorical Analysis
  @override
  String get categoryAnalysis => 'Category Analysis';
  @override
  String get uniqueValues => 'Unique Values';
  @override
  String get frequency => 'Frequency';
  @override
  String get topCategories => 'Top Categories';

  // Share Report - Localized
  @override
  String get shareReportTitle => 'Data Analysis Report';
  @override
  String get shareReportRows => 'Rows';
  @override
  String get shareReportColumns => 'Columns';
  @override
  String get shareReportNumeric => 'Numeric';
  @override
  String get shareReportAnomalies => 'Anomalies';
  @override
  String get shareReportKeyInsights => 'Key Insights';
  @override
  String get shareReportStatistics => 'Statistics Summary';
  @override
  String get shareReportGeneratedBy => 'Generated by DataViz';
  @override
  String get shareReportGeneratedAt => 'Generated at';
  @override
  String get shareReportDataQuality => 'Data Quality';
  @override
  String get shareReportDistribution => 'Distribution';
  @override
  String shareReportAnomaliesFound(int count) => 'Found $count potential anomalies in the data';
  @override
  String shareReportCorrelation(String col1, String col2, int percent, bool positive) =>
      '$col1 and $col2 are strongly ${positive ? "positively" : "negatively"} correlated ($percent%)';
  @override
  String shareReportHighVariability(String column, String stdDev) =>
      '$column has the highest variability (std dev: $stdDev)';
  @override
  String shareReportMissingPercent(String column, double percent) =>
      '$column is missing ${percent.toStringAsFixed(1)}%';
  @override
  String shareReportDistributionType(String column, String type) =>
      '$column: $type';
}
