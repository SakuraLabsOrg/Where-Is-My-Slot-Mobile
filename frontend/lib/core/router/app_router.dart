import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/splash/presentation/pages/splash_screen.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/offers/presentation/pages/offer_detail_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../../features/onboarding/presentation/pages/onboarding_basics_screen.dart';
import '../../features/onboarding/presentation/pages/onboarding_location_screen.dart';
import '../../features/onboarding/presentation/pages/onboarding_details_screen.dart';
import '../../features/onboarding/presentation/pages/onboarding_media_screen.dart';
import '../presentation/pages/main_layout_screen.dart';

import '../../features/home/presentation/bloc/home_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Business pages imports
import '../../features/business/data/models/offer_model.dart';
import '../../features/business/presentation/pages/business_dashboard_screen.dart';
import '../../features/business/presentation/pages/create_offer_screen.dart';
import '../../features/business/presentation/pages/offer_preview_screen.dart';
import '../../features/business/presentation/pages/offer_management_screen.dart';
import '../../features/business/presentation/pages/business_profile_screen.dart';
import '../../features/business/presentation/pages/edit_business_profile_screen.dart';
import '../../features/business/presentation/pages/business_settings_screen.dart';
import '../../features/business/presentation/pages/analytics_dashboard_screen.dart';
import '../../features/business/presentation/pages/notification_center_screen.dart';

// Dummy screens for branches
class DummyScreen extends StatelessWidget {
  final String title;
  const DummyScreen(this.title, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text(title)));
}

class AppRouter {
  static final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  // Custom slide-from-right transition builder
  static CustomTransitionPage<T> _buildSlidePageTransition<T>({
    required LocalKey key,
    required Widget child,
  }) {
    return CustomTransitionPage<T>(
      key: key,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          )),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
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
                  create: (context) => HomeBloc(),
                  child: const HomeScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                builder: (context, state) => const DummyScreen('Search / Discovery (Map)'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wallet',
                builder: (context, state) => const DummyScreen('Saved Offers'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notifications',
                builder: (context, state) => const NotificationCenterScreen(),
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
      GoRoute(
        path: '/offer-detail',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const OfferDetailScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding/basics',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const OnboardingBasicsScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding/location',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const OnboardingLocationScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding/details',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const OnboardingDetailsScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding/media',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const OnboardingMediaScreen(),
        ),
      ),
      
      // Business Feature Routes
      GoRoute(
        path: '/business/dashboard',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const BusinessDashboardScreen(),
        ),
      ),
      GoRoute(
        path: '/business/create-offer',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final offerId = state.uri.queryParameters['offerId'];
          return _buildSlidePageTransition(
            key: state.pageKey,
            child: CreateOfferScreen(offerId: offerId),
          );
        },
      ),
      GoRoute(
        path: '/business/offer-preview',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final offer = state.extra as Offer;
          return _buildSlidePageTransition(
            key: state.pageKey,
            child: OfferPreviewScreen(offer: offer),
          );
        },
      ),
      GoRoute(
        path: '/business/manage-offers',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const OfferManagementScreen(),
        ),
      ),
      GoRoute(
        path: '/business/profile',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const BusinessProfileScreen(),
        ),
      ),
      GoRoute(
        path: '/business/edit-profile',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const EditBusinessProfileScreen(),
        ),
      ),
      GoRoute(
        path: '/business/settings',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const BusinessSettingsScreen(),
        ),
      ),
      GoRoute(
        path: '/business/analytics',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const AnalyticsDashboardScreen(),
        ),
      ),
    ],
  );
}

