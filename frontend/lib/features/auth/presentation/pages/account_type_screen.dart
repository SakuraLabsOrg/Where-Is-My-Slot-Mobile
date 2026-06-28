import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/theme/app_colors.dart';

class AccountTypeScreen extends StatelessWidget {
  final String? redirect;

  const AccountTypeScreen({
    super.key,
    this.redirect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 2.h),
              Text(
                'How will you use Slot?',
                style: theme.textTheme.displayMedium?.copyWith(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.primaryText,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                'Choose how you want to get started. You can always upgrade later from settings.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                  height: 1.45,
                ),
              ),
              SizedBox(height: 5.h),

              // Normal User Card
              _AccountTypeCard(
                isDark: isDark,
                theme: theme,
                icon: Icons.person_rounded,
                iconBgColor: const Color(0xFF3B82F6),
                title: 'Normal User',
                subtitle:
                    'Browse offers, save slots, follow businesses and get notified of flash deals nearby.',
                features: const [
                  'Browse & save offers',
                  'Follow favourite businesses',
                  'Real-time slot notifications',
                  'Explore nearby deals',
                ],
                badgeLabel: 'Most Common',
                badgeColor: const Color(0xFF3B82F6),
                isPrimary: false,
                onTap: () {
                  if (redirect != null && redirect!.isNotEmpty) {
                    context.go(redirect!);
                  } else {
                    context.go('/home');
                  }
                },
              ),

              SizedBox(height: 3.h),

              // Business Account Card
              _AccountTypeCard(
                isDark: isDark,
                theme: theme,
                icon: Icons.storefront_rounded,
                iconBgColor: theme.colorScheme.primary,
                title: 'List My Business',
                subtitle:
                    'Post offers, manage slot availability, track analytics and reach local customers.',
                features: const [
                  'Post & manage offers',
                  'Slot availability control',
                  'Analytics dashboard',
                  'Customer notifications',
                ],
                badgeLabel: 'Business',
                badgeColor: Color(0xFFFACC15),
                isPrimary: true,
                onTap: () => context.push('/onboarding/basics'),
              ),

              SizedBox(height: 4.h),

              Center(
                child: Text(
                  'You can upgrade to a business account anytime\nfrom your profile settings.',
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: isDark ? Colors.grey[600] : Colors.grey[400],
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountTypeCard extends StatelessWidget {
  final bool isDark;
  final ThemeData theme;
  final IconData icon;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final List<String> features;
  final String badgeLabel;
  final Color badgeColor;
  final bool isPrimary;
  final VoidCallback onTap;

  const _AccountTypeCard({
    required this.isDark,
    required this.theme,
    required this.icon,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.features,
    required this.badgeLabel,
    required this.badgeColor,
    this.isPrimary = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(5.w),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF242424) : Colors.white,
          borderRadius: BorderRadius.circular(22.sp),
          border: Border.all(
            color: isPrimary
                ? theme.colorScheme.primary.withValues(alpha: 0.5)
                : (isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB)),
            width: isPrimary ? 2.0 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isPrimary
                  ? theme.colorScheme.primary.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: 16,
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
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: iconBgColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14.sp),
                  ),
                  child: Icon(icon, color: iconBgColor, size: 22.sp),
                ),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20.sp),
                  ),
                  child: Text(
                    badgeLabel,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.primaryText,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13.sp,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                height: 1.45,
              ),
            ),
            SizedBox(height: 2.h),
            ...features.map((feature) => Padding(
                  padding: EdgeInsets.only(bottom: 0.8.h),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded,
                          color: iconBgColor, size: 14.sp),
                      SizedBox(width: 2.w),
                      Text(
                        feature,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: isDark ? Colors.grey[300] : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                )),
            SizedBox(height: 2.h),
            SizedBox(
              width: double.infinity,
              height: 5.5.h,
              child: Container(
                decoration: BoxDecoration(
                  gradient: isPrimary
                      ? LinearGradient(
                          colors: isDark
                              ? [
                                  theme.colorScheme.primary,
                                  theme.colorScheme.primary
                                ]
                              : [
                                  const Color(0xFFFACC15),
                                  const Color(0xFFEAB308)
                                ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        )
                      : null,
                  color: isPrimary
                      ? null
                      : (isDark
                          ? const Color(0xFF2A2A2A)
                          : const Color(0xFFF1F5F9)),
                  borderRadius: BorderRadius.circular(14.sp),
                ),
                child: ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: isPrimary
                        ? Colors.black
                        : (isDark ? Colors.white : Colors.black87),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.sp),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isPrimary
                            ? 'List My Business'
                            : 'Continue as Normal User',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 1.5.w),
                      Icon(Icons.arrow_forward_ios, size: 12.sp),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
