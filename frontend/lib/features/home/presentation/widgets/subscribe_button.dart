import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/auth_required_sheet.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

/// SubscribeButton displays an interactive Follow / Subscribed pill button in the store header.
class SubscribeButton extends StatefulWidget {
  final bool initialIsSubscribed;
  final VoidCallback? onSubscribeChanged;

  const SubscribeButton({
    super.key,
    this.initialIsSubscribed = false,
    this.onSubscribeChanged,
  });

  @override
  State<SubscribeButton> createState() => _SubscribeButtonState();
}

class _SubscribeButtonState extends State<SubscribeButton>
    with SingleTickerProviderStateMixin {
  late bool _isSubscribed;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _isSubscribed = widget.initialIsSubscribed;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.0,
      upperBound: 0.08,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTap() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthGuest) {
      AuthRequiredSheet.show(context);
      return;
    }

    _controller.forward().then((_) => _controller.reverse());

    setState(() {
      _isSubscribed = !_isSubscribed;
    });

    if (widget.onSubscribeChanged != null) {
      widget.onSubscribeChanged!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: _onTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: _isSubscribed
                ? (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06))
                : AppColors.primary,
            borderRadius: BorderRadius.circular(18),
            border: _isSubscribed
                ? Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                    width: 1.0,
                  )
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_isSubscribed) ...[
                const Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: AppColors.accentGreen,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                _isSubscribed ? 'Subscribed' : 'Subscribe',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _isSubscribed
                      ? (isDark ? AppColors.darkPrimaryText : AppColors.primaryText)
                      : AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
