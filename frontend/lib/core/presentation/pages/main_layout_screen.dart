import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../theme/app_colors.dart';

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
    final activeColor = AppColors.primary;
    final inactiveColor = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
          border: Border(
            top: BorderSide(
              color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF0F0F0),
              width: 1,
            ),
          ),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return TextStyle(
                  color: activeColor,
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w700,
                );
              }
              return TextStyle(
                color: inactiveColor,
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w500,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _onTap,
            backgroundColor: Colors.transparent,
            indicatorColor: activeColor.withValues(alpha: isDark ? 0.18 : 0.12),
            elevation: 0,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            height: 66,
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.home_outlined, size: 18.5.sp, color: inactiveColor),
                selectedIcon: Icon(Icons.home_rounded, color: activeColor, size: 19.sp),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined, size: 18.5.sp, color: inactiveColor),
                selectedIcon: Icon(Icons.explore_rounded, color: activeColor, size: 19.sp),
                label: 'Explore',
              ),
              NavigationDestination(
                icon: Icon(Icons.local_parking_outlined, size: 18.5.sp, color: inactiveColor),
                selectedIcon: Icon(Icons.local_parking_rounded, color: activeColor, size: 19.sp),
                label: 'Parking',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline, size: 18.5.sp, color: inactiveColor),
                selectedIcon: Icon(Icons.person_rounded, color: activeColor, size: 19.sp),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
