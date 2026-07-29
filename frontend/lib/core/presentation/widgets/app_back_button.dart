import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// AppBackButton provides a modern glass squircle/circular back button
/// with scale tap feedback and platform-aware icons.
class AppBackButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Color? color;
  final double size;

  const AppBackButton({
    super.key,
    this.onPressed,
    this.color,
    this.size = 36.0,
  });

  @override
  State<AppBackButton> createState() => _AppBackButtonState();
}

class _AppBackButtonState extends State<AppBackButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final IconData iconData = (!kIsWeb && Platform.isIOS)
        ? Icons.arrow_back_ios_new_rounded
        : Icons.arrow_back_rounded;

    final bgColor = isDark
        ? AppColors.darkCardBackground.withValues(alpha: 0.8)
        : Colors.white.withValues(alpha: 0.9);

    final iconColor = widget.color ??
        (isDark ? AppColors.darkPrimaryText : AppColors.primaryText);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        if (widget.onPressed != null) {
          widget.onPressed!();
        } else {
          Navigator.of(context).maybePop();
        }
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.90 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              iconData,
              size: widget.size * 0.48,
              color: iconColor,
            ),
          ),
        ),
      ),
    );
  }
}
