import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/app_floating_glass_nav_bar.dart';

/// MainLayoutScreen provides 2026 flagship consumer shell floating navigation
/// for Home, Explore, Parking, and Profile tabs.
class MainLayoutScreen extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainLayoutScreen({
    super.key,
    required this.navigationShell,
  });

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    const items = [
      NavItemData(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Home',
      ),
      NavItemData(
        icon: Icons.explore_outlined,
        activeIcon: Icons.explore_rounded,
        label: 'Explore',
      ),
      NavItemData(
        icon: Icons.local_parking_outlined,
        activeIcon: Icons.local_parking_rounded,
        label: 'Parking',
      ),
      NavItemData(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Profile',
      ),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: AppFloatingGlassNavBar(
        selectedIndex: navigationShell.currentIndex,
        onItemTapped: _onTap,
        items: items,
      ),
    );
  }
}
