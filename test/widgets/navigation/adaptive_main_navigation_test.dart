import 'package:filament_manager_v2/l10n/app_localizations.dart';
import 'package:filament_manager_v2/widgets/navigation/adaptive_main_navigation.dart';
import 'package:filament_manager_v2/widgets/spool_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _bottomKey = ValueKey('main-bottom-navigation');
const _sidebarKey = ValueKey('main-desktop-navigation');
const _contentKey = ValueKey('test-active-content');
const _fieldKey = ValueKey('test-active-field');

const _germanLabels = [
  'Dashboard',
  'Filament',
  'Kosten',
  'Historie',
  'Statistik',
  'Einstellungen',
];

const _englishLabels = [
  'Dashboard',
  'Filament',
  'Costs',
  'History',
  'Statistics',
  'Settings',
];

Finder _tile(int index) =>
    find.byKey(ValueKey('main-desktop-destination-$index'));

void _setSize(WidgetTester tester, double width, [double height = 800]) {
  tester.view.physicalSize = Size(width, height);
}

Future<void> _pumpNavigation(
  WidgetTester tester, {
  required double width,
  double height = 800,
  bool isWeb = true,
  Locale locale = const Locale('de'),
  Brightness brightness = Brightness.light,
  int initialIndex = 0,
  List<int>? selections,
}) async {
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  _setSize(tester, width, height);

  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(brightness: brightness),
      home: _NavigationHarness(
        isWeb: isWeb,
        initialIndex: initialIndex,
        selections: selections ?? <int>[],
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('narrow web keeps all six original bottom destinations', (
    tester,
  ) async {
    await _pumpNavigation(tester, width: 1199, initialIndex: 2);
    expect(find.byKey(_sidebarKey), findsNothing);

    final bar = tester.widget<BottomNavigationBar>(find.byKey(_bottomKey));
    expect(bar.currentIndex, 2);
    expect(bar.type, BottomNavigationBarType.fixed);
    expect(bar.items.map((item) => item.label), _germanLabels);
    expect(tester.getSize(find.byKey(_contentKey)).width, 1199);
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone-width web retains the bottom bar', (tester) async {
    await _pumpNavigation(tester, width: 390);
    expect(find.byKey(_bottomKey), findsOneWidget);
    expect(find.byKey(_sidebarKey), findsNothing);
    expect(tester.getSize(find.byKey(_contentKey)).width, 390);
    expect(tester.takeException(), isNull);
  });

  testWidgets('web sidebar starts at 1200 and reserves 200 pixels', (
    tester,
  ) async {
    await _pumpNavigation(tester, width: 1200, initialIndex: 3);

    expect(find.byKey(_bottomKey), findsNothing);
    expect(
      tester.getRect(find.byKey(_sidebarKey)).left,
      0,
    );
    expect(tester.getSize(find.byKey(_sidebarKey)).width, 200);
    expect(tester.getRect(find.byKey(_contentKey)).left, 200);
    expect(tester.getSize(find.byKey(_contentKey)).width, 1000);

    for (var index = 0; index < _germanLabels.length; index++) {
      final tile = tester.widget<ListTile>(_tile(index));
      expect((tile.title! as Text).data, _germanLabels[index]);
      expect(tile.selected, index == 3);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('native wide layouts retain the bottom navigation', (
    tester,
  ) async {
    await _pumpNavigation(tester, width: 1600, isWeb: false);
    expect(find.byKey(_bottomKey), findsOneWidget);
    expect(find.byKey(_sidebarKey), findsNothing);
    expect(tester.getSize(find.byKey(_contentKey)).width, 1600);
  });

  testWidgets('all English sidebar destinations select the correct index', (
    tester,
  ) async {
    final selections = <int>[];
    await _pumpNavigation(
      tester,
      width: 1600,
      locale: const Locale('en'),
      selections: selections,
      initialIndex: 5,
    );

    for (var index = 0; index < _englishLabels.length; index++) {
      expect(
        (tester.widget<ListTile>(_tile(index)).title! as Text).data,
        _englishLabels[index],
      );
      await tester.tap(_tile(index));
      await tester.pumpAndSettle();
      expect(tester.widget<ListTile>(_tile(index)).selected, isTrue);
      for (var other = 0; other < _englishLabels.length; other++) {
        expect(
          tester.widget<ListTile>(_tile(other)).selected,
          other == index,
        );
      }
    }

    expect(selections, [0, 1, 2, 3, 4, 5]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bottom bar selection uses the same destination indices', (
    tester,
  ) async {
    final selections = <int>[];
    await _pumpNavigation(
      tester,
      width: 900,
      selections: selections,
    );

    await tester.tap(find.text('Historie'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Einstellungen'));
    await tester.pumpAndSettle();

    expect(selections, [3, 5]);
    expect(
      tester.widget<BottomNavigationBar>(find.byKey(_bottomKey)).currentIndex,
      5,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('resizing preserves page state and does not navigate', (
    tester,
  ) async {
    final selections = <int>[];
    await _pumpNavigation(
      tester,
      width: 900,
      initialIndex: 2,
      selections: selections,
    );

    final pageState = tester.state<_TestPageState>(find.byType(_TestPage));
    final field = find.byKey(_fieldKey);
    await tester.enterText(field, 'Unfinished calculation');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    _setSize(tester, 1600);
    await tester.pumpAndSettle();
    expect(find.byKey(_bottomKey), findsNothing);
    expect(tester.widget<ListTile>(_tile(2)).selected, isTrue);
    expect(tester.getSize(find.byKey(_contentKey)).width, 1400);
    expect(tester.state<_TestPageState>(find.byType(_TestPage)), same(pageState));
    expect(tester.widget<TextField>(field).controller!.text,
        'Unfinished calculation');

    _setSize(tester, 390);
    await tester.pumpAndSettle();
    expect(find.byKey(_sidebarKey), findsNothing);
    expect(
      tester.widget<BottomNavigationBar>(find.byKey(_bottomKey)).currentIndex,
      2,
    );
    expect(tester.state<_TestPageState>(find.byType(_TestPage)), same(pageState));
    expect(tester.widget<TextField>(field).controller!.text,
        'Unfinished calculation');
    expect(selections, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('short desktop windows can scroll to the settings destination', (
    tester,
  ) async {
    final selections = <int>[];
    await _pumpNavigation(
      tester,
      width: 1280,
      height: 240,
      selections: selections,
    );

    final scrollable = find.descendant(
      of: find.byKey(const ValueKey('main-desktop-navigation-list')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      _tile(5),
      100,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(_tile(5));
    await tester.pumpAndSettle();
    expect(selections, [5]);
    expect(tester.widget<ListTile>(_tile(5)).selected, isTrue);
    expect(tester.takeException(), isNull);
  });

  for (final brightness in Brightness.values) {
    final dark = brightness == Brightness.dark;
    final bottomSelectedColor =
        dark ? const Color(0xFF7C4DFF) : const Color(0xFF3B82F6);
    final bottomBackground = dark ? const Color(0xFF111118) : Colors.white;
    final desktopSelectedColor =
        dark ? const Color(0xFFC4B5FD) : const Color(0xFF1D4ED8);
    final desktopUnselectedColor = dark ? Colors.white : const Color(0xFF111111);
    final desktopBackground =
        dark ? const Color(0xFF111118) : const Color(0xFFE9EEF5);

    testWidgets('desktop palette and unchanged bottom bar in ${brightness.name}', (
      tester,
    ) async {
      await _pumpNavigation(
        tester,
        width: 1600,
        brightness: brightness,
        initialIndex: 1,
      );

      expect(
        tester.widget<Material>(find.byKey(_sidebarKey)).color,
        desktopBackground,
      );
      if (!dark) {
        expect(
          tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
          desktopBackground,
        );
      }
      final tile = tester.widget<ListTile>(_tile(1));
      expect(tile.selected, isTrue);
      expect(tile.selectedColor, desktopSelectedColor);
      expect(
        tile.selectedTileColor,
        desktopSelectedColor.withValues(alpha: 0.13),
      );
      expect((tile.leading! as SpoolIcon).color, desktopSelectedColor);

      _setSize(tester, 900);
      await tester.pumpAndSettle();
      final bar = tester.widget<BottomNavigationBar>(find.byKey(_bottomKey));
      expect(bar.backgroundColor, bottomBackground);
      expect(bar.selectedItemColor, bottomSelectedColor);
      expect(
        bar.unselectedItemColor,
        dark ? Colors.grey.shade400 : Colors.grey.shade600,
      );
      expect((bar.items[1].activeIcon as SpoolIcon).color, bottomSelectedColor);
      expect(tester.takeException(), isNull);
    });

    testWidgets('desktop labels are bold and readable in ${brightness.name}', (
      tester,
    ) async {
      await _pumpNavigation(
        tester,
        width: 1600,
        brightness: brightness,
        initialIndex: 1,
      );

      final sidebar = tester.widget<Material>(find.byKey(_sidebarKey));
      for (var index = 0; index < _germanLabels.length; index++) {
        final tile = tester.widget<ListTile>(_tile(index));
        final selected = index == 1;
        final style = (tile.title! as Text).style!;
        final foreground =
            selected ? desktopSelectedColor : desktopUnselectedColor;

        expect(style.color, foreground);
        expect(style.fontSize, 16);
        expect(
          style.fontWeight,
          selected ? FontWeight.w700 : FontWeight.w600,
        );
        final background = selected
            ? Color.alphaBlend(tile.selectedTileColor!, sidebar.color!)
            : sidebar.color!;
        expect(
          _contrastRatio(foreground, background),
          greaterThanOrEqualTo(4.5),
        );

        final leading = tile.leading!;
        final iconColor = leading is SpoolIcon
            ? leading.color
            : (leading as Icon).color;
        expect(iconColor, foreground);
      }
      expect(tester.takeException(), isNull);
    });
  }
}

/// WCAG relative luminance contrast for the opaque label/background colors.
double _contrastRatio(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  final lighter = a > b ? a : b;
  final darker = a > b ? b : a;
  return (lighter + 0.05) / (darker + 0.05);
}

class _NavigationHarness extends StatefulWidget {
  const _NavigationHarness({
    required this.isWeb,
    required this.initialIndex,
    required this.selections,
  });

  final bool isWeb;
  final int initialIndex;
  final List<int> selections;

  @override
  State<_NavigationHarness> createState() => _NavigationHarnessState();
}

class _NavigationHarnessState extends State<_NavigationHarness> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) => AdaptiveMainNavigation(
    isWeb: widget.isWeb,
    selectedIndex: _selectedIndex,
    onDestinationSelected: (index) {
      widget.selections.add(index);
      setState(() => _selectedIndex = index);
    },
    body: const _TestPage(),
  );
}

class _TestPage extends StatefulWidget {
  const _TestPage();

  @override
  State<_TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<_TestPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    key: _contentKey,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 240,
        child: TextField(key: _fieldKey, controller: _controller),
      ),
    ),
  );
}
