import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import '../widgets/app_floating_glass_nav_bar.dart';

/// BusinessLayoutScreen provides the dedicated 2026 Business Workspace shell floating navigation.
/// Tabs: Dashboard | Offers | Parking | Profile
class BusinessLayoutScreen extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const BusinessLayoutScreen({
    super.key,
    required this.navigationShell,
  });

  @override
  State<BusinessLayoutScreen> createState() => _BusinessLayoutScreenState();
}

class _BusinessLayoutScreenState extends State<BusinessLayoutScreen> {
  bool _isNavVisible = true;

  void _onTap(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  void didUpdateWidget(covariant BusinessLayoutScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.navigationShell.currentIndex != widget.navigationShell.currentIndex) {
      if (!_isNavVisible) {
        setState(() {
          _isNavVisible = true;
        });
      }
    }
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
      body: NotificationListener<UserScrollNotification>(
        onNotification: (notification) {
          if (notification.direction == ScrollDirection.reverse) {
            if (_isNavVisible) {
              setState(() {
                _isNavVisible = false;
              });
            }
          } else if (notification.direction == ScrollDirection.forward) {
            if (!_isNavVisible) {
              setState(() {
                _isNavVisible = true;
              });
            }
          }
          return false;
        },
        child: widget.navigationShell,
      ),
      bottomNavigationBar: AnimatedSlide(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOutCubic,
        offset: _isNavVisible ? Offset.zero : const Offset(0, 1.4),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 220),
          opacity: _isNavVisible ? 1.0 : 0.0,
          child: AppFloatingGlassNavBar(
            selectedIndex: widget.navigationShell.currentIndex,
            onItemTapped: _onTap,
            items: items,
          ),
        ),
      ),
    );
  }
}
