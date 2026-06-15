import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/offer_repository.dart';

class BusinessDashboardScreen extends StatefulWidget {
  const BusinessDashboardScreen({super.key});

  @override
  State<BusinessDashboardScreen> createState() => _BusinessDashboardScreenState();
}

class _BusinessDashboardScreenState extends State<BusinessDashboardScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    OfferRepository.instance.loadInitialOffers();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Business Dashboard',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ValueListenableBuilder(
            valueListenable: OfferRepository.instance.offersNotifier,
            builder: (context, offers, _) {
              final activeOffersCount = offers.where((o) => o.status == 'Active').length;
              final totalOffersCount = offers.length;

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header welcome banner
                    _buildWelcomeBanner(theme, isDark),
                    SizedBox(height: 3.h),

                    // Metrics grid
                    Text(
                      'Overview Performance',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 15.sp,
                      ),
                    ),
                    SizedBox(height: 1.5.h),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 4.w,
                      mainAxisSpacing: 2.h,
                      childAspectRatio: 1.4,
                      children: [
                        _buildMetricCard(
                          theme,
                          title: 'Active Offers',
                          value: activeOffersCount.toString(),
                          icon: Icons.local_offer_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        _buildMetricCard(
                          theme,
                          title: 'Total Views',
                          value: '1,245',
                          icon: Icons.remove_red_eye_outlined,
                          color: const Color(0xFF3B82F6),
                        ),
                        _buildMetricCard(
                          theme,
                          title: 'Total Saves',
                          value: '382',
                          icon: Icons.bookmark_outline,
                          color: const Color(0xFF10B981),
                        ),
                        _buildMetricCard(
                          theme,
                          title: 'Total Shares',
                          value: '148',
                          icon: Icons.share_outlined,
                          color: const Color(0xFFF59E0B),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),

                    // Quick Actions
                    Text(
                      'Quick Actions',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 15.sp,
                      ),
                    ),
                    SizedBox(height: 1.5.h),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 3.w,
                      mainAxisSpacing: 1.5.h,
                      childAspectRatio: 1.1,
                      children: [
                        _buildActionButton(
                          context,
                          theme,
                          isDark,
                          label: 'Create Offer',
                          icon: Icons.add_box_outlined,
                          onTap: () => context.push('/business/create-offer'),
                        ),
                        _buildActionButton(
                          context,
                          theme,
                          isDark,
                          label: 'Manage Offers',
                          icon: Icons.settings_suggest_outlined,
                          onTap: () => context.push('/business/manage-offers'),
                        ),
                        _buildActionButton(
                          context,
                          theme,
                          isDark,
                          label: 'View Analytics',
                          icon: Icons.bar_chart_outlined,
                          onTap: () => context.push('/business/analytics'),
                        ),
                        _buildActionButton(
                          context,
                          theme,
                          isDark,
                          label: 'Notifications',
                          icon: Icons.notifications_active_outlined,
                          onTap: () => context.push('/notifications'),
                        ),
                        _buildActionButton(
                          context,
                          theme,
                          isDark,
                          label: 'Settings',
                          icon: Icons.settings_outlined,
                          onTap: () => context.push('/business/settings'),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),

                    // Recent Activity list
                    Text(
                      'Recent Activity',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 15.sp,
                      ),
                    ),
                    SizedBox(height: 1.5.h),
                    _buildActivityList(theme, isDark),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner(ThemeData theme, bool isDark) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(5.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E1E2F), const Color(0xFF2E2E3F)]
              : [theme.colorScheme.primary.withValues(alpha: 0.1), theme.colorScheme.primary.withValues(alpha: 0.2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.sp),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.storefront_outlined, color: theme.colorScheme.primary, size: 18.sp),
              SizedBox(width: 2.w),
              Text(
                '🏪 Business Owner Unlocked',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.5.h),
          Text(
            'Grow Your Customer Reach',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 17.sp,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            'Create instant deals, track view metrics, and manage your restaurant slots directly in real-time.',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 13.sp,
              color: theme.colorScheme.onBackground.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    ThemeData theme, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : Colors.white,
        borderRadius: BorderRadius.circular(18.sp),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: theme.colorScheme.onBackground.withValues(alpha: 0.6),
                ),
              ),
              Icon(icon, color: color, size: 16.sp),
            ],
          ),
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
              color: theme.colorScheme.onBackground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    ThemeData theme,
    bool isDark, {
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 1.2.h),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF242424) : Colors.white,
          borderRadius: BorderRadius.circular(16.sp),
          border: Border.all(
            color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 18.sp),
            SizedBox(height: 1.h),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onBackground,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityList(ThemeData theme, bool isDark) {
    final activities = [
      {'title': 'Offer Liked', 'desc': 'Jane Doe liked your Pizza Hut promotion.', 'time': '5m ago', 'icon': Icons.favorite_border_rounded, 'color': Colors.redAccent},
      {'title': 'Offer Saved', 'desc': '3 customers saved your flat 30% sneakers deal.', 'time': '1h ago', 'icon': Icons.bookmark_border_rounded, 'color': Colors.green},
      {'title': 'New Follower', 'desc': 'Urban Fitness started following your store.', 'time': '3h ago', 'icon': Icons.person_add_alt_1_outlined, 'color': Colors.blue},
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : Colors.white,
        borderRadius: BorderRadius.circular(20.sp),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
          width: 1.5,
        ),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: activities.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
        ),
        itemBuilder: (context, index) {
          final act = activities[index];
          return ListTile(
            leading: CircleAvatar(
              radius: 18,
              backgroundColor: (act['color'] as Color).withValues(alpha: 0.1),
              child: Icon(act['icon'] as IconData, color: act['color'] as Color, size: 15.sp),
            ),
            title: Text(
              act['title'] as String,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5.sp, color: theme.colorScheme.onBackground),
            ),
            subtitle: Text(
              act['desc'] as String,
              style: TextStyle(fontSize: 12.sp, color: theme.colorScheme.onBackground.withValues(alpha: 0.6)),
            ),
            trailing: Text(
              act['time'] as String,
              style: TextStyle(fontSize: 11.sp, color: theme.colorScheme.onBackground.withValues(alpha: 0.4)),
            ),
          );
        },
      ),
    );
  }
}
