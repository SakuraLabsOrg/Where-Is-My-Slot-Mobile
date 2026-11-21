import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_state.dart';
import '../../../posts/domain/entities/post_entity.dart';
import '../bloc/business_bloc.dart';
import '../bloc/business_state.dart';

class AnalyticsDashboardScreen extends StatelessWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Analytics & Insights',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: const AppBackButton(),
      ),
      body: SafeArea(
        child: BlocBuilder<BusinessBloc, BusinessState>(
          bloc: getIt<BusinessBloc>(),
          builder: (context, bizState) {
            final biz = bizState.activeBusiness ??
                (bizState.ownedBusinesses.isNotEmpty ? bizState.ownedBusinesses.first : null);
            final bizId = biz?.id ?? '';

            return BlocBuilder<HomeBloc, HomeState>(
              builder: (context, homeState) {
                final List<PostEntity> bizPosts = (homeState is HomeLoaded && bizId.isNotEmpty)
                    ? homeState.posts.where((p) => p.businessId == bizId).toList()
                    : <PostEntity>[];
                final totalViews = bizPosts.fold<int>(0, (sum, p) => sum + p.views);
                final totalLikes = bizPosts.fold<int>(0, (sum, p) => sum + p.likesCount);
                final sortedPosts = List<PostEntity>.from(bizPosts)
                  ..sort((a, b) => b.views.compareTo(a.views));
                final topPosts = sortedPosts.take(5).toList();

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Performance Overview',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 15.sp,
                        ),
                      ),
                      SizedBox(height: 1.5.h),

                      // Real Summary Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(5.w),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF242424) : Colors.white,
                          borderRadius: BorderRadius.circular(20.sp),
                          border: Border.all(
                            color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildStat('$totalViews', 'Post Views', theme),
                            _buildStat('$totalLikes', 'Post Likes', theme),
                            _buildStat('${bizPosts.length}', 'Total Posts', theme),
                          ],
                        ),
                      ),
                      SizedBox(height: 3.h),

                      Text(
                        'Top Performing Posts',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 15.sp,
                        ),
                      ),
                      SizedBox(height: 1.5.h),

                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF242424) : Colors.white,
                          borderRadius: BorderRadius.circular(20.sp),
                          border: Border.all(
                            color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
                            width: 1.5,
                          ),
                        ),
                        child: topPosts.isEmpty
                            ? Padding(
                                padding: EdgeInsets.all(5.w),
                                child: Text(
                                  'No posts published yet. Create a post to track views and likes.',
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                  ),
                                ),
                              )
                            : Column(
                                children: List.generate(topPosts.length, (i) {
                                  final post = topPosts[i];
                                  final title = post.text.isNotEmpty ? post.text : 'Post';
                                  return _buildTopOfferItem(
                                    title,
                                    '${post.views} views • ${post.likesCount} likes',
                                    theme,
                                    i < topPosts.length - 1,
                                  );
                                }),
                              ),
                      ),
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

  Widget _buildStat(String value, String label, ThemeData theme) {
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 18.sp,
            color: theme.colorScheme.primary,
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5.sp,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildTopOfferItem(String title, String stats, ThemeData theme, bool showDivider) {
    return Column(
      children: [
        ListTile(
          leading: const CircleAvatar(
            backgroundColor: Colors.blueAccent,
            child: Icon(Icons.star, color: Colors.white),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(stats),
        ),
        if (showDivider)
          const Divider(height: 1, indent: 70),
      ],
    );
  }
}
