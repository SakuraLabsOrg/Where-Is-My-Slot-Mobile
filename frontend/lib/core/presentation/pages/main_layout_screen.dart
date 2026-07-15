import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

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

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTap,
        backgroundColor: theme.colorScheme.surface,
        indicatorColor: theme.colorScheme.primary.withValues(alpha: 0.12),
        elevation: 8,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 70,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, size: 20.sp),
            selectedIcon: Icon(Icons.home_rounded, color: theme.colorScheme.primary, size: 20.sp),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined, size: 20.sp),
            selectedIcon: Icon(Icons.explore_rounded, color: theme.colorScheme.primary, size: 20.sp),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_parking_outlined, size: 20.sp),
            selectedIcon: Icon(Icons.local_parking_rounded, color: theme.colorScheme.primary, size: 20.sp),
            label: 'Parking',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline, size: 20.sp),
            selectedIcon: Icon(Icons.person_rounded, color: theme.colorScheme.primary, size: 20.sp),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
