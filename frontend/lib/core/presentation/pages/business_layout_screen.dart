import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/app_floating_glass_nav_bar.dart';

/// BusinessLayoutScreen provides the dedicated 2026 Business Workspace shell floating navigation.
/// Tabs: Dashboard | Offers | Parking | Profile
class BusinessLayoutScreen extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const BusinessLayoutScreen({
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
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard_rounded,
        label: 'Dashboard',
      ),
      NavItemData(
        icon: Icons.local_offer_outlined,
        activeIcon: Icons.local_offer_rounded,
        label: 'Offers',
      ),
      NavItemData(
        icon: Icons.local_parking_outlined,
        activeIcon: Icons.local_parking_rounded,
        label: 'Parking',
      ),
      NavItemData(
        icon: Icons.storefront_outlined,
        activeIcon: Icons.storefront_rounded,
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
