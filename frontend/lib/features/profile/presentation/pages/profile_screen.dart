import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/presentation/widgets/empty_state_widget.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../../core/constants/app_images.dart';
import 'package:mobile/features/onboarding/data/repositories/business_repository.dart';
import 'package:mobile/features/business/data/models/offer_model.dart';
import 'package:mobile/features/business/data/repositories/offer_repository.dart';
import '../widgets/settings_tab_view.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Load default business for demonstration
    BusinessRepository.instance.loadInitialBusinesses();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Profile Header with Cover Banner & Avatar
            _buildProfileHeader(theme, isDark),

            // 1.5 Grow Your Business CTA / Business Summary Card (Switcher)
            ValueListenableBuilder<bool>(
              valueListenable: BusinessRepository.instance.isBusinessAccountNotifier,
              builder: (context, isBusiness, _) {
                return ValueListenableBuilder<ListedBusiness?>(
                  valueListenable: BusinessRepository.instance.businessProfileNotifier,
                  builder: (context, bizProfile, _) {
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.easeInOut,
                      switchOutCurve: Curves.easeInOut,
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        final offsetTween = Tween<Offset>(
                          begin: const Offset(0.0, 0.05),
                          end: Offset.zero,
                        );
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: animation.drive(offsetTween),
                            child: child,
                          ),
                        );
                      },
                      child: (isBusiness && bizProfile != null)
                          ? _buildBusinessSummaryCard(context, bizProfile, theme, isDark)
                          : _buildGrowYourBusinessCTA(context, theme, isDark),
                    );
                  },
                );
              },
            ),

            SizedBox(height: 3.h),

            // 2. Custom Tabs Selector
            _buildProfileTabBar(theme, isDark),

            // 3. Tab Contents
            AnimatedBuilder(
              animation: _tabController,
              builder: (context, child) {
                return IndexedStack(
                  index: _tabController.index,
                  children: [
                    _buildSavedOffersTab(theme, isDark),
                    const SettingsTabView(),
                  ],
                );
              },
            ),
            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }

  Widget _buildGrowYourBusinessCTA(BuildContext context, ThemeData theme, bool isDark) {
    return Container(
      key: const ValueKey('cta_card'),
      margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
      padding: EdgeInsets.all(5.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : Colors.white,
        borderRadius: BorderRadius.circular(20.sp),
        border: Border.all(
          color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFFACC15).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.trending_up_rounded,
                  color: const Color(0xFFFACC15),
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 3.w),
              Text(
                'Grow Your Business',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: theme.colorScheme.onBackground,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.5.h),
          Text(
            'Create offers, reach nearby customers, and grow your visibility.',
            style: TextStyle(
              fontSize: 13.5.sp,
              color: theme.colorScheme.onBackground.withValues(alpha: 0.7),
              height: 1.4,
            ),
          ),
          SizedBox(height: 2.5.h),
          SizedBox(
            width: double.infinity,
            height: 5.5.h,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFACC15), Color(0xFFEAB308)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(14.sp),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFACC15).withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () => context.push('/onboarding/basics'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.sp),
                  ),
                ),
                child: Text(
                  'Become a Business',
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessSummaryCard(
    BuildContext context,
    ListedBusiness biz,
    ThemeData theme,
    bool isDark,
  ) {
    return Container(
      key: const ValueKey('business_summary_card'),
      margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
      padding: EdgeInsets.all(5.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : Colors.white,
        borderRadius: BorderRadius.circular(20.sp),
        border: Border.all(
          color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Business Profile Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Business Logo
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFFACC15),
                    width: 2,
                  ),
                ),
                child: CircleAvatar(
                  radius: 7.w,
                  backgroundColor: theme.colorScheme.surface,
                  backgroundImage: CachedNetworkImageProvider(
                    biz.images.isNotEmpty ? biz.images.first : AppImages.placeholderBusiness,
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              // Name, Category & Badges
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            biz.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                              color: theme.colorScheme.onBackground,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 1.5.w),
                        Icon(
                          Icons.verified_rounded,
                          color: theme.colorScheme.primary,
                          size: 15.sp,
                        ),
                      ],
                    ),
                    SizedBox(height: 0.4.h),
                    Text(
                      biz.category,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 0.8.h),
                    // Status Badge
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 0.4.h),
                      decoration: BoxDecoration(
                        color: biz.status == 'Active'
                            ? Colors.green.withValues(alpha: 0.15)
                            : Colors.orange.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8.sp),
                      ),
                      child: Text(
                        biz.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.bold,
                          color: biz.status == 'Active' ? Colors.green[800] : Colors.orange[800],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15.0),
            child: Divider(height: 1),
          ),
          
          // Metrics Row
          ValueListenableBuilder<List<Offer>>(
            valueListenable: OfferRepository.instance.offersNotifier,
            builder: (context, offers, _) {
              final activeOffersCount = offers.length;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildMetricColumn(
                    theme,
                    'Active Offers',
                    '$activeOffersCount',
                    Icons.local_offer_outlined,
                  ),
                  Container(
                    height: 4.h,
                    width: 1.5,
                    color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
                  ),
                  _buildMetricColumn(
                    theme,
                    'Profile Views',
                    '342',
                    Icons.remove_red_eye_outlined,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // Manage Business Button
          SizedBox(
            width: double.infinity,
            height: 5.5.h,
            child: ElevatedButton(
              onPressed: () => context.push('/business/dashboard'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF1F5F9),
                foregroundColor: isDark ? Colors.white : Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.sp),
                  side: BorderSide(
                    color: isDark ? const Color(0xFF3F3F46) : const Color(0xFFE2E8F0),
                    width: 1.5,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Manage Business',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 14.sp,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricColumn(
    ThemeData theme,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14.sp,
              color: theme.colorScheme.onBackground.withValues(alpha: 0.5),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: theme.colorScheme.onBackground.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onBackground,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileHeader(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Cover Photo (Banner)
            Container(
              height: 20.h,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1E1035), const Color(0xFF2E1B4E)]
                      : [const Color(0xFFE0E7FF), const Color(0xFFC7D2FE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Opacity(
                opacity: 0.15,
                child: CustomPaint(painter: GridPainter(isDark: isDark)),
              ),
            ),

            // Overlapping Profile Picture
            Positioned(
              bottom: -7.w,
              left: 5.w,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.scaffoldBackgroundColor,
                    width: 4.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 11.w,
                  backgroundColor: theme.colorScheme.surface,
                  backgroundImage: const CachedNetworkImageProvider(
                    AppImages.placeholderAvatar,
                  ),
                ),
              ),
            ),
          ],
        ),

        // Profile Metadata
        Padding(
          padding: EdgeInsets.fromLTRB(5.w, 9.w, 5.w, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ValueListenableBuilder<bool>(
                          valueListenable: BusinessRepository
                              .instance
                              .isBusinessAccountNotifier,
                          builder: (context, isBusiness, _) {
                            return Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Jane Doe',
                                    style: theme.textTheme.displaySmall
                                        ?.copyWith(
                                          fontSize: 21.sp,
                                          fontWeight: FontWeight.bold,
                                          color: theme.colorScheme.onBackground,
                                        ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isBusiness) ...[
                                  SizedBox(width: 1.5.w),
                                  Icon(
                                    Icons.verified_rounded,
                                    color: theme.colorScheme.primary,
                                    size: 16.sp,
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                        ValueListenableBuilder<bool>(
                          valueListenable: BusinessRepository
                              .instance
                              .isBusinessAccountNotifier,
                          builder: (context, isBusiness, _) {
                            return Row(
                              children: [
                                Text(
                                  '@janedoe_biz',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (isBusiness) ...[
                                  SizedBox(width: 2.w),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8.sp),
                                    ),
                                    child: Text(
                                      '🏪 Business Owner',
                                      style: TextStyle(
                                        fontSize: 9.sp,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Edit Profile Button
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark
                          ? const Color(0xFF2A2A2A)
                          : const Color(0xFFF1F5F9),
                      foregroundColor: isDark
                          ? Colors.grey[300]
                          : Colors.grey[800],
                      elevation: 0,
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 1.2.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.sp),
                      ),
                    ),
                    child: Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.5.h),

              // Bio
              Text(
                'Merchant Partner & Local Discovery Enthusiast. Finding the best spots and slots in town! ☕🍿🍕',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 13.5.sp,
                  height: 1.35,
                  color: theme.colorScheme.onBackground.withValues(alpha: 0.8),
                ),
              ),
              SizedBox(height: 1.5.h),

              // Join Date
              Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 15.sp,
                    color: theme.colorScheme.onBackground.withValues(
                      alpha: 0.4,
                    ),
                  ),
                  SizedBox(width: 1.5.w),
                  Text(
                    'Joined June 2026',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: theme.colorScheme.onBackground.withValues(
                        alpha: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfileTabBar(ThemeData theme, bool isDark) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 5.w),
      padding: EdgeInsets.all(1.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16.sp),
      ),
      child: TabBar(
        controller: _tabController,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          borderRadius: BorderRadius.circular(12.sp),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelColor: theme.colorScheme.primary,
        unselectedLabelColor: theme.colorScheme.onBackground.withValues(
          alpha: 0.5,
        ),
        labelStyle: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
        unselectedLabelStyle: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.normal,
        ),
        tabs: const [
          Tab(text: 'Saved Offers'),
          Tab(text: 'Settings'),
        ],
        onTap: (index) {
          setState(() {});
        },
      ),
    );
  }


  Widget _buildSavedOffersTab(ThemeData theme, bool isDark) {
    // Mock static saved offers list
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bookmarked Offers (2)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 15.sp,
            ),
          ),
          SizedBox(height: 1.5.h),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 2,
            itemBuilder: (context, index) {
              final titles = [
                '50% Off on Air Jordan 1s',
                'Buy 1 Get 1 Free Lattes',
              ];
              final stores = ['Nike Official Store', 'The Coffee Bean'];
              final distances = [
                '320m away • Brigade Road',
                '1.2 km away • Indiranagar',
              ];
              final categories = ['FASHION', 'FOOD'];
              final badgeColors = [
                theme.colorScheme.primary,
                const Color(0xFF22C55E),
              ];

              return Container(
                margin: EdgeInsets.only(bottom: 2.h),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF242424) : Colors.white,
                  borderRadius: BorderRadius.circular(20.sp),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF2A2A2A)
                        : const Color(0xFFE5E7EB),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        radius: 5.w,
                        backgroundImage: const CachedNetworkImageProvider(
                          AppImages.placeholderBusiness,
                        ),
                      ),
                      title: Text(
                        stores[index],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                      subtitle: Text(
                        distances[index],
                        style: TextStyle(fontSize: 12.sp),
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.bookmark,
                          color: Color(0xFF7C3AED),
                        ),
                        onPressed: () {},
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 1.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 2.w,
                                  vertical: 0.4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeColors[index].withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(6.sp),
                                ),
                                child: Text(
                                  categories[index],
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.bold,
                                    color: badgeColors[index],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            titles[index],
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 15.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 1.h),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// Background Grid Painter for Cover Banner Decoration
class GridPainter extends CustomPainter {
  final bool isDark;
  GridPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.black.withValues(alpha: 0.04)
      ..strokeWidth = 1;

    const spacing = 20.0;
    for (double i = 0; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
