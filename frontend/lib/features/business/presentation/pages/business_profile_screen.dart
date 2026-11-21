import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/app_badge.dart';
import '../../../../core/presentation/widgets/app_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_state.dart';
import '../../../parking/presentation/widgets/business_parking_tab.dart';
import '../../../posts/domain/entities/post_entity.dart';
import '../bloc/business_bloc.dart';
import '../bloc/business_event.dart';
import '../bloc/business_state.dart';
import '../widgets/details/business_about_tab.dart';
import '../widgets/details/business_detail_header.dart';
import '../widgets/details/business_offers_tab.dart';

/// BusinessProfileScreen shows the business owner a live preview of their
/// public storefront (mirroring BusinessDetailsScreen) with quick owner
/// actions to edit their profile, open the dashboard, or access settings.
class BusinessProfileScreen extends StatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  int _selectedTabIndex = 0; // 0: Deals, 1: About, 2: Parking

  @override
  void initState() {
    super.initState();
    getIt<BusinessBloc>().add(BusinessLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: BlocBuilder<BusinessBloc, BusinessState>(
        bloc: getIt<BusinessBloc>(),
        builder: (context, state) {
          final biz = state.activeBusiness ??
              (state.ownedBusinesses.isNotEmpty ? state.ownedBusinesses.first : null);
          if (biz == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final status = biz.status.toUpperCase();
          final isPending = status == 'PENDING' || status == 'PENDING_APPROVAL';

          final homeState = context.watch<HomeBloc>().state;
          final List<PostEntity> businessPosts = homeState is HomeLoaded
              ? homeState.posts.where((p) => p.businessId == biz.id).toList()
              : <PostEntity>[];
          final businessDeals = homeState is HomeLoaded
              ? homeState.flashDeals.where((d) => d.businessId == biz.id).toList()
              : [];
          final dealsTabCount =
              businessDeals.isNotEmpty ? businessDeals.length : businessPosts.length;

          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            bottomNavigationBar: SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
                  border: Border(
                    top: BorderSide(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        text: 'Edit Profile',
                        variant: AppButtonVariant.primary,
                        icon: Icons.edit_outlined,
                        height: 44,
                        borderRadius: 12,
                        onPressed: () => context.push('/business/edit-profile'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        text: 'Dashboard',
                        variant: AppButtonVariant.outline,
                        icon: Icons.dashboard_outlined,
                        height: 44,
                        borderRadius: 12,
                        onPressed: () => context.push('/business/dashboard'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            body: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  BusinessDetailHeader(
                    name: biz.name,
                    category: biz.category,
                    coverPhoto: biz.coverPhoto,
                    logo: biz.logo,
                    isVerified: biz.isVerified,
                    location: [biz.city, biz.state].where((s) => s.isNotEmpty).join(', '),
                    timings: biz.timings,
                  ),
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Owner Preview Bar
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkCardBackground
                                  : AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark ? AppColors.darkBorder : AppColors.border,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.visibility_outlined,
                                  size: 16,
                                  color: isDark
                                      ? AppColors.darkSecondaryText
                                      : AppColors.secondaryText,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Public Storefront Preview',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.darkPrimaryText
                                          : AppColors.primaryText,
                                    ),
                                  ),
                                ),
                                AppBadge(
                                  type: isPending
                                      ? AppBadgeType.statusPending
                                      : AppBadgeType.statusApproved,
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () => context.push('/business/settings'),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: Icon(
                                      Icons.settings_outlined,
                                      size: 18,
                                      color: isDark
                                          ? AppColors.darkSecondaryText
                                          : AppColors.secondaryText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Segmented Tabs (Deals / About / Parking)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: SizedBox(
                            width: double.infinity,
                            child: CupertinoSlidingSegmentedControl<int>(
                              groupValue: _selectedTabIndex,
                              thumbColor: AppColors.primary,
                              backgroundColor: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.black.withValues(alpha: 0.05),
                              children: {
                                0: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  child: Text(
                                    'Deals ($dealsTabCount)',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: _selectedTabIndex == 0
                                          ? Colors.black
                                          : (isDark
                                              ? AppColors.darkSecondaryText
                                              : AppColors.secondaryText),
                                    ),
                                  ),
                                ),
                                1: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  child: Text(
                                    'About',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: _selectedTabIndex == 1
                                          ? Colors.black
                                          : (isDark
                                              ? AppColors.darkSecondaryText
                                              : AppColors.secondaryText),
                                    ),
                                  ),
                                ),
                                2: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  child: Text(
                                    'Parking',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: _selectedTabIndex == 2
                                          ? Colors.black
                                          : (isDark
                                              ? AppColors.darkSecondaryText
                                              : AppColors.secondaryText),
                                    ),
                                  ),
                                ),
                              },
                              onValueChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedTabIndex = val);
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ];
              },
              body: IndexedStack(
                index: _selectedTabIndex,
                children: [
                  BusinessOffersTab(
                    offers: businessDeals,
                    posts: businessPosts,
                    businessName: biz.name,
                  ),
                  BusinessAboutTab(business: biz),
                  BusinessParkingTab(
                    businessId: biz.id,
                    businessName: biz.name,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
