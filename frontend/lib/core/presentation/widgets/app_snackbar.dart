import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

enum SnackBarType { success, error, warning, info }

class AppSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    SnackBarType type = SnackBarType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Color bg;
    Color border;
    IconData icon;

    switch (type) {
      case SnackBarType.success:
        bg = isDark ? const Color(0xFF132D15) : const Color(0xFFE8F5E9);
        border = const Color(0xFF4CAF50);
        icon = Icons.check_circle_rounded;
        break;
      case SnackBarType.error:
        bg = isDark ? const Color(0xFF2D1313) : const Color(0xFFFFEBEE);
        border = const Color(0xFFF44336);
        icon = Icons.error_outline_rounded;
        break;
      case SnackBarType.warning:
        bg = isDark ? const Color(0xFF2D2513) : const Color(0xFFFFF8E1);
        border = const Color(0xFFFFB300);
        icon = Icons.warning_amber_rounded;
        break;
      case SnackBarType.info:
        bg = isDark ? const Color(0xFF13222D) : const Color(0xFFE3F2FD);
        border = const Color(0xFF2196F3);
        icon = Icons.info_outline_rounded;
        break;
    }

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        duration: duration,
        margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
        content: Container(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12.sp),
            border: Border.all(color: border.withOpacity(0.5), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: border, size: 18.sp),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 13.sp,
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
