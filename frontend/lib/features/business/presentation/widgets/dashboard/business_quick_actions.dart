import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/presentation/widgets/app_glass_card.dart';

/// BusinessQuickActions provides quick creation action cards for Business Owners:
/// Create Offer, Flash Sale, Flash Story, Manage Parking, Analytics.
class BusinessQuickActions extends StatelessWidget {
  const BusinessQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final actions = [
      {
        'label': 'Create Offer',
        'icon': Icons.add_box_rounded,
        'color': AppColors.primary,
        'route': '/business/create-offer',
      },
      {
        'label': 'Flash Sale',
        'icon': Icons.flash_on_rounded,
        'color': AppColors.accentYellowDark,
        'route': '/business/create-flash-sale',
      },
      {
        'label': 'Post Story',
        'icon': Icons.auto_stories_rounded,
        'color': AppColors.accentGreen,
        'route': '/business/create-story',
      },
      {
        'label': 'Parking Manager',
        'icon': Icons.local_parking_rounded,
        'color': AppColors.blueAction,
        'route': '/business/parking',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.2,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final item = actions[index];
            final color = item['color'] as Color;

            return AppGlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              onTap: () => context.push(item['route'] as String),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(item['icon'] as IconData, color: color, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item['label'] as String,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
