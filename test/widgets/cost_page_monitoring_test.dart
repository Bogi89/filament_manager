import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/models/filament.dart';
import 'package:filament_manager_v2/models/print_job.dart';
import 'package:filament_manager_v2/pages/cost_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<String> events;
  late List<PrintJob> jobs;
  late Filament filament;

  setUp(() {
    events = [];
    jobs = [];
    filament = Filament(
      brand: 'Test', material: 'PLA', variant: '', diameter: 1.75,
      totalWeight: 1000, remainingWeight: 1000, price: 20,
      nozzleTemp: 200, bedTemp: 60, color: Colors.blue,
    );
  });

  Future<void> mount(WidgetTester tester, {bool failTracking = false}) async {
    await tester.binding.setSurfaceSize(const Size(900, 2200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CostPage(
        filaments: [filament],
        onSaveJob: (job, _) { jobs.add(job); return true; },
        onUpdateFilament: (_) {},
        loadAvailablePrinters: () async => [],
        trackMonitoringEvent: (event) async {
          events.add(event);
          if (failTracking) throw StateError('unavailable');
          return true;
        },
      ),
    ));
    await tester.pumpAndSettle();
  }

  AppLocalizations strings(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(CostPage)))!;

  Future<void> enter(WidgetTester tester, String label, String value) async {
    final field = find.byWidgetPredicate((w) =>
        w is TextField && w.decoration?.labelText == label);
    await tester.ensureVisible(field);
    await tester.enterText(field, value);
    await tester.pumpAndSettle();
  }

  Future<void> select(WidgetTester tester) async {
    final dropdown = find.byType(DropdownButtonFormField<Filament>);
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    final option = find.textContaining('Test PLA').hitTestable();
    expect(option, findsWidgets);
    await tester.tap(option.last);
    await tester.pumpAndSettle();
    await enter(tester, strings(tester).objectWeight, '100');
  }

  Future<void> press(WidgetTester tester, String label) async {
    final button = find.widgetWithText(ElevatedButton, label);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('successful calculation emits exactly one event', (tester) async {
    await mount(tester);
    await select(tester);
    await press(tester, strings(tester).calculateCosts);
    expect(events, ['calculation_completed']);
    expect(find.text('2.00 €'), findsWidgets);
  });

  testWidgets('calculation without filament emits no event', (tester) async {
    await mount(tester);
    await press(tester, strings(tester).calculateCosts);
    expect(events, isEmpty);
  });

  testWidgets('invalid calculation after success emits no new event', (tester) async {
    await mount(tester);
    await select(tester);
    await press(tester, strings(tester).calculateCosts);
    await enter(tester, strings(tester).spoolWeight, '0');
    await press(tester, strings(tester).calculateCosts);
    expect(events, ['calculation_completed']);
    expect(find.text('2.00 €'), findsNothing);
  });

  testWidgets('tracking failure preserves calculation result', (tester) async {
    await mount(tester, failTracking: true);
    await select(tester);
    await press(tester, strings(tester).calculateCosts);
    expect(events, ['calculation_completed']);
    expect(find.text('2.00 €'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('save recalculation emits no calculation event', (tester) async {
    await mount(tester);
    await select(tester);
    await press(tester, strings(tester).save);
    expect(jobs, hasLength(1));
    expect(events, isEmpty);
  });
}
