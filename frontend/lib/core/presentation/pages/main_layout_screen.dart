import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../features/onboarding/data/repositories/business_repository.dart';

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
    final isDark = theme.brightness == Brightness.dark;

    return ValueListenableBuilder<bool>(
      valueListenable: BusinessRepository.instance.isBusinessAccountNotifier,
      builder: (context, isBusiness, _) {
        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: navigationShell,
          floatingActionButtonLocation: isBusiness
              ? FloatingActionButtonLocation.centerDocked
              : null,
          floatingActionButton: isBusiness
              ? FloatingActionButton(
                  onPressed: () {
                    // Launch create offer screen for business users
                    context.push('/business/create-offer');
                  },
                  backgroundColor: theme.colorScheme.primary,
                  shape: const CircleBorder(),
                  elevation: 4,
                  child: Icon(
                    Icons.add,
                    color: isDark ? Colors.black : Colors.white,
                    size: 24.sp,
                  ),
                )
              : null,
          bottomNavigationBar: BottomAppBar(
            shape: isBusiness ? const CircularNotchedRectangle() : null,
            notchMargin: 8.0,
            color: theme.colorScheme.surface,
            elevation: 8,
            child: SizedBox(
              height: 60,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(context, Icons.home_outlined, 'Home', 0),
                  _buildNavItem(context, Icons.map_outlined, 'Map', 1),
                  if (isBusiness) ...[
                    SizedBox(width: 12.w), // Space for FAB
                  ] else ...[
                    _buildNavItem(context, Icons.bookmark_outline, 'Saved', 2),
                  ],
                  _buildNavItem(context, Icons.notifications_none_outlined, 'Alerts', 3),
                  _buildNavItem(context, Icons.person_outline, 'Profile', 4),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, String label, int index) {
    final theme = Theme.of(context);
    final isSelected = navigationShell.currentIndex == index;
    final activeColor = theme.colorScheme.primary;
    final inactiveColor = theme.colorScheme.onSurface.withValues(alpha: 0.5);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onTap(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? activeColor : inactiveColor,
            size: 20.sp,
          ),
          SizedBox(height: 0.5.h),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? activeColor : inactiveColor,
              fontSize: 11.5.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

