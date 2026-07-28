import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/error_state_widget.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../business/presentation/bloc/business_bloc.dart';
import '../../../business/presentation/bloc/business_event.dart';
import '../../../location/presentation/bloc/location_bloc.dart';
import '../../../location/presentation/bloc/location_state.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/flash_deals_section.dart';
import '../widgets/offer_feed_card.dart';
import '../widgets/recent_businesses_section.dart';
import '../widgets/popular_near_you_section.dart';
import '../widgets/list_business_cta.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(AuthCheckStatusRequested());
    context.read<HomeBloc>().add(LoadHomeData());
    _loadBusinessIfAuthenticated();
  }

  void _loadBusinessIfAuthenticated() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<BusinessBloc>().add(BusinessLoadRequested());
    }
  }

  Future<void> _onRefresh(BuildContext context) async {
    context.read<HomeBloc>().add(LoadHomeData());
    _loadBusinessIfAuthenticated();
    await context.read<HomeBloc>().stream.firstWhere((state) => state is! HomeLoading);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, authState) {
            if (authState is AuthAuthenticated) {
              context.read<BusinessBloc>().add(BusinessLoadRequested());
            }
          },
          child: BlocBuilder<HomeBloc, HomeState>(
            builder: (context, state) {
            // 1. Loading State
            if (state is HomeInitial || state is HomeLoading) {
              return SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCustomHeader(context, isDark),
                    SizedBox(height: 2.h),
                    SkeletonLoader.buildStoriesSkeleton(context),
                    SizedBox(height: 2.h),
                    SkeletonLoader.buildFeedCardSkeleton(context),
                    SkeletonLoader.buildFeedCardSkeleton(context),
                  ],
                ),
              );
            }

            // 2. Error State
            if (state is HomeError) {
              return ErrorStateWidget(
                errorMessage: state.message,
                onRetry: () => context.read<HomeBloc>().add(LoadHomeData()),
              );
            }

            // 3. Loaded State
            if (state is HomeLoaded) {
              final posts = state.posts;
              final flashDeals = state.flashDeals;
              final businesses = state.nearbyBusinesses;


              return RefreshIndicator(
                onRefresh: () => _onRefresh(context),
                color: theme.colorScheme.primary,
                backgroundColor: theme.colorScheme.surface,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCustomHeader(context, isDark),
                          SizedBox(height: 2.h),
                        ],
                      ),
                    ),

                    SliverList(
                      delegate: SliverChildListDelegate([
                        // Section 2: Flash Deals Section
                        if (flashDeals.isNotEmpty) ...[
                          FlashDealsSection(deals: flashDeals),
                          SizedBox(height: 2.h),
                        ],

                        // Section 3: First Feed Item (if available)
                        if (posts.isNotEmpty) ...[
                          OfferFeedCard(post: posts[0]),
                        ],

                        // Section 4: Recent Businesses Carousel
                        RecentBusinessesSection(businesses: businesses),
                        SizedBox(height: 2.h),

                        // Section 5: Feed Items 2 & 3 (if available)
                        if (posts.length > 1) ...[
                          OfferFeedCard(post: posts[1]),
                        ],
                        if (posts.length > 2) ...[
                          OfferFeedCard(post: posts[2]),
                        ],

                        // Section 6: Popular Near You Carousel
                        PopularNearYouSection(businesses: businesses),
                        SizedBox(height: 2.h),

                        // Section 7: Feed Item 4 (if available)
                        if (posts.length > 3) ...[
                          OfferFeedCard(post: posts[3]),
                        ],

                        // Section 8: List Your Business CTA / Live Business Hub
                        const ListBusinessCTA(),
                        SizedBox(height: 2.h),

                        // Remaining posts starting from index 4
                        if (posts.length > 4) ...[
                          ...posts.sublist(4).map((post) => OfferFeedCard(post: post)),
                        ],
                        SizedBox(height: 4.h),
                      ]),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
     ),
    );
  }

  Widget _buildCustomHeader(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    final locationState = context.watch<LocationBloc>().state;
    String activeCity = 'MG Road, Bengaluru';
    if (locationState is LocationLoadSuccess) {
      activeCity = locationState.location.cityName;
    }

    final purpleAccent = AppColors.primary;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.2.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Location Selector (Matching Figma)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push('/location-select'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Purple Icon Container Badge
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: purpleAccent.withValues(alpha: isDark ? 0.2 : 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.location_on_rounded,
                    color: purpleAccent,
                    size: 18.sp,
                  ),
                ),
                const SizedBox(width: 10.0),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Upper caption text
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'CURRENT LOCATION',
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            color: purpleAccent,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(width: 2.0),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: purpleAccent,
                          size: 14.sp,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      activeCity,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Right Actions: Notification Bell & Profile Avatar
          Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.notifications_outlined,
                      color: theme.colorScheme.onSurface,
                      size: 20.sp,
                    ),
                    onPressed: () => context.push('/notifications'),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: 3.w),
              GestureDetector(
                onTap: () => context.push('/profile'),
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  backgroundImage: const NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=200&q=80'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
