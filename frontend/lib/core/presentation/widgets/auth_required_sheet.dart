import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_colors.dart';
import 'app_button.dart';
import 'app_illustrations.dart';

/// AuthRequiredSheet is a modern bottom sheet presented to Guests when they
/// attempt restricted actions (Like, Comment, Subscribe, Save, Manage Business).
class AuthRequiredSheet extends StatelessWidget {
  final String title;
  final String message;

  const AuthRequiredSheet({
    super.key,
    this.title = 'Sign In Required',
    this.message = 'Create an account or sign in to like, comment, subscribe, and unlock full Offer Social features.',
  });

  static Future<void> show(
    BuildContext context, {
    String? title,
    String? message,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AuthRequiredSheet(
        title: title ?? 'Sign In Required',
        message: message ?? 'Create an account or sign in to like, comment, subscribe, and unlock full Offer Social features.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bg = isDark ? AppColors.darkCardBackground : Colors.white;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.black12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          const AppIllustrations(
            type: IllustrationType.authWelcome,
            width: 140,
            height: 140,
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          AppButton(
            text: 'Sign In',
            variant: AppButtonVariant.primary,
            onPressed: () {
              Navigator.of(context).pop();
              context.push('/auth/login');
            },
          ),
          const SizedBox(height: 12),
          AppButton(
            text: 'Create Account',
            variant: AppButtonVariant.outline,
            onPressed: () {
              Navigator.of(context).pop();
              context.push('/auth/email');
            },
          ),
        ],
      ),
    );
  }
}
