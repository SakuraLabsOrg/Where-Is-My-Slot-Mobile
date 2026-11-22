import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/main.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../bloc/business_bloc.dart';
import '../bloc/business_event.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';

class BusinessSettingsScreen extends StatelessWidget {
  const BusinessSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Business Settings',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: const AppBackButton(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Theme Override',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 15.sp,
                ),
              ),
              SizedBox(height: 1.5.h),

              ValueListenableBuilder<ThemeMode>(
                valueListenable: OfferSocialApp.themeNotifier,
                builder: (context, currentMode, _) {
                  return Container(
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF242424) : Colors.white,
                      borderRadius: BorderRadius.circular(20.sp),
                      border: Border.all(
                        color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildThemeOption(
                          context: context,
                          title: 'System Default',
                          subtitle: 'Follow device preferences',
                          icon: Icons.brightness_auto_rounded,
                          isActive: currentMode == ThemeMode.system,
                          onTap: () => OfferSocialApp.themeNotifier.value = ThemeMode.system,
                          showDivider: true,
                        ),
                        _buildThemeOption(
                          context: context,
                          title: 'Light Mode',
                          subtitle: 'Sleek white background & contrast',
                          icon: Icons.wb_sunny_rounded,
                          isActive: currentMode == ThemeMode.light,
                          onTap: () => OfferSocialApp.themeNotifier.value = ThemeMode.light,
                          showDivider: true,
                        ),
                        _buildThemeOption(
                          context: context,
                          title: 'Dark Mode',
                          subtitle: 'High contrast black UI & low eye strain',
                          icon: Icons.nightlight_round_rounded,
                          isActive: currentMode == ThemeMode.dark,
                          onTap: () => OfferSocialApp.themeNotifier.value = ThemeMode.dark,
                          showDivider: false,
                        ),
                      ],
                    ),
                  );
                },
              ),
              SizedBox(height: 3.h),

              Text(
                'Business Controls',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 15.sp,
                ),
              ),
              SizedBox(height: 1.5.h),

              Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF242424) : Colors.white,
                  borderRadius: BorderRadius.circular(20.sp),
                  border: Border.all(
                    color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    _buildSettingItem(
                      context: context,
                      title: 'Edit Business Profile',
                      icon: Icons.storefront_outlined,
                      onTap: () => context.push('/business/edit-profile'),
                      showDivider: true,
                    ),
                    _buildSettingItem(
                      context: context,
                      title: 'Notification Center',
                      icon: Icons.notifications_active_outlined,
                      onTap: () => context.push('/notifications'),
                      showDivider: true,
                    ),
                    _buildSettingItem(
                      context: context,
                      title: 'Privacy & Security',
                      icon: Icons.lock_outline_rounded,
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Privacy & Security'),
                            content: const Text(
                              'Your business session is secured with encrypted token storage. '
                              'Use Log Out below to revoke this device session.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                        );
                      },
                      showDivider: false,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 3.h),

              SizedBox(
                width: double.infinity,
                height: 6.h,
                child: OutlinedButton.icon(
                  onPressed: () {
                    AppSnackBar.show(
                      context,
                      message: 'Switched to Personal View',
                      type: SnackBarType.info,
                    );
                    context.go('/home');
                  },
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: const Text(
                    'Switch to Personal View',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.sp)),
                  ),
                ),
              ),
              SizedBox(height: 1.5.h),

              SizedBox(
                width: double.infinity,
                height: 6.h,
                child: ElevatedButton.icon(
                  onPressed: () {
                    getIt<AuthBloc>().add(AuthLogoutRequested());
                    getIt<BusinessBloc>().add(BusinessClearRequested());
                    AppSnackBar.show(
                      context,
                      message: 'Logged out of business account',
                      type: SnackBarType.info,
                    );
                    context.go('/auth');
                  },
                  icon: const Icon(Icons.logout_rounded, color: Colors.white),
                  label: const Text(
                    'Log Out',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent[700],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.sp)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeOption({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
    required bool showDivider,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.sp),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.8.h),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isActive ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  size: 20.sp,
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                          fontSize: 14.5.sp,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isActive)
                  Icon(
                    Icons.check_circle_rounded,
                    color: theme.colorScheme.primary,
                    size: 18.sp,
                  ),
              ],
            ),
          ),
          if (showDivider)
            Divider(
              height: 1,
              indent: 14.w,
              color: theme.brightness == Brightness.dark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
            ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required BuildContext context,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    required bool showDivider,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.sp),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  size: 20.sp,
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 14.5.sp,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  size: 14.sp,
                ),
              ],
            ),
          ),
          if (showDivider)
            Divider(
              height: 1,
              indent: 14.w,
              color: theme.brightness == Brightness.dark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
            ),
        ],
      ),
    );
  }
}
