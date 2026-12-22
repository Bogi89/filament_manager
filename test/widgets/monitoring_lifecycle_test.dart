import 'package:filament_manager_v2/widgets/monitoring_lifecycle.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<String> events;

  setUp(() => events = <String>[]);

  Widget root({Widget child = const SizedBox()}) => MonitoringLifecycle(
    trackEvent: (event) async {
      events.add(event);
      return true;
    },
    child: child,
  );

  void lifecycle(WidgetTester tester, AppLifecycleState state) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }

  testWidgets('start occurs once across child replacements', (tester) async {
    await tester.pumpWidget(root());
    await tester.pumpWidget(root(child: const Placeholder()));
    lifecycle(tester, AppLifecycleState.resumed);
    expect(events, ['app_started']);
  });

  testWidgets('background return emits one resume', (tester) async {
    await tester.pumpWidget(root());
    lifecycle(tester, AppLifecycleState.inactive);
    lifecycle(tester, AppLifecycleState.hidden);
    lifecycle(tester, AppLifecycleState.paused);
    lifecycle(tester, AppLifecycleState.hidden);
    lifecycle(tester, AppLifecycleState.inactive);
    lifecycle(tester, AppLifecycleState.resumed);
    lifecycle(tester, AppLifecycleState.resumed);
    expect(events, ['app_started', 'app_resumed']);
  });

  testWidgets('temporary focus loss is not a background return', (tester) async {
    await tester.pumpWidget(root());
    lifecycle(tester, AppLifecycleState.inactive);
    lifecycle(tester, AppLifecycleState.resumed);
    expect(events, ['app_started']);
  });

  testWidgets('disposed observer does not record events', (tester) async {
    await tester.pumpWidget(root());
    await tester.pumpWidget(const SizedBox());
    lifecycle(tester, AppLifecycleState.hidden);
    lifecycle(tester, AppLifecycleState.resumed);
    expect(events, ['app_started']);
  });

  testWidgets('tracking failure does not interrupt rendering', (tester) async {
    await tester.pumpWidget(MonitoringLifecycle(
      trackEvent: (_) async => throw StateError('unavailable'),
      child: const SizedBox(key: Key('child')),
    ));
    await tester.pump();
    expect(find.byKey(const Key('child')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
