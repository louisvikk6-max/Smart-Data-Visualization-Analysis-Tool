import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'presentation/router/app_router.dart';
import 'presentation/providers/locale_provider.dart';
import 'core/theme/app_theme.dart';
import 'services/share_intent_service.dart';
import 'data/models/app_settings.dart';
import 'data/models/analysis_history.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local storage
  await Hive.initFlutter();

  // Register Hive TypeAdapters
  Hive.registerAdapter(AppSettingsAdapter());
  Hive.registerAdapter(AnalysisHistoryAdapter());
  Hive.registerAdapter(StatisticsSnapshotAdapter());

  runApp(
    const ProviderScope(
      child: DataVizApp(),
    ),
  );
}

class DataVizApp extends ConsumerStatefulWidget {
  const DataVizApp({super.key});

  @override
  ConsumerState<DataVizApp> createState() => _DataVizAppState();
}

class _DataVizAppState extends ConsumerState<DataVizApp> {
  @override
  void initState() {
    super.initState();
    // Initialize share intent service to receive files from WeChat/QQ (not on web)
    if (!kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(shareIntentServiceProvider).initialize();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(localeProvider);

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp.router(
          title: 'DataViz',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          routerConfig: router,
          locale: locale,
          supportedLocales: const [
            Locale('zh'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        );
      },
    );
  }
}
