import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/splash/presentation/pages/splash_screen.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/explore/presentation/pages/explore_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../../features/profile/presentation/pages/account_settings_screen.dart';
import '../../features/business/presentation/pages/business_details_screen.dart';
import '../../features/business/presentation/pages/business_dashboard_screen.dart';
import '../../features/business/presentation/pages/offer_management_screen.dart';
import '../../features/business/presentation/pages/parking_management_screen.dart';
import '../../features/business/presentation/pages/business_profile_screen.dart';
import '../../features/onboarding/data/repositories/business_repository.dart' show ListedBusiness;
import '../../features/business/presentation/pages/notification_center_screen.dart';
import '../../features/parking/presentation/pages/parking_list_screen.dart';

import '../presentation/pages/main_layout_screen.dart';
import '../presentation/pages/business_layout_screen.dart';
import '../di/dependency_injection.dart';
import 'feature_routes.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),

      // Consumer Navigation shell: Home, Explore, Parking, Profile
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainLayoutScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => BlocProvider<HomeBloc>(
                  create: (context) => getIt<HomeBloc>(),
                  child: const HomeScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (context, state) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/parking',
                builder: (context, state) => const ParkingListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Business Workspace Navigation shell: Dashboard, Offers, Parking, Profile
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return BusinessLayoutScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/business/dashboard',
                builder: (context, state) => const BusinessDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/business/offers',
                builder: (context, state) => const OfferManagementScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/business/parking',
                builder: (context, state) => const ParkingManagementScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/business/profile',
                builder: (context, state) => const BusinessProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Standalone Notification Center
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => buildSlidePageTransition(
          key: state.pageKey,
          child: const NotificationCenterScreen(),
        ),
      ),

      // Account Settings
      GoRoute(
        path: '/account-settings',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => buildSlidePageTransition(
          key: state.pageKey,
          child: const AccountSettingsScreen(),
        ),
      ),

      // Business Profile (User View)
      GoRoute(
        path: '/business/profile-detail',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final business = state.extra as ListedBusiness;
          return buildSlidePageTransition(
            key: state.pageKey,
            child: BusinessDetailsScreen(business: business),
          );
        },
      ),

      // Expand remaining modular routes from features
      ...authRoutes,
      ...onboardingRoutes,
      ...businessStandaloneRoutes,
      ...parkingAndShopRoutes,
    ],
  );
}
