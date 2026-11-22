import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/main.dart';

class SettingsTabView extends StatelessWidget {
  final bool isLoggedIn;
  final VoidCallback onLogout;
  final VoidCallback onLogin;

  const SettingsTabView({
    super.key,
    required this.isLoggedIn,
    required this.onLogout,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Theme Preference',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 15.sp,
            ),
          ),
          SizedBox(height: 1.5.h),
          
          // Theme selector card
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
            'General Settings',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 15.sp,
            ),
          ),
          SizedBox(height: 1.5.h),
          
          // General settings cards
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
                  title: 'Notification Center (Alerts)',
                  icon: Icons.notifications_active_outlined,
                  showDivider: true,
                  onTap: () => context.push('/notifications'),
                ),
                _buildSettingItem(
                  context: context,
                  title: 'Notification Preferences',
                  icon: Icons.notifications_none_rounded,
                  showDivider: true,
                ),
                _buildSettingItem(
                  context: context,
                  title: 'Account Settings',
                  icon: Icons.person_outline_rounded,
                  showDivider: true,
                  onTap: () => context.push('/account-settings'),
                ),
                _buildSettingItem(
                  context: context,
                  title: 'Privacy & Security',
                  icon: Icons.lock_outline_rounded,
                  showDivider: true,
                ),
                _buildSettingItem(
                  context: context,
                  title: 'Help & Support',
                  icon: Icons.help_outline_rounded,
                  showDivider: true,
                ),
                if (isLoggedIn)
                  _buildSettingItem(
                    context: context,
                    title: 'Logout',
                    icon: Icons.logout_rounded,
                    textColor: Colors.redAccent,
                    showDivider: false,
                    onTap: onLogout,
                  )
                else
                  _buildSettingItem(
                    context: context,
                    title: 'Sign In / Sign Up',
                    icon: Icons.login_rounded,
                    textColor: theme.colorScheme.primary,
                    showDivider: false,
                    onTap: onLogin,
                  ),
              ],
            ),
          ),
        ],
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
    required bool showDivider,
    Color? textColor,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap ?? () {},
      borderRadius: BorderRadius.circular(20.sp),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: textColor ?? theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  size: 20.sp,
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 14.5.sp,
                      color: textColor,
                      fontWeight: textColor != null ? FontWeight.bold : FontWeight.normal,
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
