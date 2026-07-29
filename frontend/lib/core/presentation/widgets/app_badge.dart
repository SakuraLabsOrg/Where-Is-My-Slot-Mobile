import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

enum AppBadgeType { verified, offer, statusDraft, statusPending, statusApproved, statusRejected, custom }

/// AppBadge displays status badges (Draft, Pending, Approved), verification ticks,
/// and offer highlight tags.
class AppBadge extends StatelessWidget {
  final String? label;
  final AppBadgeType type;
  final Color? color;
  final Color? textColor;
  final IconData? icon;

  const AppBadge({
    super.key,
    this.label,
    this.type = AppBadgeType.custom,
    this.color,
    this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    // For verified type with no custom label, show ONLY the verified checkmark badge icon
    if (type == AppBadgeType.verified && (label == null || label!.isEmpty)) {
      return const Icon(
        Icons.verified_rounded,
        size: 18,
        color: Color(0xFF0D9488),
      );
    }

    Color bg;
    Color textC;
    IconData? ic = icon;
    String displayLabel = label ?? '';

    switch (type) {
      case AppBadgeType.verified:
        bg = AppColors.badgeTeal.withValues(alpha: 0.2);
        textC = const Color(0xFF0D9488);
        ic = Icons.verified_rounded;
        displayLabel = displayLabel.isEmpty ? 'Verified' : displayLabel;
        break;
      case AppBadgeType.offer:
        bg = AppColors.accentYellow;
        textC = Colors.black;
        ic = Icons.local_offer_rounded;
        displayLabel = displayLabel.isEmpty ? 'Flash Deal' : displayLabel;
        break;
      case AppBadgeType.statusDraft:
        bg = Colors.grey.withValues(alpha: 0.2);
        textC = Colors.grey.shade700;
        ic = Icons.edit_note_rounded;
        displayLabel = displayLabel.isEmpty ? 'Draft' : displayLabel;
        break;
      case AppBadgeType.statusPending:
        bg = AppColors.warningOrange.withValues(alpha: 0.15);
        textC = AppColors.warningOrange;
        ic = Icons.hourglass_top_rounded;
        displayLabel = displayLabel.isEmpty ? 'Under Review' : displayLabel;
        break;
      case AppBadgeType.statusApproved:
        bg = AppColors.successGreen.withValues(alpha: 0.15);
        textC = AppColors.successGreen;
        ic = Icons.check_circle_rounded;
        displayLabel = displayLabel.isEmpty ? 'Approved' : displayLabel;
        break;
      case AppBadgeType.statusRejected:
        bg = AppColors.errorRed.withValues(alpha: 0.15);
        textC = AppColors.errorRed;
        ic = Icons.cancel_rounded;
        displayLabel = displayLabel.isEmpty ? 'Action Required' : displayLabel;
        break;
      case AppBadgeType.custom:
        bg = (color ?? AppColors.primary).withValues(alpha: 0.15);
        textC = textColor ?? AppColors.primary;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ic != null) ...[
            Icon(ic, size: 13, color: textC),
            if (displayLabel.isNotEmpty) const SizedBox(width: 4),
          ],
          if (displayLabel.isNotEmpty)
            Text(
              displayLabel,
              style: TextStyle(
                color: textC,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }
}
