import 'app_localizations.dart';

class AppLocalizationsZh implements AppLocalizations {
  // App
  @override
  String get appName => 'DataViz';

  // Common
  @override
  String get settings => '\u8bbe\u7f6e';
  @override
  String get language => '\u8bed\u8a00';
  @override
  String get cancel => '\u53d6\u6d88';
  @override
  String get confirm => '\u786e\u8ba4';
  @override
  String get delete => '\u5220\u9664';
  @override
  String get share => '\u5206\u4eab';
  @override
  String get save => '\u4fdd\u5b58';
  @override
  String get close => '\u5173\u95ed';
  @override
  String get loading => '\u52a0\u8f7d\u4e2d...';
  @override
  String get error => '\u9519\u8bef';
  @override
  String get success => '\u6210\u529f';
  @override
  String get retry => '\u91cd\u8bd5';
  @override
  String get noData => '\u6682\u65e0\u6570\u636e';

  // Navigation
  @override
  String get home => '\u9996\u9875';
  @override
  String get import => '\u5bfc\u5165';
  @override
  String get analysis => '\u5206\u6790';
  @override
  String get history => '\u5386\u53f2';

  // Home Page
  @override
  String get welcomeTitle => '\u6b22\u8fce\u4f7f\u7528 DataViz';
  @override
  String get welcomeSubtitle => '\u5bfc\u5165\u6570\u636e\u6587\u4ef6\u8fdb\u884c\u53ef\u89c6\u5316\u548c\u5206\u6790';
  @override
  String get quickActions => '\u5feb\u6377\u64cd\u4f5c';
  @override
  String get importFile => '\u5bfc\u5165\u6587\u4ef6';
  @override
  String get selectFromDevice => '\u4ece\u8bbe\u5907\u9009\u62e9';
  @override
  String get viewInsights => '\u67e5\u770b\u6d1e\u5bdf';
  @override
  String get recentFiles => '\u6700\u8fd1\u6587\u4ef6';
  @override
  String get clearAll => '\u6e05\u7a7a';
  @override
  String get noRecentFiles => '\u6682\u65e0\u6700\u8fd1\u6587\u4ef6';
  @override
  String get shareFileHint => '\u4ece\u5fae\u4fe1\u6216QQ\u5206\u4eab\u6587\u4ef6\u5373\u53ef\u5bfc\u5165';

  // Import Page
  @override
  String get importData => '\u5bfc\u5165\u6570\u636e';
  @override
  String get dragDropHint => '\u62d6\u653e\u6587\u4ef6\u5230\u6b64\u5904';
  @override
  String get orText => '\u6216';
  @override
  String get browseFiles => '\u6d4f\u89c8\u6587\u4ef6';
  @override
  String get supportedFormats => '\u652f\u6301\u683c\u5f0f: Excel, CSV, JSON';
  @override
  String get fileSelected => '\u5df2\u9009\u62e9\u6587\u4ef6';
  @override
  String get parseFile => '\u89e3\u6790\u6587\u4ef6';
  @override
  String get parsing => '\u89e3\u6790\u4e2d...';

  // Analysis Page
  @override
  String get dataOverview => '\u6570\u636e\u6982\u89c8';
  @override
  String get rows => '\u884c\u6570';
  @override
  String get columns => '\u5217\u6570';
  @override
  String get numeric => '\u6570\u503c\u5217';
  @override
  String get anomalies => '\u5f02\u5e38\u503c';
  @override
  String get keyInsights => '\u5173\u952e\u6d1e\u5bdf';
  @override
  String get statistics => '\u7edf\u8ba1\u5206\u6790';
  @override
  String get correlations => '\u76f8\u5173\u6027\u5206\u6790';
  @override
  String get noDataToAnalyze => '\u6682\u65e0\u6570\u636e\u53ef\u5206\u6790';
  @override
  String get importFileFirst => '\u8bf7\u5148\u5bfc\u5165\u6587\u4ef6\u4ee5\u67e5\u770b\u5206\u6790';
  @override
  String get noNumericColumns => '\u672a\u627e\u5230\u53ef\u7528\u4e8e\u7edf\u8ba1\u5206\u6790\u7684\u6570\u503c\u5217';
  @override
  String get mean => '\u5747\u503c';
  @override
  String get median => '\u4e2d\u4f4d\u6570';
  @override
  String get mode => '\u4f17\u6570';
  @override
  String get stdDev => '\u6807\u51c6\u5dee';
  @override
  String get variance => '\u65b9\u5dee';
  @override
  String get min => '\u6700\u5c0f\u503c';
  @override
  String get max => '\u6700\u5927\u503c';
  @override
  String get range => '\u8303\u56f4';
  @override
  String get count => '\u8ba1\u6570';
  @override
  String get q1 => '\u7b2c\u4e00\u56db\u5206\u4f4d';
  @override
  String get q3 => '\u7b2c\u4e09\u56db\u5206\u4f4d';
  @override
  String get iqr => '\u56db\u5206\u4f4d\u8ddd';
  @override
  String get skewness => '\u504f\u5ea6';
  @override
  String get kurtosis => '\u5cf0\u5ea6';
  @override
  String get strongPositiveCorrelation => '\u5f3a\u6b63\u76f8\u5173';
  @override
  String get strongNegativeCorrelation => '\u5f3a\u8d1f\u76f8\u5173';
  @override
  String get anomalyDetected => '\u68c0\u6d4b\u5230\u5f02\u5e38';
  @override
  String get highAnomaly => '\u504f\u9ad8';
  @override
  String get lowAnomaly => '\u504f\u4f4e';
  @override
  String get deviationFromNormal => '\u504f\u79bb\u6b63\u5e38\u503c';

  // Settings Page
  @override
  String get languageSettings => '\u8bed\u8a00\u8bbe\u7f6e';
  @override
  String get chinese => '\u4e2d\u6587';
  @override
  String get english => 'English';
  @override
  String get themeSettings => '\u4e3b\u9898\u8bbe\u7f6e';
  @override
  String get darkMode => '\u6df1\u8272\u6a21\u5f0f';
  @override
  String get about => '\u5173\u4e8e';
  @override
  String get version => '\u7248\u672c';

  // History Page
  @override
  String get analysisHistory => '\u5206\u6790\u5386\u53f2';
  @override
  String get noHistory => '\u6682\u65e0\u5206\u6790\u5386\u53f2';
  @override
  String get deleteHistory => '\u5220\u9664\u8bb0\u5f55';
  @override
  String get viewDetails => '\u67e5\u770b\u8be6\u60c5';
  @override
  String get clearHistory => '\u6e05\u7a7a\u5386\u53f2';
  @override
  String get confirmClearHistory => '\u786e\u5b9a\u8981\u6e05\u7a7a\u6240\u6709\u5386\u53f2\u8bb0\u5f55\u5417\uff1f';
  @override
  String get historyDeleted => '\u5386\u53f2\u8bb0\u5f55\u5df2\u5220\u9664';
  @override
  String get savedAt => '\u4fdd\u5b58\u4e8e';
  @override
  String get reloadFile => '\u91cd\u65b0\u52a0\u8f7d\u6587\u4ef6';
  @override
  String get fileNotFound => '\u539f\u59cb\u6587\u4ef6\u4e0d\u5b58\u5728';

  // Report
  @override
  String get generateReport => '\u751f\u6210\u62a5\u544a';
  @override
  String get shareReport => '\u5206\u4eab\u62a5\u544a';
  @override
  String get exportAsPdf => '\u5bfc\u51fa\u4e3a PDF';
  @override
  String get exportAsImage => '\u5bfc\u51fa\u4e3a\u56fe\u7247';
  @override
  String get reportGenerated => '\u62a5\u544a\u751f\u6210\u6210\u529f';
  @override
  String get shareAs => '\u5206\u4eab\u4e3a';
  @override
  String get dataAnalysisReport => '\u6570\u636e\u5206\u6790\u62a5\u544a';
  @override
  String get generatedAt => '\u751f\u6210\u65f6\u95f4';
  @override
  String get summary => '\u6458\u8981';
  @override
  String get insights => '\u6d1e\u5bdf';

  // Chart
  @override
  String get chart => '\u56fe\u8868';
  @override
  String get selectChartType => '\u9009\u62e9\u56fe\u8868\u7c7b\u578b';
  @override
  String get barChart => '\u67f1\u72b6\u56fe';
  @override
  String get lineChart => '\u6298\u7ebf\u56fe';
  @override
  String get pieChart => '\u997c\u56fe';
  @override
  String get scatterChart => '\u6563\u70b9\u56fe';
  @override
  String get radarChart => '\u96f7\u8fbe\u56fe';

  // Data Preview
  @override
  String get dataPreview => '\u6570\u636e\u9884\u89c8';
  @override
  String get analyze => '\u5206\u6790';
  @override
  String get visualize => '\u53ef\u89c6\u5316';

  // Errors
  @override
  String get errorLoadingData => '\u52a0\u8f7d\u6570\u636e\u51fa\u9519';
  @override
  String get errorParsingFile => '\u89e3\u6790\u6587\u4ef6\u51fa\u9519';
  @override
  String get errorSavingData => '\u4fdd\u5b58\u6570\u636e\u51fa\u9519';
  @override
  String get errorGeneratingReport => '\u751f\u6210\u62a5\u544a\u51fa\u9519';

  // Messages
  @override
  String get analysisSaved => '\u5206\u6790\u7ed3\u679c\u5df2\u4fdd\u5b58';
  @override
  String get reportShared => '\u62a5\u544a\u5206\u4eab\u6210\u529f';
  @override
  String get fileParsedSuccessfully => '\u6587\u4ef6\u89e3\u6790\u6210\u529f';

  // Formats
  @override
  String rowsCount(int count) => '$count \u884c';
  @override
  String columnsCount(int count) => '$count \u5217';
  @override
  String anomaliesCount(int count) => '$count \u4e2a\u5f02\u5e38';
  @override
  String correlationValue(double value) => '${(value * 100).toStringAsFixed(0)}%';

  // Import Page - Additional
  @override
  String get selectFile => '\u9009\u62e9\u6587\u4ef6';
  @override
  String get chooseFromDeviceStorage => '\u4ece\u8bbe\u5907\u5b58\u50a8\u9009\u62e9';
  @override
  String get fromWeChatQQ => '\u4ece\u5fae\u4fe1/QQ\u5bfc\u5165';
  @override
  String get shareFromMessagingApp => '\u4ece\u804a\u5929\u5e94\u7528\u5206\u4eab\u6587\u4ef6';
  @override
  String get supportedFormatsTitle => '\u652f\u6301\u7684\u683c\u5f0f';
  @override
  String get tips => '\u63d0\u793a';
  @override
  String get tipHeader => '\u786e\u4fdd\u6570\u636e\u7b2c\u4e00\u884c\u4e3a\u8868\u5934';
  @override
  String get tipConsistentTypes => '\u6bcf\u5217\u4f7f\u7528\u4e00\u81f4\u7684\u6570\u636e\u7c7b\u578b';
  @override
  String get tipRemoveEmptyRows => '\u5220\u9664\u7a7a\u884c\u4ee5\u83b7\u5f97\u66f4\u597d\u7684\u5206\u6790\u6548\u679c';
  @override
  String get howToShareTitle => '\u5982\u4f55\u4ece\u5fae\u4fe1/QQ\u5206\u4eab';
  @override
  String get shareStep1 => '\u5728\u5fae\u4fe1\u6216QQ\u4e2d\u6253\u5f00\u6587\u4ef6';
  @override
  String get shareStep2 => '\u70b9\u51fb\u5206\u4eab\u6309\u94ae';
  @override
  String get shareStep3 => '\u9009\u62e9\u201c\u7528\u5176\u4ed6\u5e94\u7528\u6253\u5f00\u201d';
  @override
  String get shareStep4 => '\u9009\u62e9 DataViz';
  @override
  String get gotIt => '\u77e5\u9053\u4e86';

  // Settings - Author
  @override
  String get authorEmail => '\u4f5c\u8005\u90ae\u7bb1';

  // Data Quality
  @override
  String get dataQuality => '\u6570\u636e\u8d28\u91cf';
  @override
  String get completenessScore => '\u5b8c\u6574\u6027\u8bc4\u5206';
  @override
  String get duplicateRows => '\u91cd\u590d\u884c';
  @override
  String get missingValues => '\u7f3a\u5931\u503c';
  @override
  String get dataType => '\u6570\u636e\u7c7b\u578b';
  @override
  String get excellent => '\u4f18\u79c0';
  @override
  String get good => '\u826f\u597d';
  @override
  String get fair => '\u4e00\u822c';
  @override
  String get poor => '\u8f83\u5dee';

  // Distribution Analysis
  @override
  String get distribution => '\u5206\u5e03\u5206\u6790';
  @override
  String get normalDistribution => '\u6b63\u6001\u5206\u5e03';
  @override
  String get leftSkewed => '\u5de6\u504f\u5206\u5e03';
  @override
  String get rightSkewed => '\u53f3\u504f\u5206\u5e03';
  @override
  String get uniform => '\u5747\u5300\u5206\u5e03';

  // Categorical Analysis
  @override
  String get categoryAnalysis => '\u5206\u7c7b\u53d8\u91cf\u5206\u6790';
  @override
  String get uniqueValues => '\u552f\u4e00\u503c';
  @override
  String get frequency => '\u9891\u7387';
  @override
  String get topCategories => '\u4e3b\u8981\u7c7b\u522b';

  // Share Report - Localized
  @override
  String get shareReportTitle => '\u6570\u636e\u5206\u6790\u62a5\u544a';
  @override
  String get shareReportRows => '\u884c\u6570';
  @override
  String get shareReportColumns => '\u5217\u6570';
  @override
  String get shareReportNumeric => '\u6570\u503c\u5217';
  @override
  String get shareReportAnomalies => '\u5f02\u5e38\u503c';
  @override
  String get shareReportKeyInsights => '\u5173\u952e\u6d1e\u5bdf';
  @override
  String get shareReportStatistics => '\u7edf\u8ba1\u6458\u8981';
  @override
  String get shareReportGeneratedBy => '\u7531 DataViz \u751f\u6210';
  @override
  String get shareReportGeneratedAt => '\u751f\u6210\u65f6\u95f4';
  @override
  String get shareReportDataQuality => '\u6570\u636e\u8d28\u91cf';
  @override
  String get shareReportDistribution => '\u5206\u5e03\u7c7b\u578b';
  @override
  String shareReportAnomaliesFound(int count) => '\u53d1\u73b0 $count \u4e2a\u6f5c\u5728\u5f02\u5e38\u503c';
  @override
  String shareReportCorrelation(String col1, String col2, int percent, bool positive) =>
      '$col1 \u548c $col2 \u5448${positive ? "\u5f3a\u6b63" : "\u5f3a\u8d1f"}\u76f8\u5173 ($percent%)';
  @override
  String shareReportHighVariability(String column, String stdDev) =>
      '$column \u5177\u6709\u6700\u9ad8\u53d8\u5f02\u6027 (\u6807\u51c6\u5dee: $stdDev)';
  @override
  String shareReportMissingPercent(String column, double percent) =>
      '$column \u7f3a\u5931 ${percent.toStringAsFixed(1)}%';
  @override
  String shareReportDistributionType(String column, String type) =>
      '$column: $type';
}
