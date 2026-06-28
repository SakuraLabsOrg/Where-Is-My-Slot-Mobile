import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/splash/presentation/pages/splash_screen.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/explore/presentation/pages/explore_screen.dart';
import '../../features/offers/presentation/pages/offer_detail_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../../features/onboarding/presentation/pages/onboarding_basics_screen.dart';
import '../../features/onboarding/presentation/pages/onboarding_location_screen.dart';
import '../../features/onboarding/presentation/pages/onboarding_details_screen.dart';
import '../../features/onboarding/presentation/pages/onboarding_media_screen.dart';
import '../../features/onboarding/presentation/pages/app_onboarding_screen.dart';
import '../presentation/pages/main_layout_screen.dart';
import '../../features/auth/presentation/pages/welcome_auth_screen.dart';
import '../../features/auth/presentation/pages/email_screen.dart';
import '../../features/auth/presentation/pages/otp_screen.dart';
import '../../features/auth/presentation/pages/password_screen.dart';
import '../../features/auth/presentation/pages/basic_profile_screen.dart';
import '../../features/auth/presentation/pages/login_screen.dart';
import '../../features/auth/presentation/pages/forgot_password_placeholder.dart';
import '../../features/auth/presentation/pages/account_type_screen.dart';

// Business pages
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
import '../../features/profile/presentation/pages/account_settings_screen.dart';



class DummyScreen extends StatelessWidget {
  final String title;
  const DummyScreen(this.title, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
      );
}

class AppRouter {
  static final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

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
    );
  }

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),
      
      // Bottom Navigation layout shell with exactly 3 client tabs: Home, Map, Profile
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainLayoutScreen(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home Feed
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
          // Branch 1: Explore
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (context, state) => const ExploreScreen(),
              ),
            ],
          ),
          // Branch 2: Profile Tab (Contains Business Hub Selector/personal details)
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

      // Standalone Notification Center (removed from navigation bar)
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const NotificationCenterScreen(),
        ),
      ),

      // Account Settings
      GoRoute(
        path: '/account-settings',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const AccountSettingsScreen(),
        ),
      ),

      // Auth Feature Routes with Redirect Parameters
      GoRoute(
        path: '/auth',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final redirect = state.uri.queryParameters['redirect'];
          return _buildSlidePageTransition(
            key: state.pageKey,
            child: WelcomeAuthScreen(redirect: redirect),
          );
        },
      ),
      GoRoute(
        path: '/auth/email',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final redirect = state.uri.queryParameters['redirect'];
          return _buildSlidePageTransition(
            key: state.pageKey,
            child: EmailScreen(redirect: redirect),
          );
        },
      ),
      GoRoute(
        path: '/auth/otp',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final email = state.extra as String? ?? '';
          final redirect = state.uri.queryParameters['redirect'];
          return _buildSlidePageTransition(
            key: state.pageKey,
            child: OtpScreen(email: email, redirect: redirect),
          );
        },
      ),
      GoRoute(
        path: '/auth/password',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final redirect = state.uri.queryParameters['redirect'];
          return _buildSlidePageTransition(
            key: state.pageKey,
            child: PasswordScreen(redirect: redirect),
          );
        },
      ),
      GoRoute(
        path: '/auth/basic-profile',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final redirect = state.uri.queryParameters['redirect'];
          return _buildSlidePageTransition(
            key: state.pageKey,
            child: BasicProfileScreen(redirect: redirect),
          );
        },
      ),
      GoRoute(
        path: '/auth/login',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final email = state.extra as String? ?? '';
          final redirect = state.uri.queryParameters['redirect'];
          return _buildSlidePageTransition(
            key: state.pageKey,
            child: LoginScreen(email: email, redirect: redirect),
          );
        },
      ),
      GoRoute(
        path: '/auth/forgot-password',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const ForgotPasswordPlaceholder(),
        ),
      ),
      GoRoute(
        path: '/auth/account-type',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final redirect = state.uri.queryParameters['redirect'];
          return _buildSlidePageTransition(
            key: state.pageKey,
            child: AccountTypeScreen(redirect: redirect),
          );
        },
      ),
      
      // Onboarding
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildSlidePageTransition(
          key: state.pageKey,
          child: const AppOnboardingScreen(),
        ),
      ),
      
      // Business Onboarding Wizard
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
      
      // Business Feature Management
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
      GoRoute(
        path: '/offer-detail',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          return _buildSlidePageTransition(
            key: state.pageKey,
            child: const OfferDetailScreen(),
          );
        },
      ),
    ],
  );
}
