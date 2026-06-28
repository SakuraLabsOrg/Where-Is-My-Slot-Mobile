import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../auth/domain/entities/user_profile_entity.dart';

class ContributionsView extends StatelessWidget {
  final UserProfileEntity profile;
  final bool isDark;

  const ContributionsView({
    super.key,
    required this.profile,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardBg = isDark ? const Color(0xFF242424) : Colors.white;
    final borderColor = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Stats grid
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Contribution Score',
                  value: '${profile.contributionScore} pts',
                  icon: Icons.star_rounded,
                  theme: theme,
                  cardBg: cardBg,
                  borderColor: borderColor,
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _buildStatCard(
                  title: 'Parking Reports',
                  value: '${profile.parkingReportsCount} reports',
                  icon: Icons.local_parking_rounded,
                  theme: theme,
                  cardBg: cardBg,
                  borderColor: borderColor,
                ),
              ),
            ],
          ),
        ),

        // Badges/Achievements Section
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Community Badges',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 1.5.h),
              if (profile.achievements.isEmpty)
                Text(
                  'No badges earned yet. Submit parking updates to unlock rewards!',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                )
              else
                Wrap(
                  spacing: 3.w,
                  runSpacing: 1.5.h,
                  children: profile.achievements.map((badge) {
                    return Chip(
                      label: Text(
                        badge,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.black : Colors.white,
                        ),
                      ),
                      backgroundColor: theme.colorScheme.primary,
                      avatar: const Icon(Icons.workspace_premium, size: 16, color: Colors.black),
                      shape: StadiumBorder(),
                      side: BorderSide.none,
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required ThemeData theme,
    required Color cardBg,
    required Color borderColor,
  }) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.sp),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 20.sp),
          SizedBox(height: 1.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w900,
              color: theme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
