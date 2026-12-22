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
import '../widgets/navigation/adaptive_main_navigation.dart';
import '../widgets/common/responsive_content.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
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
    unawaited(_monitoringV2.trackScreen(_screenNames[_selectedIndex]));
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
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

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

    return AdaptiveMainNavigation(
      selectedIndex: _selectedIndex,
      onDestinationSelected: _onItemTapped,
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
            key: const ValueKey('active-main-page'),
            child: ResponsiveContent(child: pages[_selectedIndex]),
          ),
        ],
      ),
    );
  }
}
