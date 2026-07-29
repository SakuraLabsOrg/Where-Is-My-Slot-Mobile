import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/presentation/widgets/app_glass_card.dart';
import '../../../../../core/presentation/widgets/app_badge.dart';

/// BusinessOverviewCard displays live metrics (Views, Subscribers, Followers, Offers Count)
/// and business approval status banners.
class BusinessOverviewCard extends StatelessWidget {
  final String status; // 'DRAFT', 'PENDING_APPROVAL', 'APPROVED', 'REJECTED'
  final int activeOffersCount;

  const BusinessOverviewCard({
    super.key,
    required this.status,
    required this.activeOffersCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        // Approval Status Banner if not APPROVED
        if (status == 'PENDING' || status == 'PENDING_APPROVAL') ...[
          AppGlassCard(
            borderColor: AppColors.warningOrange,
            backgroundColor: AppColors.warningOrange.withValues(alpha: 0.12),
            child: Row(
              children: [
                const Icon(Icons.hourglass_top_rounded, color: AppColors.warningOrange, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Text(
                            'Application Pending Review',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.warningOrange,
                            ),
                          ),
                          SizedBox(width: 6),
                          AppBadge(type: AppBadgeType.statusPending),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Your business is under review by Offer Social team. Draft tools are active; live publishing unlocks upon approval.',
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
        ],

        // Metrics Grid
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                'Views Today',
                '1,245',
                Icons.remove_red_eye_outlined,
                AppColors.primary,
                isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                'Subscribers',
                '840',
                Icons.mark_email_read_outlined,
                AppColors.accentGreen,
                isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                'Followers',
                '1,520',
                Icons.people_outline_rounded,
                AppColors.blueAction,
                isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                'Active Offers',
                '$activeOffersCount',
                Icons.local_offer_outlined,
                AppColors.accentYellowDark,
                isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricTile(String title, String value, IconData icon, Color color, bool isDark) {
    return AppGlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                ),
              ),
              Icon(icon, color: color, size: 18),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
