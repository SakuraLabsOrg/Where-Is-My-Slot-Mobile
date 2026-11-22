import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_glass_card.dart';
import '../../../../core/presentation/widgets/app_button.dart';
import '../../../../core/presentation/widgets/app_avatar.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../onboarding/data/repositories/business_repository.dart';

/// AuthenticatedProfileView presents the 2026 Normal User profile layout:
/// User avatar metadata, Saved & Subscribed shortcuts, Become Business action, and settings options.
class AuthenticatedProfileView extends StatelessWidget {
  final UserEntity user;
  final ListedBusiness? business;

  const AuthenticatedProfileView({
    super.key,
    required this.user,
    this.business,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final displayName = user.profile.displayName.isNotEmpty
        ? user.profile.displayName
        : 'NearSpot Member';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header User Avatar Card
          AppGlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                AppAvatar(
                  imageUrl: user.profile.avatarUrl,
                  name: displayName,
                  radius: 28,
                  showStatusRing: true,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                        ),
                      ),
                      if (user.profile.username.trim().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          '@${user.profile.username}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 2),
                      Text(
                        user.account.email,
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
          ),
          const SizedBox(height: 16),

          // Become Business CTA (if user does not own an approved business)
          if (business == null) ...[
            AppGlassCard(
              padding: const EdgeInsets.all(16),
              borderColor: AppColors.accentYellow.withValues(alpha: 0.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.storefront_rounded, color: AppColors.accentYellowDark, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        'Own a Business?',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Register your store to launch flash offers and manage parking availability.',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    text: 'Become a Business',
                    variant: AppButtonVariant.yellowAccent,
                    height: 44,
                    onPressed: () => context.push('/onboarding/basics'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Account Options Tiles
          AppGlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _buildTile(
                  context,
                  icon: Icons.person_outline_rounded,
                  title: 'Account Settings',
                  subtitle: 'Manage profile & security',
                  onTap: () => context.push('/account-settings'),
                  isDark: isDark,
                ),
                Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),
                _buildTile(
                  context,
                  icon: Icons.bookmark_border_rounded,
                  title: 'Saved Businesses & Offers',
                  subtitle: 'View bookmarked deals',
                  onTap: () {},
                  isDark: isDark,
                ),
                Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),
                _buildTile(
                  context,
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  subtitle: 'Manage alerts & push notifications',
                  onTap: () => context.push('/notifications'),
                  isDark: isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Logout Action
          AppButton(
            text: 'Logout',
            variant: AppButtonVariant.outline,
            height: 48,
            onPressed: () => context.read<AuthBloc>().add(AuthLogoutRequested()),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: 20,
        color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
      ),
    );
  }
}
