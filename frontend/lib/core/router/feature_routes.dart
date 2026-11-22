import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Auth Pages
import '../../features/auth/presentation/pages/welcome_auth_screen.dart';
import '../../features/auth/presentation/pages/email_screen.dart';
import '../../features/auth/presentation/pages/otp_screen.dart';
import '../../features/auth/presentation/pages/password_screen.dart';
import '../../features/auth/presentation/pages/basic_profile_screen.dart';
import '../../features/auth/presentation/pages/login_screen.dart';
import '../../features/auth/presentation/pages/forgot_password_placeholder.dart';
import '../../features/auth/presentation/pages/account_type_screen.dart';

// Onboarding Pages
import '../../features/onboarding/presentation/pages/app_onboarding_screen.dart';
import '../../features/business/presentation/pages/business_wizard_screen.dart';

// Business Pages
import '../../features/business/data/models/offer_model.dart';
import '../../features/business/presentation/pages/create_offer_screen.dart';
import '../../features/business/presentation/pages/offer_preview_screen.dart';
import '../../features/business/presentation/pages/edit_business_profile_screen.dart';
import '../../features/business/presentation/pages/business_settings_screen.dart';
import '../../features/business/presentation/pages/analytics_dashboard_screen.dart';

// New Features Pages
import '../../features/location/presentation/pages/location_select_screen.dart';
import '../../features/stories/presentation/pages/story_viewer_screen.dart';
import '../../features/stories/presentation/pages/create_story_screen.dart';
import '../../features/posts/presentation/pages/create_post_screen.dart';
import '../../features/posts/presentation/pages/comments_screen.dart';
import '../../features/posts/domain/entities/post_entity.dart';
import '../../features/parking/presentation/pages/parking_details_screen.dart';
import '../../features/parking/presentation/pages/parking_pass_screen.dart';
import '../../features/parking/presentation/pages/find_my_vehicle_screen.dart';
import '../../features/parking/presentation/pages/active_parking_session_screen.dart';
import '../../features/parking/presentation/pages/parking_history_screen.dart';
import '../../features/parking/domain/entities/parking_entity.dart';
import '../../features/business/presentation/pages/parking_layout_builder_screen.dart';
import '../../features/business/presentation/pages/create_flash_sale_screen.dart';
import '../../features/shop/presentation/pages/shop_page_screen.dart';

CustomTransitionPage<T> buildSlidePageTransition<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeInOut),
        ),
        child: child,
      );
    },
  );
}

final List<RouteBase> authRoutes = [
  GoRoute(
    path: '/auth',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: WelcomeAuthScreen(redirect: state.uri.queryParameters['redirect']),
    ),
  ),
  GoRoute(
    path: '/auth/email',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: EmailScreen(redirect: state.uri.queryParameters['redirect']),
    ),
  ),
  GoRoute(
    path: '/auth/otp',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: OtpScreen(
        email: state.uri.queryParameters['email'] ?? '',
        redirect: state.uri.queryParameters['redirect'],
        password: state.uri.queryParameters['password'],
        firstName: state.uri.queryParameters['firstName'],
        lastName: state.uri.queryParameters['lastName'],
        username: state.uri.queryParameters['username'],
      ),
    ),
  ),
  GoRoute(
    path: '/auth/password',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: PasswordScreen(
        redirect: state.uri.queryParameters['redirect'],
        email: state.uri.queryParameters['email'],
      ),
    ),
  ),
  GoRoute(
    path: '/auth/basic-profile',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: BasicProfileScreen(
        redirect: state.uri.queryParameters['redirect'],
        email: state.uri.queryParameters['email'],
        password: state.uri.queryParameters['password'],
      ),
    ),
  ),
  GoRoute(
    path: '/auth/login',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: LoginScreen(
        email: state.extra is String ? state.extra as String : '',
        redirect: state.uri.queryParameters['redirect'],
      ),
    ),
  ),
  GoRoute(
    path: '/auth/forgot-password',
    pageBuilder: (context, state) => buildSlidePageTransition(key: state.pageKey, child: const ForgotPasswordPlaceholder()),
  ),
  GoRoute(
    path: '/auth/account-type',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: AccountTypeScreen(redirect: state.uri.queryParameters['redirect']),
    ),
  ),
];

final List<RouteBase> onboardingRoutes = [
  GoRoute(
    path: '/onboarding',
    pageBuilder: (context, state) => buildSlidePageTransition(key: state.pageKey, child: const AppOnboardingScreen()),
  ),
  GoRoute(
    path: '/onboarding/basics',
    pageBuilder: (context, state) => buildSlidePageTransition(key: state.pageKey, child: const BusinessWizardScreen()),
  ),
  GoRoute(
    path: '/onboarding/wizard',
    pageBuilder: (context, state) => buildSlidePageTransition(key: state.pageKey, child: const BusinessWizardScreen()),
  ),
];

final List<RouteBase> businessStandaloneRoutes = [
  GoRoute(
    path: '/business/create-offer',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: CreateOfferScreen(offerId: state.uri.queryParameters['offerId']),
    ),
  ),
  GoRoute(
    path: '/business/offer-preview',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: OfferPreviewScreen(offer: state.extra as Offer),
    ),
  ),
  GoRoute(
    path: '/business/edit-profile',
    pageBuilder: (context, state) => buildSlidePageTransition(key: state.pageKey, child: const EditBusinessProfileScreen()),
  ),
  GoRoute(
    path: '/business/settings',
    pageBuilder: (context, state) => buildSlidePageTransition(key: state.pageKey, child: const BusinessSettingsScreen()),
  ),
  GoRoute(
    path: '/business/analytics',
    pageBuilder: (context, state) => buildSlidePageTransition(key: state.pageKey, child: const AnalyticsDashboardScreen()),
  ),
];

final List<RouteBase> parkingAndShopRoutes = [
  GoRoute(
    path: '/location-select',
    pageBuilder: (context, state) => buildSlidePageTransition(key: state.pageKey, child: const LocationSelectScreen()),
  ),
  GoRoute(
    path: '/story-viewer',
    pageBuilder: (context, state) {
      final storyId = state.uri.queryParameters['storyId'];
      return buildSlidePageTransition(
        key: state.pageKey,
        child: StoryViewerScreen(initialStoryId: storyId),
      );
    },
  ),
  GoRoute(
    path: '/parking/details',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: ParkingDetailsScreen(areaId: state.uri.queryParameters['areaId'] ?? 'p1'),
    ),
  ),
  GoRoute(
    path: '/parking/find-vehicle',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: const FindMyVehicleScreen(),
    ),
  ),
  GoRoute(
    path: '/parking/active-session',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: const ActiveParkingSessionScreen(),
    ),
  ),
  GoRoute(
    path: '/parking/history',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: const ParkingHistoryScreen(),
    ),
  ),
  GoRoute(
    path: '/parking/pass',
    pageBuilder: (context, state) {
      final extra = state.extra is Map<String, dynamic> ? state.extra as Map<String, dynamic> : null;
      final area = extra?['area'] as ParkingAreaEntity?;
      final floor = extra?['floor'] as ParkingFloorEntity?;
      final slot = extra?['slot'] as ParkingSlotEntity?;
      if (area == null || floor == null || slot == null) {
        return buildSlidePageTransition(
          key: state.pageKey,
          child: const Scaffold(
            body: Center(child: Text('Parking pass details unavailable.')),
          ),
        );
      }
      return buildSlidePageTransition(
        key: state.pageKey,
        child: ParkingPassScreen(area: area, floor: floor, slot: slot),
      );
    },
  ),
  GoRoute(
    path: '/business/parking-layout-builder',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: ParkingLayoutBuilderScreen(areaId: state.uri.queryParameters['areaId'] ?? 'p1'),
    ),
  ),
  GoRoute(
    path: '/business/create-story',
    pageBuilder: (context, state) => buildSlidePageTransition(key: state.pageKey, child: const CreateStoryScreen()),
  ),
  GoRoute(
    path: '/business/create-post',
    pageBuilder: (context, state) => buildSlidePageTransition(key: state.pageKey, child: const CreatePostScreen()),
  ),
  GoRoute(
    path: '/business/create-flash-sale',
    pageBuilder: (context, state) => buildSlidePageTransition(key: state.pageKey, child: const CreateFlashSaleScreen()),
  ),
  GoRoute(
    path: '/posts/:id/comments',
    pageBuilder: (context, state) {
      final postId = state.pathParameters['id']!;
      final post = state.extra as PostEntity?;
      return buildSlidePageTransition(
        key: state.pageKey,
        child: CommentsScreen(postId: postId, post: post),
      );
    },
  ),
  GoRoute(
    path: '/shop/:id',
    pageBuilder: (context, state) => buildSlidePageTransition(
      key: state.pageKey,
      child: ShopPageScreen(businessId: state.pathParameters['id'] ?? 'mock-biz-nike-id'),
    ),
  ),
];
