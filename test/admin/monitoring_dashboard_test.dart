import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:filament_manager_v2/admin/models/monitoring_overview.dart';
import 'package:filament_manager_v2/admin/widgets/admin_monitoring_v2_section.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_users_section.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_usage_section.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_platforms_section.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_functions_section.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_inventory_section.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_premium_section.dart';
import 'package:filament_manager_v2/admin/widgets/sections/monitoring_financial_section.dart';
import 'package:filament_manager_v2/l10n/app_localizations.dart';

Widget host(Widget child, {Locale locale = const Locale('de')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  final enabled = MonitoringOverview.fromResponse({
    'version': 2,
    'enabled': true,
    'timezone': 'UTC',
    'scope': 'aggregate_events_only',
  });
  testWidgets('all seven sections receive the same typed overview', (
    tester,
  ) async {
    await tester.pumpWidget(host(AdminMonitoringV2Section(data: enabled)));
    await tester.pumpAndSettle();
    final sections = <Type>[
      MonitoringUsersSection,
      MonitoringUsageSection,
      MonitoringPlatformsSection,
      MonitoringFunctionsSection,
      MonitoringInventorySection,
      MonitoringPremiumSection,
      MonitoringFinancialSection,
    ];
    for (final section in sections) {
      expect(find.byType(section), findsOneWidget);
    }
    expect(
      tester
          .widget<MonitoringUsersSection>(find.byType(MonitoringUsersSection))
          .overview,
      same(enabled),
    );
    expect(
      tester
          .widget<MonitoringFinancialSection>(
            find.byType(MonitoringFinancialSection),
          )
          .overview,
      same(enabled),
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('monitoring stays German in an English app', (tester) async {
    await tester.pumpWidget(
      host(AdminMonitoringV2Section(data: enabled), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    expect(find.text('FilaLog – Nutzungsstatistik'), findsOneWidget);
    expect(find.text('Registrierte Konten'), findsOneWidget);
    expect(find.text('Nutzungsentwicklung'), findsOneWidget);
    final context = tester.element(find.byType(AdminMonitoringV2Section));
    expect(Localizations.localeOf(context).languageCode, 'en');
    expect(tester.takeException(), isNull);
  });
  testWidgets('disabled and missing states stay German in English app', (
    tester,
  ) async {
    final disabled = MonitoringOverview.fromResponse({
      'version': 2,
      'enabled': false,
    });
    await tester.pumpWidget(
      host(
        AdminMonitoringV2Section(data: disabled),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Die Nutzungsstatistik ist noch deaktiviert.'),
      findsOneWidget,
    );
    await tester.pumpWidget(
      host(const AdminMonitoringV2Section(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Keine Statistikdaten verfügbar.'), findsOneWidget);
  });
  testWidgets('disabled overview hides all statistics', (tester) async {
    final disabled = MonitoringOverview.fromResponse({
      'version': 2,
      'enabled': false,
    });
    await tester.pumpWidget(host(AdminMonitoringV2Section(data: disabled)));
    await tester.pumpAndSettle();
    expect(find.byType(MonitoringUsersSection), findsNothing);
    expect(find.byType(MonitoringFinancialSection), findsNothing);
  });
  testWidgets('error takes precedence over existing statistics', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(AdminMonitoringV2Section(data: enabled, error: 'Test error')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Test error'), findsOneWidget);
    expect(find.byType(MonitoringUsersSection), findsNothing);
  });
  testWidgets('sections start closed and open independently', (tester) async {
    await tester.pumpWidget(host(AdminMonitoringV2Section(data: enabled)));
    await tester.pumpAndSettle();
    expect(find.text('Aktuell registrierte Konten'), findsNothing);
    expect(find.text('App-Starts gesamt'), findsNothing);
    await tester.tap(find.text('Registrierte Konten'));
    await tester.pumpAndSettle();
    expect(find.text('Aktuell registrierte Konten'), findsOneWidget);
    expect(find.text('Registriert in 7 Tagen'), findsOneWidget);
    await tester.ensureVisible(find.text('Nutzungsentwicklung'));
    await tester.tap(find.text('Nutzungsentwicklung'));
    await tester.pumpAndSettle();
    expect(find.text('App-Starts gesamt'), findsOneWidget);
    expect(find.text('Aktuell registrierte Konten'), findsOneWidget);
    await tester.ensureVisible(find.text('Registrierte Konten'));
    await tester.tap(find.text('Registrierte Konten'));
    await tester.pumpAndSettle();
    expect(find.text('Aktuell registrierte Konten'), findsNothing);
    expect(find.text('App-Starts gesamt'), findsOneWidget);
  });

  testWidgets('global controls expand and collapse all seven sections', (
    tester,
  ) async {
    await tester.pumpWidget(host(AdminMonitoringV2Section(data: enabled)));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.expand_more), findsNWidgets(7));
    await tester.tap(find.text('Alle öffnen'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.expand_less), findsNWidgets(7));
    await tester.tap(find.text('Alle schließen'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.expand_more), findsNWidgets(7));
    expect(find.text('App-Starts gesamt'), findsNothing);
  });

  testWidgets('usage period survives closing and reopening', (tester) async {
    await tester.pumpWidget(host(AdminMonitoringV2Section(data: enabled)));
    await tester.pumpAndSettle();
    final heading = find.text('Nutzungsentwicklung');
    await tester.tap(heading);
    await tester.pumpAndSettle();
    final chip = find.widgetWithText(ChoiceChip, '30 Tage');
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(chip).selected, isTrue);
    await tester.ensureVisible(heading);
    await tester.tap(heading);
    await tester.pumpAndSettle();
    expect(chip, findsNothing);
    await tester.tap(heading);
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(chip).selected, isTrue);
    expect(tester.takeException(), isNull);
  });
}
