import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_bottom_nav_bar.dart';
import 'package:matcha_and_strawberry/core/widgets/stationery_background.dart';

/// Shared application shell wrapping the four primary bottom-navigation tabs.
class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<PixelNavItem> _navItems = [
    PixelNavItem(
      label: 'Today',
      icon: Icons.edit_calendar_outlined,
      activeIcon: Icons.edit_calendar,
    ),
    PixelNavItem(
      label: 'Wellness',
      icon: Icons.spa_outlined,
      activeIcon: Icons.spa,
    ),
    PixelNavItem(
      label: 'Companion',
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
    ),
    PixelNavItem(
      label: 'Settings',
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StationeryBackground(showMarginRule: true, child: navigationShell),
      bottomNavigationBar: PixelBottomNavBar(
        items: _navItems,
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
