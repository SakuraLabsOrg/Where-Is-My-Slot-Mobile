import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

enum AppButtonVariant { primary, secondary, outline, ghost, yellowAccent }

/// AppButton is a 2026 multi-variant button widget with scale tap feedback,
/// custom gradients, loading spinners, and adaptive layout.
class AppButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final double height;
  final double borderRadius;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.height = 48.0,
    this.borderRadius = 16.0,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.04,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      _controller.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      _controller.reverse();
    }
  }

  void _onTapCancel() {
    if (widget.onPressed != null && !widget.isLoading) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDisabled = widget.onPressed == null || widget.isLoading;

    Color bg;
    Color textColor;
    Border? border;
    Gradient? gradient;

    switch (widget.variant) {
      case AppButtonVariant.primary:
        bg = AppColors.accentYellow;
        textColor = AppColors.primaryText;
        gradient = AppColors.accentYellowGradient;
        break;
      case AppButtonVariant.secondary:
        bg = isDark ? AppColors.darkCardBackground : AppColors.softPurple;
        textColor = isDark ? Colors.white : AppColors.primaryText;
        border = Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.primary.withValues(alpha: 0.3),
        );
        break;
      case AppButtonVariant.outline:
        bg = Colors.transparent;
        textColor = isDark ? AppColors.darkPrimaryText : AppColors.primaryText;
        border = Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1.5,
        );
        break;
      case AppButtonVariant.ghost:
        bg = Colors.transparent;
        textColor = isDark ? AppColors.darkPrimaryText : AppColors.primaryText;
        break;
      case AppButtonVariant.yellowAccent:
        bg = AppColors.accentYellow;
        textColor = AppColors.primaryText;
        gradient = AppColors.accentYellowGradient;
        break;
    }

    if (isDisabled && widget.variant != AppButtonVariant.ghost) {
      bg = isDark ? Colors.white12 : Colors.black12;
      gradient = null;
      textColor = isDark ? Colors.white38 : Colors.black38;
      border = null;
    }

    final content = AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) => Transform.scale(
        scale: _scaleAnimation.value,
        child: child,
      ),
      child: Container(
        height: widget.height,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: gradient == null ? bg : null,
          gradient: gradient,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: border,
          boxShadow: null,
        ),
        child: Center(
          child: widget.isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(textColor),
                  ),
                )
              : Row(
                  mainAxisSize:
                      widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, color: textColor, size: 18),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.text,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.1,
                          ),
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: isDisabled ? null : widget.onPressed,
      child: widget.isFullWidth ? SizedBox(width: double.infinity, child: content) : content,
    );
  }
}
