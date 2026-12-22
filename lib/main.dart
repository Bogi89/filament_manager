import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'state/app_state.dart';
import 'l10n/app_localizations.dart';
import 'services/filament_catalog_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'services/hive_test_service.dart';
import 'auth/pages/auth_gate.dart';
import 'auth/pages/paddle_test_page.dart';
import 'legal/premium_page.dart';
import 'legal/privacy_policy_page.dart';
import 'legal/terms_of_service_page.dart';
import 'legal/withdrawal_page.dart';
import 'legal/refund_policy_page.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'admin/admin_monitoring_page.dart';

// 🔥 Neues Theme importieren
import 'theme/app_theme.dart';
import 'auth/widgets/account_deletion_startup_gate.dart';
import 'services/account_deletion_recovery_service.dart';
import 'services/account_deletion_recovery_dependencies.dart';
import 'services/account_deletion_status_service.dart';
import 'services/firebase_initialization_service.dart';
import 'services/guest_analytics_service.dart';
import 'services/monitoring_v2_service.dart';
import 'widgets/monitoring_lifecycle.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  await FirebaseInitializationService.initialize();

  await GuestAnalyticsService.clearLegacyAnalyticsData();

  await Hive.initFlutter();

  await HiveTestService.saveTestValue('Sakura Pink');

  await FilamentCatalogService.loadCatalog();

  final journal = AccountDeletionStatusService();
  final monitoring = MonitoringV2Service();
  runApp(MonitoringLifecycle(
    trackEvent: monitoring.trackEvent,
    child: AccountDeletionStartupGate(
      recovery: AccountDeletionRecoveryService(
        journal: journal,
        dependencies: FirebaseAccountDeletionRecoveryDependencies(),
      ),
      child: const MyApp(),
    ),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      locale: appState.locale,

      supportedLocales: AppLocalizations.supportedLocales,

      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      themeMode: appState.themeMode,

      // 🔥 Neues Design-System Theme
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      routes: {
        '/': (_) => const AuthGate(),
        '/premium': (_) => const PremiumPage(),
        '/terms': (_) => const TermsOfServicePage(),
        '/privacy': (_) => const PrivacyPolicyPage(),
        '/withdrawal': (_) => const WithdrawalPage(),
        '/refund': (_) => const RefundPolicyPage(),

        // Private Monitoring-Seite
        '/admin-monitoring': (_) => const AdminMonitoringPage(),

        // Temporäre Route für den Paddle-Sandbox-Test
        '/paddle-test': (_) => const PaddleTestPage(),
      },
    );
  }
}
