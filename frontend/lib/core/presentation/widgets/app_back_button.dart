import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Professional back button — no background, no container.
/// Uses the standard iOS-style thin chevron that every top app uses
/// (Instagram, Airbnb, Apple Maps, Notion, Linear).
class AppBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? color;

  const AppBackButton({
    super.key,
    this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedColor =
        color ?? (isDark ? Colors.white : const Color(0xFF111111));

    return IconButton(
      icon: Icon(
        Icons.arrow_back,
        color: resolvedColor,
        size: 19.sp,
        weight: 300,
      ),
      onPressed: onPressed ??
          () {
            if (Navigator.canPop(context)) Navigator.pop(context);
          },
      style: IconButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: resolvedColor,
        highlightColor: resolvedColor.withValues(alpha: 0.08),
        splashFactory: InkRipple.splashFactory,
        shape: const CircleBorder(),
      ),
      padding: EdgeInsets.zero,
      constraints: BoxConstraints(minWidth: 10.w, minHeight: 10.w),
    );
  }
}
