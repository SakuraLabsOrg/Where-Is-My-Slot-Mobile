import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import 'app_button.dart';

/// AppDialog provides an animated 2026 glassmorphic modal dialog
/// with brand accent headers, custom body widgets, and platform-adaptive buttons.
class AppDialog extends StatelessWidget {
  final String title;
  final String? message;
  final Widget? content;
  final String primaryActionText;
  final VoidCallback? onPrimaryAction;
  final String? secondaryActionText;
  final VoidCallback? onSecondaryAction;
  final IconData? headerIcon;
  final Color? headerIconColor;

  const AppDialog({
    super.key,
    required this.title,
    this.message,
    this.content,
    required this.primaryActionText,
    this.onPrimaryAction,
    this.secondaryActionText,
    this.onSecondaryAction,
    this.headerIcon,
    this.headerIconColor,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? message,
    Widget? content,
    required String primaryActionText,
    VoidCallback? onPrimaryAction,
    String? secondaryActionText,
    VoidCallback? onSecondaryAction,
    IconData? headerIcon,
    Color? headerIconColor,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dialog',
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (ctx, anim1, anim2) {
        return AppDialog(
          title: title,
          message: message,
          content: content,
          primaryActionText: primaryActionText,
          onPrimaryAction: onPrimaryAction,
          secondaryActionText: secondaryActionText,
          onSecondaryAction: onSecondaryAction,
          headerIcon: headerIcon,
          headerIconColor: headerIconColor,
        );
      },
      transitionBuilder: (ctx, anim1, anim2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
          child: FadeTransition(opacity: anim1, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final iconC = headerIconColor ??
        (isDark ? AppColors.accentYellow : AppColors.primary);

    return Dialog(
      backgroundColor: isDark
          ? AppColors.darkCardBackground.withValues(alpha: 0.95)
          : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (headerIcon != null) ...[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: iconC.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(headerIcon, color: iconC, size: 28),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
              ),
            ),
            if (message != null && message!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                  height: 1.4,
                ),
              ),
            ],
            if (content != null) ...[
              const SizedBox(height: 16),
              content!,
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                if (secondaryActionText != null) ...[
                  Expanded(
                    child: AppButton(
                      text: secondaryActionText!,
                      variant: AppButtonVariant.outline,
                      height: 46,
                      onPressed: () {
                        Navigator.of(context).pop();
                        onSecondaryAction?.call();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: AppButton(
                    text: primaryActionText,
                    variant: AppButtonVariant.primary,
                    height: 46,
                    onPressed: () {
                      Navigator.of(context).pop();
                      onPrimaryAction?.call();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
