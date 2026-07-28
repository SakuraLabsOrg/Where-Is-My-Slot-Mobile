import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../business/presentation/bloc/business_bloc.dart';
import '../../../business/presentation/bloc/business_state.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_state.dart';

class ListBusinessCTA extends StatelessWidget {
  const ListBusinessCTA({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final authState = context.watch<AuthBloc>().state;
    final isBusinessRole = authState is AuthAuthenticated && authState.user.account.roles.contains('BUSINESS');
    
    return BlocBuilder<BusinessBloc, BusinessState>(
      builder: (context, state) {
        final hasBusiness = isBusinessRole || state.ownedBusinesses.isNotEmpty;

        if (hasBusiness) {
          final business = state.activeBusiness ?? (state.ownedBusinesses.isNotEmpty ? state.ownedBusinesses.first : null);
          if (business != null) {
            final status = business.status as String? ?? '';
            // If approved, hide the CTA entirely — user manages via dashboard
            if (status == 'APPROVED') return const SizedBox.shrink();
            // Only show the card for PENDING (or other non-approved states)
            return _buildLiveBusinessCard(context, theme, isDark, business);
          }
        }
        
        return _buildStaticCTA(context, theme, isDark);
      },
    );
  }

  Widget _buildLiveBusinessCard(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    dynamic business,
  ) {
    final isPending = business.status == 'PENDING';
    final logoUrl = business.logo != null && business.logo.isNotEmpty
        ? business.logo
        : null;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
      padding: EdgeInsets.all(5.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(
          color: theme.colorScheme.outline,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Title and Live Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'YOUR BUSINESS',
                style: TextStyle(
                  color: isDark ? AppColors.accentYellow : AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 11.5.sp,
                  letterSpacing: 0.8,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: isPending
                      ? Colors.orange.withValues(alpha: 0.15)
                      : AppColors.accentGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isPending ? 'PENDING' : 'ACTIVE',
                  style: TextStyle(
                    color: isPending ? Colors.orange : AppColors.accentGreen,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),

          // Business Details Row
          Row(
            children: [
              CircleAvatar(
                radius: 6.w,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                backgroundImage: logoUrl != null
                    ? CachedNetworkImageProvider(logoUrl)
                    : const CachedNetworkImageProvider(AppImages.placeholderBusiness),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      business.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 15.sp,
                        color: theme.colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 0.3.h),
                    Text(
                      '${business.category} • ${business.city}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12.sp,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.5.h),

          // Action/Dashboard Button
          if (isPending)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(3.5.w),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14.sp),
                border: Border.all(
                  color: Colors.orange.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.hourglass_empty_rounded, color: Colors.orange, size: 16.sp),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Text(
                      'Waiting for admin approval. Once approved, you can publish offers and manage slots.',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: isDark ? Colors.orange[200] : Colors.orange[800],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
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
                      color: const Color(0xFFFACC15).withValues(alpha: isDark ? 0.1 : 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () => context.push('/business/dashboard'),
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
                    'Go to Business Dashboard',
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStaticCTA(BuildContext context, ThemeData theme, bool isDark) {
    final homeState = context.watch<HomeBloc>().state;
    int businessCount = 15;
    int offerCount = 35;
    if (homeState is HomeLoaded) {
      if (homeState.nearbyBusinesses.isNotEmpty) {
        businessCount = homeState.nearbyBusinesses.length;
      }
      if (homeState.posts.isNotEmpty) {
        offerCount = homeState.posts.length;
      }
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFACC15), Color(0xFFEAB308)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFACC15).withValues(alpha: isDark ? 0.15 : 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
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
                  color: Colors.black.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.auto_graph_rounded,
                  color: Colors.black,
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 2.5.w),
              Text(
                'PARTNER WITH US',
                style: TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 12.sp,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            'Grow alongside $businessCount+ local partners!',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 17.5.sp,
              height: 1.2,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Reach nearby customers, fill empty slots, and publish flash offers instantly. $offerCount live promotions active now.',
            style: TextStyle(
              color: Colors.black.withValues(alpha: 0.7),
              fontSize: 13.5.sp,
              height: 1.35,
            ),
          ),
          SizedBox(height: 3.h),
          SizedBox(
            width: double.infinity,
            height: 5.5.h,
            child: ElevatedButton(
              onPressed: () {
                final authState = context.read<AuthBloc>().state;
                if (authState is AuthAuthenticated) {
                  context.push('/onboarding/basics');
                } else {
                  context.push('/auth/email?redirect=/onboarding/basics');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.sp),
                ),
              ),
              child: Text(
                'List Your Business',
                style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
