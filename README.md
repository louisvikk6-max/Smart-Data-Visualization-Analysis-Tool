# DataViz - Data Visualization App

A Flutter app for visualizing and analyzing data from Excel, CSV, and JSON files.

## Features

- **File Import**: Receive files shared from WeChat/QQ or select from device storage
- **Data Parsing**: Automatic parsing of Excel (.xlsx/.xls), CSV, and JSON files
- **Smart Visualization**: Automatic chart recommendations based on data characteristics
- **Chart Types**: Bar, Line, Pie, Donut, Scatter, Radar, Area charts
- **Data Analysis**:
  - Descriptive statistics (mean, median, std dev, quartiles)
  - Anomaly detection (IQR method)
  - Correlation analysis
  - Trend prediction

## Getting Started

### Prerequisites

1. Install Flutter SDK (3.2.0 or higher)
   - Download from: https://docs.flutter.dev/get-started/install
   - Or use: `winget install Flutter.Flutter`

2. Setup Flutter:
   ```bash
   flutter doctor
   ```

### Installation

1. Navigate to the project directory:
   ```bash
   cd data_viz_app
   ```

2. Get dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

### Building

For Android:
```bash
flutter build apk
```

For iOS:
```bash
flutter build ios
```

## Usage

1. **Import Data**:
   - Share a file from WeChat/QQ to the app
   - Or tap "Import" and select a file from your device

2. **Preview Data**:
   - View the parsed data in a table format
   - Check column types (numeric, categorical, datetime)

3. **Visualize**:
   - Select chart type
   - Choose X and Y columns
   - Customize chart options

4. **Analyze**:
   - View statistics for each numeric column
   - Check for anomalies
   - Explore correlations between variables

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── core/                     # Core utilities and theme
├── data/                     # Data layer (parsers, repositories)
├── domain/                   # Domain layer (entities, use cases)
├── presentation/             # UI layer (pages, widgets, providers)
└── services/                 # Services (share intent handling)
```

## Supported File Formats

| Format | Extensions | Notes |
|--------|------------|-------|
| Excel | .xlsx, .xls | First sheet is parsed |
| CSV | .csv | Auto-detects delimiter |
| JSON | .json | Flattens nested objects |

## License

This project is open source.
