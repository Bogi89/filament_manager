import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../spool_icon.dart';

/// Uses the same six destinations in a desktop sidebar or the existing
/// bottom bar. The active page always stays in the same element-tree slot,
/// so resizing a browser does not recreate its State.
class AdaptiveMainNavigation extends StatelessWidget {
  const AdaptiveMainNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.isWeb = kIsWeb,
  }) : assert(selectedIndex >= 0 && selectedIndex < 6);

  /// Keep at least 1000 logical pixels for the existing desktop calculator
  /// when the 200-pixel sidebar is displayed.
  static const double sidebarBreakpoint = 1200;
  static const double sidebarWidth = 200;

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;

  /// Native Android retains the bottom bar, including in landscape mode.
  /// Explicit override also allows both web and native layouts to be tested.
  final bool isWeb;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final destinations = [
      _Destination(l10n.dashboard, Icons.dashboard),
      _Destination.spool(l10n.filament),
      _Destination(l10n.cost, Icons.euro),
      _Destination(l10n.history, Icons.history),
      _Destination(l10n.statistics, Icons.bar_chart),
      _Destination(l10n.settings, Icons.settings),
    ];
    final pageBackground = isDark ? Colors.black : const Color(0xFFE9EEF5);
    final bottomBackground = isDark ? const Color(0xFF111118) : Colors.white;
    final selectedColor = isDark
        ? const Color(0xFF7C4DFF)
        : const Color(0xFF3B82F6);
    final unselectedColor = isDark
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    return LayoutBuilder(
      builder: (context, constraints) {
        final showSidebar =
            isWeb && constraints.maxWidth >= sidebarBreakpoint;

        return Scaffold(
          backgroundColor: pageBackground,
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Always keep both row children, even while the sidebar is
              // hidden. Switching layout only changes this slot's width.
              SizedBox(
                width: showSidebar ? sidebarWidth : 0,
                child: showSidebar
                    ? _DesktopNavigation(
                        destinations: destinations,
                        selectedIndex: selectedIndex,
                        onSelected: onDestinationSelected,
                        // Blend the light sidebar into the page background.
                        // Preserve the dark sidebar surface and use brighter
                        // foreground colors for better desktop readability.
                        background: isDark ? bottomBackground : pageBackground,
                        selectedColor: isDark
                            ? const Color(0xFFC4B5FD)
                            : const Color(0xFF1D4ED8),
                        unselectedColor: isDark
                            ? Colors.white
                            : const Color(0xFF111111),
                      )
                    : const SizedBox.shrink(),
              ),
              Expanded(
                key: const ValueKey('main-navigation-content'),
                child: body,
              ),
            ],
          ),
          bottomNavigationBar: showSidebar
              ? null
              : BottomNavigationBar(
                  key: const ValueKey('main-bottom-navigation'),
                  backgroundColor: bottomBackground,
                  elevation: 10,
                  type: BottomNavigationBarType.fixed,
                  selectedItemColor: selectedColor,
                  unselectedItemColor: unselectedColor,
                  currentIndex: selectedIndex,
                  onTap: onDestinationSelected,
                  items: [
                    for (final destination in destinations)
                      BottomNavigationBarItem(
                        icon: destination.buildIcon(unselectedColor),
                        activeIcon: destination.buildIcon(selectedColor),
                        label: destination.label,
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _Destination {
  const _Destination(this.label, this.iconData);
  const _Destination.spool(this.label) : iconData = null;

  final String label;
  final IconData? iconData;

  Widget buildIcon(Color color) {
    final icon = iconData;
    if (icon != null) return Icon(icon, color: color);
    // The existing custom spool painter does not repaint on color changes.
    // Key it by color here so changing selection or theme updates the icon.
    return SpoolIcon(key: ValueKey(color), size: 26, color: color);
  }
}

/// FilaLog's own Material styling, with a scrollable destination list so
/// even a wide but short browser window can still reach every section.
class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.background,
    required this.selectedColor,
    required this.unselectedColor,
  });

  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Color background;
  final Color selectedColor;
  final Color unselectedColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      key: const ValueKey('main-desktop-navigation'),
      color: background,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(color: theme.dividerColor.withValues(alpha: 0.4)),
          ),
        ),
        child: SafeArea(
          right: false,
          child: ListView(
            key: const ValueKey('main-desktop-navigation-list'),
            padding: const EdgeInsets.fromLTRB(10, 16, 10, 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                child: Text(
                  'FilaLog',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: unselectedColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (var index = 0; index < destinations.length; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    key: ValueKey('main-desktop-destination-$index'),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    selectedTileColor: selectedColor.withValues(alpha: 0.13),
                    selectedColor: selectedColor,
                    textColor: unselectedColor,
                    iconColor: unselectedColor,
                    selected: index == selectedIndex,
                    leading: destinations[index].buildIcon(
                      index == selectedIndex ? selectedColor : unselectedColor,
                    ),
                    title: Text(
                      destinations[index].label,
                      style: TextStyle(
                        color: index == selectedIndex
                            ? selectedColor
                            : unselectedColor,
                        fontSize: 16,
                        fontWeight: index == selectedIndex
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                    onTap: () => onSelected(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
