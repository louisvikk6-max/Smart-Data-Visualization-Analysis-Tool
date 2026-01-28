import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../pages/home/home_page.dart';
import '../pages/import/import_page.dart';
import '../pages/data_preview/data_preview_page.dart';
import '../pages/chart/chart_page.dart';
import '../pages/analysis/analysis_page.dart';
import '../pages/history/history_page.dart';
import '../pages/history/history_detail_page.dart';
import '../pages/settings/settings_page.dart';
import '../../l10n/app_localizations.dart';

/// App router provider
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      // Main shell with bottom navigation
      ShellRoute(
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomePage(),
            ),
          ),
          GoRoute(
            path: '/import',
            name: 'import',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ImportPage(),
            ),
          ),
          GoRoute(
            path: '/analysis',
            name: 'analysis',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AnalysisPage(),
            ),
          ),
          GoRoute(
            path: '/history',
            name: 'history',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HistoryPage(),
            ),
          ),
        ],
      ),
      // Full screen routes
      GoRoute(
        path: '/data-preview',
        name: 'data-preview',
        builder: (context, state) => const DataPreviewPage(),
      ),
      GoRoute(
        path: '/chart',
        name: 'chart',
        builder: (context, state) => const ChartPage(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/history-detail',
        name: 'history-detail',
        builder: (context, state) => const HistoryDetailPage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
});

/// Main shell with bottom navigation
class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (index) => _onItemTapped(index, context),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.upload_file_outlined),
            selectedIcon: const Icon(Icons.upload_file),
            label: l10n.import,
          ),
          NavigationDestination(
            icon: const Icon(Icons.analytics_outlined),
            selectedIcon: const Icon(Icons.analytics),
            label: l10n.analysis,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: l10n.history,
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/import')) return 1;
    if (location.startsWith('/analysis')) return 2;
    if (location.startsWith('/history')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.goNamed('home');
        break;
      case 1:
        context.goNamed('import');
        break;
      case 2:
        context.goNamed('analysis');
        break;
      case 3:
        context.goNamed('history');
        break;
    }
  }
}
