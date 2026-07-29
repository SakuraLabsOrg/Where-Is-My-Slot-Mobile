import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/presentation/widgets/app_glass_card.dart';

/// BusinessQuickStats displays 4 key metric tiles above the fold:
/// Subscribers, Views, Reviews, Years Active.
class BusinessQuickStats extends StatelessWidget {
  final int? establishedYear;

  const BusinessQuickStats({
    super.key,
    this.establishedYear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final yearsActive = establishedYear != null
        ? (DateTime.now().year - establishedYear!).clamp(1, 99)
        : 3;

    final stats = [
      {'val': '420', 'label': 'Subscribers', 'icon': Icons.people_outline_rounded, 'color': AppColors.primary},
      {'val': '12.5K', 'label': 'Views', 'icon': Icons.visibility_outlined, 'color': AppColors.accentYellowDark},
      {'val': '256', 'label': 'Reviews', 'icon': Icons.favorite_border_rounded, 'color': AppColors.warningOrange},
      {'val': '$yearsActive', 'label': 'Years Active', 'icon': Icons.calendar_today_outlined, 'color': AppColors.accentGreen},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
      child: Row(
        children: stats.map((item) {
          final color = item['color'] as Color;
          final icon = item['icon'] as IconData;
          final val = item['val'] as String;
          final label = item['label'] as String;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3.0),
              child: AppGlassCard(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                child: Column(
                  children: [
                    Icon(icon, color: color, size: 18),
                    const SizedBox(height: 4),
                    Text(
                      val,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                      ),
                    ),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 10,
                        color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
