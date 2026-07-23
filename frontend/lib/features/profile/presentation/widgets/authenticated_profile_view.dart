import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../onboarding/data/repositories/business_repository.dart';

class AuthenticatedProfileView extends StatelessWidget {
  final UserEntity user;
  final ListedBusiness? business;

  const AuthenticatedProfileView({
    super.key,
    required this.user,
    this.business,
  });

  Widget _buildImageWidget(String? pathOrUrl, {double? width, double? height, BoxFit fit = BoxFit.cover}) {
    if (pathOrUrl == null || pathOrUrl.isEmpty) {
      return Container(
        width: width,
        height: height,
        color: const Color(0xFF2A2A35),
        child: const Icon(Icons.storefront_rounded, color: AppColors.accentYellow, size: 24),
      );
    }
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return Image.network(
        pathOrUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => Container(
          width: width,
          height: height,
          color: const Color(0xFF2A2A35),
          child: const Icon(Icons.storefront_rounded, color: AppColors.accentYellow, size: 24),
        ),
      );
    } else if (File(pathOrUrl).existsSync()) {
      return Image.file(
        File(pathOrUrl),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => Container(
          width: width,
          height: height,
          color: const Color(0xFF2A2A35),
          child: const Icon(Icons.storefront_rounded, color: AppColors.accentYellow, size: 24),
        ),
      );
    }
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF2A2A35),
      child: const Icon(Icons.storefront_rounded, color: AppColors.accentYellow, size: 24),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final primaryTextColor = isDark ? Colors.white : Colors.black87;
    final secondaryTextColor = isDark ? const Color(0xFFCBD5E1) : Colors.black54;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sleek User Profile Header Card
          _buildUserHeaderCard(context, theme, isDark, primaryTextColor, secondaryTextColor),
          SizedBox(height: 2.5.h),

          // Business Section (Pending Banner with Cover/Logo or Approved Hub)
          _buildBusinessSection(context, theme, isDark, primaryTextColor, secondaryTextColor),
          SizedBox(height: 2.5.h),

          // Settings & Features Options Header
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'Account & Preferences',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: secondaryTextColor,
              ),
            ),
          ),

          // Option Tiles Group Container
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.border,
                width: 1.2,
              ),
            ),
            child: Column(
              children: [
                _buildOptionTile(
                  context,
                  icon: Icons.person_outline_rounded,
                  title: 'Account Settings',
                  subtitle: 'Manage profile, email & security',
                  isDark: isDark,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  onTap: () => context.push('/account-settings'),
                ),
                _buildDivider(isDark),
                _buildOptionTile(
                  context,
                  icon: Icons.bookmark_border_rounded,
                  title: 'Saved Offers & Slots',
                  subtitle: 'View bookmarked deals & reservations',
                  isDark: isDark,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  onTap: () {},
                ),
                _buildDivider(isDark),
                _buildOptionTile(
                  context,
                  icon: Icons.history_rounded,
                  title: 'Activity History',
                  subtitle: 'Recent bookings & check-ins',
                  isDark: isDark,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  onTap: () {},
                ),
                _buildDivider(isDark),
                _buildOptionTile(
                  context,
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  subtitle: 'Manage alerts & push updates',
                  isDark: isDark,
                  primaryTextColor: primaryTextColor,
                  secondaryTextColor: secondaryTextColor,
                  onTap: () => context.push('/notifications'),
                ),
              ],
            ),
          ),
          SizedBox(height: 2.5.h),

          // Logout Action Container
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.redAccent.withValues(alpha: 0.3),
                width: 1.2,
              ),
            ),
            child: _buildOptionTile(
              context,
              icon: Icons.logout_rounded,
              title: 'Logout',
              subtitle: 'Sign out of your account',
              isDark: isDark,
              textColor: Colors.redAccent,
              iconColor: Colors.redAccent,
              primaryTextColor: Colors.redAccent,
              secondaryTextColor: Colors.redAccent.withValues(alpha: 0.7),
              onTap: () => context.read<AuthBloc>().add(AuthLogoutRequested()),
            ),
          ),
          SizedBox(height: 3.h),
        ],
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      height: 1,
      thickness: 1,
      color: isDark ? AppColors.darkBorder.withValues(alpha: 0.5) : AppColors.border.withValues(alpha: 0.5),
    );
  }

  Widget _buildUserHeaderCard(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    Color primaryTextColor,
    Color secondaryTextColor,
  ) {
    final displayName = (business != null && business!.name.isNotEmpty)
        ? business!.name
        : (user.profile.displayName.isNotEmpty ? user.profile.displayName : 'Business Partner');

    final avatarUrl = user.profile.avatarUrl ?? business?.logo;
    final initial = displayName[0].toUpperCase();

    return Container(
      padding: EdgeInsets.all(4.5.w),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          // Avatar with Yellow Accent Ring
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accentYellow, width: 2),
            ),
            child: ClipOval(
              child: SizedBox(
                width: 52,
                height: 52,
                child: (avatarUrl != null && avatarUrl.isNotEmpty)
                    ? _buildImageWidget(avatarUrl, width: 52, height: 52)
                    : Container(
                        color: isDark ? const Color(0xFF2C2C35) : const Color(0xFFF1F5F9),
                        child: Center(
                          child: Text(
                            initial,
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.accentYellow,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
          SizedBox(width: 4.w),

          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: TextStyle(
                    fontSize: 16.5.sp,
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor,
                  ),
                ),
                SizedBox(height: 0.4.h),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.accentYellow.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '@${user.profile.username}',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.accentYellow : const Color(0xFFB45309),
                    ),
                  ),
                ),
                SizedBox(height: 0.6.h),
                Text(
                  user.account.email,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessSection(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    Color primaryTextColor,
    Color secondaryTextColor,
  ) {
    if (business == null) {
      return Container(
        padding: EdgeInsets.all(4.5.w),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: AppColors.accentYellow.withValues(alpha: 0.4),
            width: 1.4,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.accentYellow.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.storefront_rounded, color: AppColors.accentYellow, size: 22),
                ),
                SizedBox(width: 3.w),
                Text(
                  'Own a Business?',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.2.h),
            Text(
              'List your business to launch flash sales, manage real-time parking slots, and connect with customers nearby.',
              style: TextStyle(
                fontSize: 12.5.sp,
                height: 1.4,
                color: secondaryTextColor,
              ),
            ),
            SizedBox(height: 2.h),
            SizedBox(
              width: double.infinity,
              height: 5.2.h,
              child: ElevatedButton.icon(
                onPressed: () => context.push('/onboarding/basics'),
                icon: const Icon(Icons.add_business_rounded, size: 18),
                label: const Text('List My Business', style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentYellow,
                  foregroundColor: AppColors.primaryText,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (business!.status == 'PENDING') {
      // Hero Store Preview Card (With Cover Photo & Logo Preview)
      return Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E26) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: Colors.amber.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            // Cover Photo with Overlapping Logo Avatar
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
                  child: SizedBox(
                    height: 13.h,
                    width: double.infinity,
                    child: _buildImageWidget(business!.coverPhoto),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.hourglass_top_rounded, size: 12, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          'Pending Approval',
                          style: TextStyle(
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: -22,
                  left: 16,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: isDark ? const Color(0xFF1E1E26) : Colors.white, width: 2.5),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
                      ],
                    ),
                    child: ClipOval(
                      child: _buildImageWidget(business!.logo, width: 52, height: 52),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),

            // Store Info & Status Timeline
            Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          business!.name.isNotEmpty ? business!.name : 'Your Store Listing',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: primaryTextColor,
                          ),
                        ),
                      ),
                      if (business!.category.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accentYellow.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            business!.category,
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.accentYellow : const Color(0xFFB45309),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Your business submission is under verification. Approval usually takes 2-4 business hours.',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      height: 1.4,
                      color: secondaryTextColor,
                    ),
                  ),
                  SizedBox(height: 2.h),

                  // Progress Timeline Indicator
                  Row(
                    children: [
                      _buildTimelineStep('Submitted', isDone: true, isDark: isDark),
                      _buildTimelineLine(isDone: true),
                      _buildTimelineStep('Admin Review', isDone: false, isActive: true, isDark: isDark),
                      _buildTimelineLine(isDone: false),
                      _buildTimelineStep('Live Store', isDone: false, isDark: isDark),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Approved Business Dashboard Hub Card
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.accentYellow.withValues(alpha: 0.5),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
                child: SizedBox(
                  height: 13.h,
                  width: double.infinity,
                  child: _buildImageWidget(business!.coverPhoto),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_rounded, size: 13, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        'Verified Store',
                        style: TextStyle(fontSize: 10.5.sp, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: -22,
                left: 16,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: isDark ? const Color(0xFF1E1E26) : Colors.white, width: 2.5),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
                    ],
                  ),
                  child: ClipOval(
                    child: _buildImageWidget(business!.logo, width: 52, height: 52),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),

          Padding(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  business!.name,
                  style: TextStyle(
                    fontSize: 16.5.sp,
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor,
                  ),
                ),
                SizedBox(height: 1.5.h),
                Wrap(
                  spacing: 2.w,
                  runSpacing: 1.2.h,
                  children: [
                    _buildBusinessChip(context, Icons.dashboard_rounded, 'Dashboard', () => context.push('/business/dashboard'), isDark, primaryTextColor),
                    _buildBusinessChip(context, Icons.analytics_rounded, 'Analytics', () => context.push('/business/analytics'), isDark, primaryTextColor),
                    _buildBusinessChip(context, Icons.flash_on_rounded, 'Flash Deals', () => context.push('/business/offers'), isDark, primaryTextColor),
                    _buildBusinessChip(context, Icons.local_parking_rounded, 'Parking', () => context.push('/business/parking-management'), isDark, primaryTextColor),
                    _buildBusinessChip(context, Icons.edit_note_rounded, 'Edit Profile', () => context.push('/business/edit-profile'), isDark, primaryTextColor),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(String label, {required bool isDone, bool isActive = false, required bool isDark}) {
    return Column(
      children: [
        CircleAvatar(
          radius: 11,
          backgroundColor: isDone
              ? Colors.green
              : (isActive ? Colors.amber : (isDark ? const Color(0xFF2C2C35) : Colors.grey[300])),
          child: Icon(
            isDone ? Icons.check_rounded : (isActive ? Icons.schedule_rounded : Icons.lock_outline_rounded),
            size: 13,
            color: (isDone || isActive) ? Colors.black87 : Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            fontWeight: (isDone || isActive) ? FontWeight.bold : FontWeight.normal,
            color: (isDone || isActive) ? (isDark ? Colors.white : Colors.black87) : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineLine({required bool isDone}) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 16),
        color: isDone ? Colors.green : Colors.grey.withValues(alpha: 0.3),
      ),
    );
  }

  Widget _buildBusinessChip(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
    bool isDark,
    Color primaryTextColor,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF262630) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.accentYellow),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.bold, color: primaryTextColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isDark,
    required Color primaryTextColor,
    required Color secondaryTextColor,
    Color? textColor,
    Color? iconColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.6.h),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (iconColor ?? AppColors.accentYellow).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor ?? AppColors.accentYellow, size: 20),
            ),
            SizedBox(width: 3.5.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.bold,
                      color: textColor ?? primaryTextColor,
                    ),
                  ),
                  SizedBox(height: 0.2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
          ],
        ),
      ),
    );
  }
}
