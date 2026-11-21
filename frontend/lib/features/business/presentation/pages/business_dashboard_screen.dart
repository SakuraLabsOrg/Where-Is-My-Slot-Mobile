import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_state.dart';
import '../../../business/presentation/bloc/business_bloc.dart';
import '../../../business/presentation/bloc/business_event.dart';
import '../../../business/presentation/bloc/business_state.dart';
import '../widgets/dashboard/business_overview_card.dart';
import '../widgets/dashboard/business_quick_actions.dart';

/// BusinessDashboardScreen is the primary workspace landing screen for Business Owners:
/// Displays real store overview, approval status, and quick creation tools.
class BusinessDashboardScreen extends StatefulWidget {
  const BusinessDashboardScreen({super.key});

  @override
  State<BusinessDashboardScreen> createState() => _BusinessDashboardScreenState();
}

class _BusinessDashboardScreenState extends State<BusinessDashboardScreen> {
  @override
  void initState() {
    super.initState();
    final bizBloc = getIt<BusinessBloc>();
    if (bizBloc.state.ownedBusinesses.isEmpty) {
      bizBloc.add(BusinessLoadRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Business Workspace', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: SafeArea(
        child: BlocBuilder<BusinessBloc, BusinessState>(
          builder: (context, bizState) {
            final business = bizState.activeBusiness ??
                (bizState.ownedBusinesses.isNotEmpty ? bizState.ownedBusinesses.first : null);
            final status = business?.status ?? '';

            return BlocBuilder<HomeBloc, HomeState>(
              builder: (context, homeState) {
                final bizId = business?.id ?? '';
                int postViews = 0;
                int postLikes = 0;
                int postsAndDeals = 0;

                if (homeState is HomeLoaded && bizId.isNotEmpty) {
                  final bizPosts = homeState.posts.where((p) => p.businessId == bizId).toList();
                  final bizDeals = homeState.flashDeals.where((d) => d.businessId == bizId).toList();
                  postViews = bizPosts.fold<int>(0, (sum, p) => sum + p.views);
                  postLikes = bizPosts.fold<int>(0, (sum, p) => sum + p.likesCount);
                  postsAndDeals = bizPosts.length + bizDeals.length;
                }

                final parkingSlots = (business?.parkingAvailable ?? false)
                    ? (business?.parkingSlots ?? 0)
                    : 0;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.storefront_rounded, color: AppColors.primary, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  business?.name.isNotEmpty == true ? business!.name : 'My Business',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                                  ),
                                ),
                                if (business != null &&
                                    (business.category.isNotEmpty || business.city.isNotEmpty))
                                  Text(
                                    [business.category, business.city]
                                        .where((s) => s.isNotEmpty)
                                        .join(' • '),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      BusinessOverviewCard(
                        status: status,
                        postViewsCount: postViews,
                        postLikesCount: postLikes,
                        postsAndDealsCount: postsAndDeals,
                        parkingSlotsCount: parkingSlots,
                      ),
                      const SizedBox(height: 24),
                      const BusinessQuickActions(),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
