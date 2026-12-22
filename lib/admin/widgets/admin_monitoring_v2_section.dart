import 'common/monitoring_format.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_localizations_de.dart';
import '../models/monitoring_overview.dart';
import 'common/monitoring_metric_card.dart';
import 'common/monitoring_section_card.dart';
import 'sections/monitoring_users_section.dart';
import 'sections/monitoring_usage_section.dart';
import 'sections/monitoring_platforms_section.dart';
import 'sections/monitoring_functions_section.dart';
import 'sections/monitoring_inventory_section.dart';
import 'sections/monitoring_premium_section.dart';
import 'sections/monitoring_financial_section.dart';

class AdminMonitoringV2Section extends StatefulWidget {
  const AdminMonitoringV2Section({super.key, this.data, this.error});
  final MonitoringOverview? data;
  final String? error;

  @override
  State<AdminMonitoringV2Section> createState() =>
      _AdminMonitoringV2SectionState();
}

class _AdminMonitoringV2SectionState extends State<AdminMonitoringV2Section> {
  final Set<String> _expanded = <String>{};

  static const Map<String, String> _screens = <String, String>{
    'dashboard': 'monitoringV2DashboardScreen',
    'filaments': 'monitoringV2FilamentsScreen',
    'calculator': 'monitoringV2CalculatorScreen',
    'history': 'monitoringV2HistoryScreen',
    'statistics': 'monitoringV2StatisticsScreen',
    'settings': 'monitoringV2SettingsScreen',
  };

  static const Map<String, String> _events = <String, String>{
    'app_started': 'monitoringV2AppStartedEvent',
    'app_resumed': 'monitoringV2AppResumedEvent',
    'guest_started': 'monitoringV2GuestStartedEvent',
    'screen_viewed': 'monitoringV2ScreenViewedEvent',
    'registration_opened': 'monitoringV2RegistrationOpenedEvent',
    'registration_attempted': 'monitoringV2RegistrationAttemptedEvent',
    'registration_completed': 'monitoringV2RegistrationCompletedEvent',
    'email_verified': 'monitoringV2EmailVerifiedEvent',
    'login_opened': 'monitoringV2LoginOpenedEvent',
    'login_completed': 'monitoringV2LoginCompletedEvent',
    'filament_added': 'monitoringV2FilamentAddedEvent',
    'filament_updated': 'monitoringV2FilamentUpdatedEvent',
    'filament_deleted': 'monitoringV2FilamentDeletedEvent',
    'spool_added': 'monitoringV2SpoolAddedEvent',
    'spool_deleted': 'monitoringV2SpoolDeletedEvent',
    'calculation_completed': 'monitoringV2CalculationCompletedEvent',
    'print_job_save_attempted': 'monitoringV2PrintJobSaveAttemptedEvent',
    'print_job_saved': 'monitoringV2PrintJobSavedEvent',
    'print_job_save_failed': 'monitoringV2PrintJobSaveFailedEvent',
    'print_job_updated': 'monitoringV2PrintJobUpdatedEvent',
    'print_job_deleted': 'monitoringV2PrintJobDeletedEvent',
    'trial_started': 'monitoringV2TrialStartedEvent',
    'trial_expired': 'monitoringV2TrialExpiredEvent',
    'premium_page_opened': 'monitoringV2PremiumPageOpenedEvent',
    'premium_purchase_started': 'monitoringV2PremiumPurchaseStartedEvent',
    'premium_purchase_completed': 'monitoringV2PremiumPurchaseCompletedEvent',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizationsDe();
    final overview = widget.data;
    if (widget.error != null) {
      return Text(
        widget.error!,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      );
    }
    if (overview == null) {
      return Text(l10n.monitoringV2Label9);
    }
    if (!overview.enabled) {
      return Text(l10n.monitoringV2Label10);
    }
    // Internal monitoring uses German independently of the app language.
    const unavailable = '–';
    final translated = <String, String>{
      'monitoringV2DashboardScreen': l10n.monitoringV2DashboardScreen,
      'monitoringV2FilamentsScreen': l10n.monitoringV2FilamentsScreen,
      'monitoringV2CalculatorScreen': l10n.monitoringV2CalculatorScreen,
      'monitoringV2HistoryScreen': l10n.monitoringV2HistoryScreen,
      'monitoringV2StatisticsScreen': l10n.monitoringV2StatisticsScreen,
      'monitoringV2SettingsScreen': l10n.monitoringV2SettingsScreen,
      'monitoringV2AppStartedEvent': l10n.monitoringV2AppStartedEvent,
      'monitoringV2AppResumedEvent': l10n.monitoringV2AppResumedEvent,
      'monitoringV2GuestStartedEvent': l10n.monitoringV2GuestStartedEvent,
      'monitoringV2ScreenViewedEvent': l10n.monitoringV2ScreenViewedEvent,
      'monitoringV2RegistrationOpenedEvent':
          l10n.monitoringV2RegistrationOpenedEvent,
      'monitoringV2RegistrationAttemptedEvent':
          l10n.monitoringV2RegistrationAttemptedEvent,
      'monitoringV2RegistrationCompletedEvent':
          l10n.monitoringV2RegistrationCompletedEvent,
      'monitoringV2EmailVerifiedEvent': l10n.monitoringV2EmailVerifiedEvent,
      'monitoringV2LoginOpenedEvent': l10n.monitoringV2LoginOpenedEvent,
      'monitoringV2LoginCompletedEvent': l10n.monitoringV2LoginCompletedEvent,
      'monitoringV2FilamentAddedEvent': l10n.monitoringV2FilamentAddedEvent,
      'monitoringV2FilamentUpdatedEvent': l10n.monitoringV2FilamentUpdatedEvent,
      'monitoringV2FilamentDeletedEvent': l10n.monitoringV2FilamentDeletedEvent,
      'monitoringV2SpoolAddedEvent': l10n.monitoringV2SpoolAddedEvent,
      'monitoringV2SpoolDeletedEvent': l10n.monitoringV2SpoolDeletedEvent,
      'monitoringV2CalculationCompletedEvent':
          l10n.monitoringV2CalculationCompletedEvent,
      'monitoringV2PrintJobSaveAttemptedEvent':
          l10n.monitoringV2PrintJobSaveAttemptedEvent,
      'monitoringV2PrintJobSavedEvent': l10n.monitoringV2PrintJobSavedEvent,
      'monitoringV2PrintJobSaveFailedEvent':
          l10n.monitoringV2PrintJobSaveFailedEvent,
      'monitoringV2PrintJobUpdatedEvent': l10n.monitoringV2PrintJobUpdatedEvent,
      'monitoringV2PrintJobDeletedEvent': l10n.monitoringV2PrintJobDeletedEvent,
      'monitoringV2TrialStartedEvent': l10n.monitoringV2TrialStartedEvent,
      'monitoringV2TrialExpiredEvent': l10n.monitoringV2TrialExpiredEvent,
      'monitoringV2PremiumPageOpenedEvent':
          l10n.monitoringV2PremiumPageOpenedEvent,
      'monitoringV2PremiumPurchaseStartedEvent':
          l10n.monitoringV2PremiumPurchaseStartedEvent,
      'monitoringV2PremiumPurchaseCompletedEvent':
          l10n.monitoringV2PremiumPurchaseCompletedEvent,
    };
    final eventLabels = {
      for (final e in _events.entries) e.key: translated[e.value]!,
    };
    final screenLabels = {
      for (final e in _screens.entries) e.key: translated[e.value]!,
    };
    final sections = <Widget>[
      MonitoringUsersSection(
        overview: overview,
        title: l10n.monitoringV2Label17,
        accountsLabel: l10n.monitoringV2Label18,
        registrationsLabel: l10n.monitoringV2Label19,
        guestTodayLabel: l10n.monitoringV2Label14,
        guestTotalLabel: l10n.monitoringV2Label15,
        guestDescription: l10n.monitoringV2Note1,
        additionalMetrics: [
          MonitoringMetricCard(
            label: l10n.monitoringV2Label20,
            value: MonitoringFormat.count(overview.accounts?.newLast7Days),
            unavailableLabel: unavailable,
          ),
          MonitoringMetricCard(
            label: l10n.monitoringV2Label21,
            value: MonitoringFormat.count(
              overview.operational?.registered?.withFilaments,
            ),
            unavailableLabel: unavailable,
          ),
        ],
        unavailableLabel: unavailable,
      ),
      MonitoringUsageSection(
        overview: overview,
        title: 'Nutzungsentwicklung',
        additionalMetrics: [
          MonitoringMetricCard(
            label: l10n.monitoringV2Label13,
            value: MonitoringFormat.count(
              overview.usage?.events?['app_started'],
            ),
            unavailableLabel: unavailable,
          ),
          MonitoringMetricCard(
            label: l10n.monitoringV2ResumesTotal,
            value: MonitoringFormat.count(
              overview.usage?.events?['app_resumed'],
            ),
            unavailableLabel: unavailable,
          ),
          MonitoringMetricCard(
            label: l10n.monitoringV2Label16,
            value: MonitoringFormat.count(overview.usage?.totalEvents),
            unavailableLabel: unavailable,
          ),
        ],
        periodLabels: const ['Heute', 'Gestern', '7 Tage', '30 Tage'],
        startsLabel: 'App-Starts',
        resumesLabel: 'App-Wiederaufnahmen',
        observedDaysLabel: 'Erfasste Tage',
        unavailableLabel: unavailable,
        description: l10n.monitoringV2Note1,
      ),
      MonitoringPlatformsSection(
        overview: overview,
        title: l10n.monitoringV2Label33,
        description: l10n.monitoringV2Note4,
        platformLabels: const {
          'web': 'Web',
          'android': 'Android',
          'ios': 'iOS',
          'windows': 'Windows',
          'macos': 'macOS',
          'linux': 'Linux',
          'fuchsia': 'Fuchsia',
        },
        unclassifiedLabel: 'Nicht zugeordnet',
        unavailableLabel: unavailable,
      ),
      MonitoringFunctionsSection(
        overview: overview,
        title: l10n.monitoringV2Label37,
        description: l10n.monitoringV2Note4,
        groupLabels: const {
          'screens': 'Seitenaufrufe',
          'lifecycle': 'App-Nutzung',
          'accounts': 'Kontofunktionen',
          'filaments': 'Filamentverwaltung',
          'spools': 'Spulenaktionen',
          'calculator': 'Druckkostenrechner',
          'jobs': 'Druckjobs',
          'premium': 'Premium und Testphasen',
        },
        eventLabels: {
          ...eventLabels,
          'spool_added': 'Spulen-Hinzufügeaktionen',
          'spool_deleted': 'Spulen-Entfernungsaktionen',
        },
        screenLabels: screenLabels,
        unavailableLabel: unavailable,
        platformBreakdown: true,
      ),
      MonitoringInventorySection(
        overview: overview,
        title: 'Bestandsstatistik',
        filamentsLabel: 'Filamente',
        spoolsLabel: 'Spulen',
        jobsLabel: 'Druckjobs',
        scopeDescription:
            'Cloud-Bestände einschließlich leerer Spulen; ohne lokale Gastbestände.',
        unavailableLabel: unavailable,
        incompleteLabel: 'Bestandskennzahlen fehlen.',
      ),
      MonitoringPremiumSection(
        overview: overview,
        title: 'Premium und Abonnements',
        labels: const {
          'activeTotal': 'Aktive Premium-Konten',
          'paddleLiveActive': 'Aktive Paddle-Live-Abos',
          'paddleYearlyActive': 'Paddle Jahrestarif',
          'googlePlayActive': 'Aktive Google-Play-Berechtigungen',
          'googlePlayNonTestActive': 'Regulär klassifiziert',
          'googlePlayTestActive': 'Testberechtigungen',
          'googlePlayUnclassifiedActive': 'Nicht klassifiziert',
          'googlePlayMonthlyActive': 'Monatstarif',
          'googlePlayYearlyActive': 'Jahrestarif',
          'manualActive': 'Manuell vergeben',
          'legacyPayPalActive': 'PayPal-Altbestand',
          'legacyUnverifiedActive': 'Nicht verifizierter Altbestand',
          'recordedTrialActive': 'Aktive Testphasen',
          'recordedTrialExpired': 'Abgelaufene Testphasen',
          'trialUnclassified': 'Nicht klassifizierte Testphasen',
        },
        groupLabels: const {
          'total': 'Gesamt',
          'paddle': 'Paddle',
          'google': 'Google Play',
          'other': 'Weitere Berechtigungen',
          'trial': 'Testphasen',
        },
        scopeDescription:
            'Berechtigungen sind kein Nachweis von Zahlungseingängen. Kategorien können sich überschneiden.',
        unavailableLabel: unavailable,
      ),
      MonitoringFinancialSection(
        overview: overview,
        title: 'Einnahmen und Erstattungen',
        labels: const {
          'total': 'Gesamt',
          'today': 'Heute',
          'yesterday': 'Gestern',
          'last7Days': '7 Tage',
          'last30Days': '30 Tage',
          'currentMonth': 'Dieser Monat',
          'undated': 'Ohne Datum',
          'combinedGrossAmountCents': 'Klassifizierte Kaufbeträge',
          'paddleLive': 'Paddle Live',
          'googlePlayNonTest': 'Google Play regulär klassifiziert',
          'googlePlayUnclassified': 'Google Play nicht klassifiziert',
          'count': 'Käufe',
          'grossAmountCents': 'Erfasster Betrag',
          'monthly': 'Monatstarif',
          'yearly': 'Jahrestarif',
          'unclassifiedPlan': 'Tarif unbekannt',
          'recordedRefundAmountCents': 'Erfasste Erstattungen',
          'refundedPurchaseCount': 'Erstattete Käufe',
          'recordedRefundAdjustmentCount': 'Erstattungsanpassungen',
          'refundAdjustmentCountUnknownPurchases':
              'Käufe mit unbekannter Anpassungsanzahl',
          'amountAfterRecordedRefundsCents': 'Nach erfassten Erstattungen',
          'purchaseDateBasis':
              'Zeiträume beziehen sich auf das Kaufdatum (UTC).',
          'googlePlayTariffValues':
              'Google Play: Tarifwerte, keine bestätigten Zahlungseingänge.',
          'refundDatesUnavailable': 'Erstattungsdatum nicht verfügbar.',
          'googlePlayRefundsUnavailable':
              'Google-Play-Erstattungsbeträge nicht verfügbar.',
          'notPayouts': 'Keine tatsächlichen Auszahlungen.',
        },
        scopeDescription:
            'Testkäufe ausgeschlossen; nicht klassifizierte Käufe separat.',
        unavailableLabel: unavailable,
      ),
    ];
    final titles = <String>{
      l10n.monitoringV2Label17,
      'Nutzungsentwicklung',
      l10n.monitoringV2Label33,
      l10n.monitoringV2Label37,
      'Bestandsstatistik',
      'Premium und Abonnements',
      'Einnahmen und Erstattungen',
    };
    return MonitoringExpansionScope(
      expanded: Set<String>.unmodifiable(_expanded),
      onToggle: (title) => setState(() {
        if (!_expanded.remove(title)) {
          _expanded.add(title);
        }
      }),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.monitoringV2Label8,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(l10n.monitoringV2Note0),
          if (overview.calculatedAt != null)
            Text(MonitoringFormat.timestamp(overview.calculatedAt!)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => setState(() => _expanded.addAll(titles)),
                child: const Text('Alle öffnen'),
              ),
              OutlinedButton(
                onPressed: () => setState(_expanded.clear),
                child: const Text('Alle schließen'),
              ),
            ],
          ),
          for (final section in sections) ...[
            const SizedBox(height: 16),
            section,
          ],
        ],
      ),
    );
  }
}
