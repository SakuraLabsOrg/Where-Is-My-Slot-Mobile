import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/presentation/widgets/app_glass_card.dart';
import '../../../../../core/presentation/widgets/app_badge.dart';

/// BusinessOverviewCard displays real metrics from BusinessBloc & HomeBloc
/// and business approval status banners.
class BusinessOverviewCard extends StatelessWidget {
  final String status; // 'DRAFT', 'PENDING', 'PENDING_APPROVAL', 'APPROVED', 'REJECTED'
  final int postViewsCount;
  final int postLikesCount;
  final int postsAndDealsCount;
  final int parkingSlotsCount;

  const BusinessOverviewCard({
    super.key,
    required this.status,
    required this.postViewsCount,
    required this.postLikesCount,
    required this.postsAndDealsCount,
    required this.parkingSlotsCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final normalizedStatus = status.toUpperCase();

    return Column(
      children: [
        // Approval Status Banner if not APPROVED
        if (normalizedStatus == 'PENDING' || normalizedStatus == 'PENDING_APPROVAL') ...[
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
                      const Row(
                        children: [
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
                        'Your business is under review by NearSpot team. Draft tools are active; live publishing unlocks upon approval.',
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
        ] else if (normalizedStatus == 'DRAFT') ...[
          AppGlassCard(
            borderColor: Colors.grey,
            backgroundColor: Colors.grey.withValues(alpha: 0.12),
            child: Row(
              children: [
                const Icon(Icons.edit_note_rounded, color: Colors.grey, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Text(
                            'Listing in Draft',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 6),
                          AppBadge(type: AppBadgeType.statusDraft),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Complete your business onboarding details and submit for review to go live.',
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
        ] else if (normalizedStatus == 'REJECTED') ...[
          AppGlassCard(
            borderColor: AppColors.errorRed,
            backgroundColor: AppColors.errorRed.withValues(alpha: 0.12),
            child: Row(
              children: [
                const Icon(Icons.cancel_rounded, color: AppColors.errorRed, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Text(
                            'Application Needs Updates',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.errorRed,
                            ),
                          ),
                          SizedBox(width: 6),
                          AppBadge(type: AppBadgeType.statusRejected),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Your business listing was not approved. Please update your business profile details and resubmit.',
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

        // Metrics Grid (Real data only)
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                'Post Views',
                '$postViewsCount',
                Icons.remove_red_eye_outlined,
                AppColors.primary,
                isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                'Post Likes',
                '$postLikesCount',
                Icons.favorite_border_rounded,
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
                'Posts & Deals',
                '$postsAndDealsCount',
                Icons.local_offer_outlined,
                AppColors.blueAction,
                isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                'Parking Slots',
                '$parkingSlotsCount',
                Icons.local_parking_rounded,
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
