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
        {'label': 'Navigate', 'icon': Icons.near_me_rounded, 'onTap': onNavigate!, 'isPrimary': true},
      {'label': 'Call', 'icon': Icons.phone_rounded, 'onTap': onCall, 'isPrimary': false},
      {'label': 'Share', 'icon': Icons.share_outlined, 'onTap': onShare, 'isPrimary': false},
      {'label': 'Save', 'icon': Icons.bookmark_outline_rounded, 'onTap': onSave, 'isPrimary': false},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: actions.map((item) {
          final isPrimary = item['isPrimary'] as bool;
          final icon = item['icon'] as IconData;
          final label = item['label'] as String;
          final onTap = item['onTap'] as VoidCallback;

          final bgColor = isPrimary
              ? AppColors.primary
              : (isDark ? AppColors.darkCardBackground : AppColors.cardBackground);
          final borderColor = isPrimary
              ? AppColors.primaryDark.withValues(alpha: 0.3)
              : (isDark ? AppColors.darkBorder : AppColors.border);
          final iconColor = isPrimary
              ? AppColors.primaryText
              : (isDark ? AppColors.darkPrimaryText : AppColors.primaryText);
          final textColor = isPrimary
              ? (isDark ? AppColors.darkPrimaryText : AppColors.primaryText)
              : (isDark ? AppColors.darkSecondaryText : AppColors.secondaryText);

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: borderColor, width: 1),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: iconColor, size: 20),
                      const SizedBox(height: 5),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
