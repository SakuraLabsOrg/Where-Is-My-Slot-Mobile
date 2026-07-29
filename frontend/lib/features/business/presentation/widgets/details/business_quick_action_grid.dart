import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// BusinessQuickActionGrid displays an Apple Maps-style minimalist action bar
/// with circular translucent glass buttons for Navigate, Call, Share, Save.
/// Hides the Navigate button if onNavigate is null (e.g. no valid coordinates/url).
class BusinessQuickActionGrid extends StatelessWidget {
  final VoidCallback? onNavigate;
  final VoidCallback onCall;
  final VoidCallback onShare;
  final VoidCallback onSave;

  const BusinessQuickActionGrid({
    super.key,
    this.onNavigate,
    required this.onCall,
    required this.onShare,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final actions = [
      if (onNavigate != null)
        {'label': 'Navigate', 'icon': Icons.near_me_rounded, 'onTap': onNavigate!, 'color': AppColors.primary},
      {'label': 'Call', 'icon': Icons.phone_rounded, 'onTap': onCall, 'color': AppColors.accentGreen},
      {'label': 'Share', 'icon': Icons.share_outlined, 'onTap': onShare, 'color': AppColors.blueAction},
      {'label': 'Save', 'icon': Icons.bookmark_outline_rounded, 'onTap': onSave, 'color': AppColors.secondary},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: actions.map((item) {
          final color = item['color'] as Color;
          final icon = item['icon'] as IconData;
          final label = item['label'] as String;
          final onTap = item['onTap'] as VoidCallback;

          return GestureDetector(
            onTap: onTap,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.12)
                          : color.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                  child: Icon(icon, color: isDark ? Colors.white : color, size: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
