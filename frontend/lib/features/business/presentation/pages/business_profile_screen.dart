import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_glass_card.dart';
import '../../../../core/presentation/widgets/app_button.dart';
import '../../../../core/presentation/widgets/app_badge.dart';
import '../../../../core/presentation/widgets/app_avatar.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../bloc/business_bloc.dart';
import '../bloc/business_event.dart';
import '../bloc/business_state.dart';

/// BusinessProfileScreen displays dedicated Business Owner settings & profile details:
/// Business logo, verification badge, approval status, info, metrics, settings, support, and logout.
class BusinessProfileScreen extends StatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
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
      appBar: AppBar(
        title: const Text('Store Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note_rounded),
            onPressed: () => context.push('/business/edit-profile'),
          ),
        ],
      ),
      body: BlocBuilder<BusinessBloc, BusinessState>(
        bloc: getIt<BusinessBloc>(),
        builder: (context, state) {
          final biz = state.activeBusiness;
          if (biz == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final status = biz.status.toUpperCase();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Store Avatar & Verification
                AppGlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          AppAvatar(
                            imageUrl: biz.logo,
                            name: biz.name,
                            radius: 30,
                            showStatusRing: true,
                            statusRingColor: AppColors.accentYellow,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        biz.name,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const AppBadge(type: AppBadgeType.verified),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  biz.category,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                if (status == 'PENDING' || status == 'PENDING_APPROVAL')
                                  const AppBadge(type: AppBadgeType.statusPending)
                                else
                                  const AppBadge(type: AppBadgeType.statusApproved),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricTile('Followers', '1,520', isDark),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricTile('Subscribers', '840', isDark),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Settings Group
                AppGlassCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.storefront_outlined, color: AppColors.primary),
                        title: Text(
                          'Edit Store Details',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          'Update timings, address & amenities',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push('/business/edit-profile'),
                      ),
                      Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),
                      ListTile(
                        leading: const Icon(Icons.settings_outlined, color: AppColors.primary),
                        title: Text(
                          'Business Settings',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          'Notifications, permissions & security',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push('/business/settings'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                AppButton(
                  text: 'Logout Store Account',
                  variant: AppButtonVariant.outline,
                  height: 48,
                  onPressed: () => context.read<AuthBloc>().add(AuthLogoutRequested()),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricTile(String title, String count, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : AppColors.softPurple.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
