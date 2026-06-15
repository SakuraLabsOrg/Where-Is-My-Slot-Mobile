import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/presentation/widgets/error_state_widget.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/flash_deals_section.dart';
import '../widgets/merchant_hub_card.dart';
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
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Dispatch LoadHomeData when screen is initialized
    context.read<HomeBloc>().add(LoadHomeData());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh(BuildContext context) async {
    context.read<HomeBloc>().add(LoadHomeData());
    // Wait for the state to transition out of Loading
    await context.read<HomeBloc>().stream.firstWhere((state) => state is! HomeLoading);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            // 1. Loading State: Display skeleton placeholders
            if (state is HomeInitial || state is HomeLoading) {
              return SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCustomHeader(context, isDark),
                    _buildSearchBar(theme, isDark),
                    SizedBox(height: 2.h),
                    SkeletonLoader.buildStoriesSkeleton(context),
                    SizedBox(height: 2.h),
                    SkeletonLoader.buildFeedCardSkeleton(context),
                    SkeletonLoader.buildFeedCardSkeleton(context),
                  ],
                ),
              );
            }

            // 2. Error State: Display the ErrorStateWidget with retry action
            if (state is HomeError) {
              return ErrorStateWidget(
                errorMessage: state.message,
                onRetry: () => context.read<HomeBloc>().add(LoadHomeData()),
              );
            }

            // 3. Loaded State: Display the custom feed layout in the exact requested order
            return RefreshIndicator(
              onRefresh: () => _onRefresh(context),
              color: theme.colorScheme.primary,
              backgroundColor: theme.colorScheme.surface,
              child: CustomScrollView(
                slivers: [
                  // Header section
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCustomHeader(context, isDark),
                        _buildSearchBar(theme, isDark),
                        SizedBox(height: 2.h),
                      ],
                    ),
                  ),

                  // Feed List
                  SliverList(
                    delegate: SliverChildListDelegate([
                      // Section 2: Flash Sales Live (Stories)
                      const FlashDealsSection(),
                      SizedBox(height: 2.h),

                      // Section 3: Feed Item 1
                      const OfferFeedCard(
                        businessName: 'Nike Official Store',
                        locationText: '320m away • Brigade Road',
                        title: 'Air Jordan 1 High OG 👟',
                        description: 'Limited stock available in-store. Reserve your pair now before they run out.',
                        imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=800&q=80',
                        badgeText: 'NEW DROP',
                      ),

                      // Section 4: Recent Businesses Carousel
                      const RecentBusinessesSection(),
                      SizedBox(height: 2.h),

                      // Section 5: Feed Items 2 & 3
                      const OfferFeedCard(
                        businessName: 'Pizza Hut',
                        locationText: '1.4 km away • Koramangala',
                        title: 'Buy 1 Get 1 Free Large Pizza 🍕',
                        description: 'Valid on all signature and supreme large pizzas. Available for dine-in and pickup.',
                        imageUrl: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=800&q=80',
                        badgeText: 'HOT DEAL',
                        timeAgo: '45m ago',
                      ),
                      const OfferFeedCard(
                        businessName: 'Starbucks Coffee',
                        locationText: '800m away • Indiranagar',
                        title: '50% Off Caramel Macchiato ☕',
                        description: 'Warm up your day with our signature caramel macchiato. Show this card at check-out.',
                        imageUrl: 'https://images.unsplash.com/photo-1541167760496-1628856ab772?auto=format&fit=crop&w=800&q=80',
                        badgeText: 'SLOT DEAL',
                        timeAgo: '1h ago',
                      ),

                      // Section 6: Popular Near You Carousel
                      const PopularNearYouSection(),
                      SizedBox(height: 2.h),

                      // Section 7: Feed Item 4
                      const OfferFeedCard(
                        businessName: 'Puma Store',
                        locationText: '600m away • MG Road',
                        title: 'Flat 30% Off on Running Shoes 🏃',
                        description: 'Gear up for the season with premium athletic footwear. Available store-wide.',
                        imageUrl: 'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?auto=format&fit=crop&w=800&q=80',
                        badgeText: 'TRENDING',
                        timeAgo: '2h ago',
                      ),

                      // Section 8: List Your Business CTA
                      const ListBusinessCTA(),
                      SizedBox(height: 2.h),

                      // Section 9: Remaining Feed Content (Merchant Analytics Hub + Additional Feed Items)
                      const MerchantHubCard(),
                      const OfferFeedCard(
                        businessName: 'The Grand Cafe',
                        locationText: '1.2 km away • Indiranagar',
                        title: 'Free Cookie with Brewed Coffee 🍪',
                        description: 'Treat yourself to our home-baked chocolate chip cookie on purchase of any large brew.',
                        imageUrl: 'https://images.unsplash.com/photo-1497935586351-b67a49e012bf?auto=format&fit=crop&w=800&q=80',
                        badgeText: 'DAILY OFFER',
                        timeAgo: '4h ago',
                      ),
                      SizedBox(height: 4.h),
                    ]),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCustomHeader(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Location Picker Row
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 9.5.w,
                  height: 9.5.w,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF242424) : AppColors.softPurple,
                    borderRadius: BorderRadius.circular(10.sp),
                    border: isDark ? Border.all(color: const Color(0xFF2A2A2A), width: 1) : null,
                  ),
                  child: Icon(
                    AppIcons.locationPin,
                    color: isDark ? AppColors.accentYellow : AppColors.primary,
                    size: 17.sp,
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppStrings.currentLocation,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: isDark ? AppColors.accentYellow : AppColors.primary,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          SizedBox(width: 0.5.w),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: isDark ? AppColors.accentYellow : AppColors.primary,
                            size: 13.sp,
                          ),
                        ],
                      ),
                      Text(
                        'MG Road, Bengaluru',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onBackground,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Right: Notification Bell & Profile Avatar
          Row(
            children: [
              // Notification Bell
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      AppIcons.notification,
                      color: theme.colorScheme.onBackground.withValues(alpha: 0.7),
                      size: 21.sp,
                    ),
                    onPressed: () {},
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Positioned(
                    top: 1.5,
                    right: 1.5,
                    child: Container(
                      width: 1.8.w,
                      height: 1.8.w,
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                        border: Border.all(color: theme.colorScheme.surface, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: 4.w),
              
              // Profile circular avatar shortcut
              GestureDetector(
                onTap: () {
                  // Switch tab branch to Profile
                  // Under StatefulNavigationShell branch 3 is profile
                  // We can't access navigationShell here directly, but we can navigate to /profile
                  context.go('/profile');
                },
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.outline,
                      width: 1.5,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 4.8.w,
                    backgroundImage: const CachedNetworkImageProvider(
                      AppImages.placeholderAvatar,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(ThemeData theme, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w),
      child: Container(
        height: 5.2.h,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF242424) : Colors.white,
          borderRadius: BorderRadius.circular(14.sp),
          border: Border.all(
            color: theme.colorScheme.outline,
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          style: TextStyle(
            fontSize: 14.sp,
            color: theme.colorScheme.onBackground,
          ),
          decoration: InputDecoration(
            hintText: 'Search shops, offers, slots...',
            hintStyle: TextStyle(
              color: theme.colorScheme.onBackground.withValues(alpha: 0.4),
              fontSize: 13.5.sp,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: theme.colorScheme.onBackground.withValues(alpha: 0.5),
              size: 18.sp,
            ),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 0.8.h),
          ),
        ),
      ),
    );
  }
}
