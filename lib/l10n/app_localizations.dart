import 'package:flutter/material.dart';
import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

abstract class AppLocalizations {
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  // App
  String get appName;

  // Common
  String get settings;
  String get language;
  String get cancel;
  String get confirm;
  String get delete;
  String get share;
  String get save;
  String get close;
  String get loading;
  String get error;
  String get success;
  String get retry;
  String get noData;

  // Navigation
  String get home;
  String get import;
  String get analysis;
  String get history;

  // Home Page
  String get welcomeTitle;
  String get welcomeSubtitle;
  String get quickActions;
  String get importFile;
  String get selectFromDevice;
  String get viewInsights;
  String get recentFiles;
  String get clearAll;
  String get noRecentFiles;
  String get shareFileHint;

  // Import Page
  String get importData;
  String get dragDropHint;
  String get orText;
  String get browseFiles;
  String get supportedFormats;
  String get fileSelected;
  String get parseFile;
  String get parsing;

  // Analysis Page
  String get dataOverview;
  String get rows;
  String get columns;
  String get numeric;
  String get anomalies;
  String get keyInsights;
  String get statistics;
  String get correlations;
  String get noDataToAnalyze;
  String get importFileFirst;
  String get noNumericColumns;
  String get mean;
  String get median;
  String get mode;
  String get stdDev;
  String get variance;
  String get min;
  String get max;
  String get range;
  String get count;
  String get q1;
  String get q3;
  String get iqr;
  String get skewness;
  String get kurtosis;
  String get strongPositiveCorrelation;
  String get strongNegativeCorrelation;
  String get anomalyDetected;
  String get highAnomaly;
  String get lowAnomaly;
  String get deviationFromNormal;

  // Settings Page
  String get languageSettings;
  String get chinese;
  String get english;
  String get themeSettings;
  String get darkMode;
  String get about;
  String get version;

  // History Page
  String get analysisHistory;
  String get noHistory;
  String get deleteHistory;
  String get viewDetails;
  String get clearHistory;
  String get confirmClearHistory;
  String get historyDeleted;
  String get savedAt;
  String get reloadFile;
  String get fileNotFound;

  // Report
  String get generateReport;
  String get shareReport;
  String get exportAsPdf;
  String get exportAsImage;
  String get reportGenerated;
  String get shareAs;
  String get dataAnalysisReport;
  String get generatedAt;
  String get summary;
  String get insights;

  // Chart
  String get chart;
  String get selectChartType;
  String get barChart;
  String get lineChart;
  String get pieChart;
  String get scatterChart;
  String get radarChart;

  // Data Preview
  String get dataPreview;
  String get analyze;
  String get visualize;

  // Errors
  String get errorLoadingData;
  String get errorParsingFile;
  String get errorSavingData;
  String get errorGeneratingReport;

  // Messages
  String get analysisSaved;
  String get reportShared;
  String get fileParsedSuccessfully;

  // Formats
  String rowsCount(int count);
  String columnsCount(int count);
  String anomaliesCount(int count);
  String correlationValue(double value);

  // Import Page - Additional
  String get selectFile;
  String get chooseFromDeviceStorage;
  String get fromWeChatQQ;
  String get shareFromMessagingApp;
  String get supportedFormatsTitle;
  String get tips;
  String get tipHeader;
  String get tipConsistentTypes;
  String get tipRemoveEmptyRows;
  String get howToShareTitle;
  String get shareStep1;
  String get shareStep2;
  String get shareStep3;
  String get shareStep4;
  String get gotIt;

  // Settings - Author
  String get authorEmail;

  // Data Quality
  String get dataQuality;
  String get completenessScore;
  String get duplicateRows;
  String get missingValues;
  String get dataType;
  String get excellent;
  String get good;
  String get fair;
  String get poor;

  // Distribution Analysis
  String get distribution;
  String get normalDistribution;
  String get leftSkewed;
  String get rightSkewed;
  String get uniform;

  // Categorical Analysis
  String get categoryAnalysis;
  String get uniqueValues;
  String get frequency;
  String get topCategories;

  // Share Report - Localized
  String get shareReportTitle;
  String get shareReportRows;
  String get shareReportColumns;
  String get shareReportNumeric;
  String get shareReportAnomalies;
  String get shareReportKeyInsights;
  String get shareReportStatistics;
  String get shareReportGeneratedBy;
  String get shareReportGeneratedAt;
  String get shareReportDataQuality;
  String get shareReportDistribution;
  String shareReportAnomaliesFound(int count);
  String shareReportCorrelation(String col1, String col2, int percent, bool positive);
  String shareReportHighVariability(String column, String stdDev);
  String shareReportMissingPercent(String column, double percent);
  String shareReportDistributionType(String column, String type);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'zh'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    switch (locale.languageCode) {
      case 'zh':
        return AppLocalizationsZh();
      case 'en':
      default:
        return AppLocalizationsEn();
    }
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
