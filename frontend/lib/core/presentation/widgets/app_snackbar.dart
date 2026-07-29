import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

enum SnackBarType { success, error, warning, info }

/// AppSnackBar provides 2026 floating glass snackbar notifications
/// using AppColors status tokens and deprecation-free color methods.
class AppSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    SnackBarType type = SnackBarType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Color border;
    IconData icon;

    switch (type) {
      case SnackBarType.success:
        border = AppColors.successGreen;
        icon = Icons.check_circle_rounded;
        break;
      case SnackBarType.error:
        border = AppColors.errorRed;
        icon = Icons.error_outline_rounded;
        break;
      case SnackBarType.warning:
        border = AppColors.warningOrange;
        icon = Icons.warning_amber_rounded;
        break;
      case SnackBarType.info:
        border = AppColors.primary;
        icon = Icons.info_outline_rounded;
        break;
    }

    final cardBg = isDark
        ? AppColors.darkCardBackground.withValues(alpha: 0.95)
        : Colors.white.withValues(alpha: 0.95);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        duration: duration,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(
              color: border.withValues(alpha: 0.6),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: border.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: border, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
