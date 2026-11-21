import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/presentation/widgets/app_button.dart';

/// BusinessStickyBottomBar displays the sticky bottom bar:
/// Open status pill and conditional primary Navigate action.
class BusinessStickyBottomBar extends StatelessWidget {
  final VoidCallback? onNavigate;
  final Map<String, dynamic>? timings;

  const BusinessStickyBottomBar({
    super.key,
    this.onNavigate,
    this.timings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final openTime = timings?['open']?.toString();
    final closeTime = timings?['close']?.toString();
    final hasTimings =
        openTime != null && openTime.isNotEmpty && closeTime != null && closeTime.isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.border,
            width: 1.0,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (hasTimings)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(radius: 4, backgroundColor: AppColors.accentGreen),
                  const SizedBox(width: 6),
                  Text(
                    '$openTime\n– $closeTime',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, height: 1.2),
                  ),
                ],
              ),
            if (onNavigate != null) ...[
              if (hasTimings) const SizedBox(width: 14),
              Expanded(
                child: AppButton(
                  text: 'Navigate to Store',
                  icon: Icons.near_me_rounded,
                  variant: AppButtonVariant.primary,
                  height: 42,
                  borderRadius: 12,
                  onPressed: onNavigate!,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
