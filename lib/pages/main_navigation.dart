import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../services/monitoring_v2_service.dart';
import 'dashboard_page.dart';
import 'filament_page.dart';
import 'cost_page.dart';
import 'history_page.dart';
import 'statistics_page.dart';
import 'settings_page.dart';
import '../widgets/spool_icon.dart';
import '../widgets/common/responsive_content.dart';
import '../l10n/app_localizations.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with WidgetsBindingObserver {
  static const List<String> _screenNames = <String>[
    'dashboard',
    'filaments',
    'calculator',
    'history',
    'statistics',
    'settings',
  ];

  final MonitoringV2Service _monitoringV2 = MonitoringV2Service();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // This navigation instance represents one opening of the app shell.
    // Do not emit these events from build(), which can run many times.
    unawaited(_monitoringV2.trackEvent('app_started'));
    unawaited(_monitoringV2.trackScreen(_screenNames[_selectedIndex]));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_monitoringV2.trackEvent('app_resumed'));
    }
  }

  void _onItemTapped(int index) {
    if (index < 0 || index >= _screenNames.length ||
        index == _selectedIndex) {
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
    unawaited(_monitoringV2.trackScreen(_screenNames[index]));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final l10n = AppLocalizations.of(context)!;

    final pages = [
      DashboardPage(onNavigate: _onItemTapped),
      const FilamentPage(),
      CostPage(
        filaments: appState.filaments,
        onSaveJob: appState.addJob,
        onUpdateFilament: appState.updateFilament,
      ),
      HistoryPage(
        jobs: appState.jobs,
        onDeleteJob: appState.removeJob,
        canRestoreJob: appState.canRestoreJob,
        onUpdateJob: appState.updateJob,
      ),
      StatisticsPage(jobs: appState.jobs, filaments: appState.filaments),
      const SettingsPage(),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.black
          : const Color(0xFFE9EEF5),
      body: Column(
        children: [
          if (appState.cloudLoadFailed)
            Material(
              color: Theme.of(context).colorScheme.errorContainer,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.sync_problem,
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          Localizations.localeOf(context).languageCode == 'de'
                              ? 'Synchronisierung gesperrt. Lokal gesicherte '
                                  'Daten können angezeigt werden, sind aber '
                                  'nicht mit der Cloud abgeglichen. '
                                  'Bitte keine Daten löschen oder die App '
                                  'zurücksetzen.'
                              : 'Sync is blocked. Locally saved data may be '
                                  'shown but are not reconciled with the '
                                  'cloud. Do not delete data or reset the app.',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: ResponsiveContent(child: pages[_selectedIndex]),
          ),
        ],
      ),
      bottomNavigationBar: Builder(
        builder: (context) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return BottomNavigationBar(
            backgroundColor: isDark ? const Color(0xFF111118) : Colors.white,
            elevation: 10,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: isDark
                ? const Color(0xFF7C4DFF)
                : const Color(0xFF3B82F6),
            unselectedItemColor: isDark
                ? Colors.grey.shade400
                : Colors.grey.shade600,
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            items: [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard),
                label: l10n.dashboard,
              ),
              BottomNavigationBarItem(
                icon: SpoolIcon(size: 26),
                label: l10n.filament,
              ),
              BottomNavigationBarItem(icon: Icon(Icons.euro), label: l10n.cost),
              BottomNavigationBarItem(
                icon: Icon(Icons.history),
                label: l10n.history,
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart),
                label: l10n.statistics,
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings),
                label: l10n.settings,
              ),
            ],
          );
        },
      ),
    );
  }
}
