import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/presentation/widgets/app_button.dart';

/// BusinessActionBar displays sticky actions (Subscribe/Call/Navigate/Share/Bookmark).
class BusinessActionBar extends StatefulWidget {
  final String phone;
  final VoidCallback onNavigate;
  final VoidCallback onShare;

  const BusinessActionBar({
    super.key,
    required this.phone,
    required this.onNavigate,
    required this.onShare,
  });

  @override
  State<BusinessActionBar> createState() => _BusinessActionBarState();
}

class _BusinessActionBarState extends State<BusinessActionBar> {
  bool _isSubscribed = false;
  int _subscriberCount = 420;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: AppButton(
              text: _isSubscribed ? 'Subscribed ($_subscriberCount)' : 'Subscribe ($_subscriberCount)',
              variant: _isSubscribed ? AppButtonVariant.secondary : AppButtonVariant.primary,
              height: 44,
              onPressed: () {
                setState(() {
                  _isSubscribed = !_isSubscribed;
                  _subscriberCount += _isSubscribed ? 1 : -1;
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          AppButton(
            text: 'Navigate',
            variant: AppButtonVariant.yellowAccent,
            isFullWidth: false,
            height: 44,
            onPressed: widget.onNavigate,
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(CupertinoIcons.paperplane, color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText),
            onPressed: widget.onShare,
          ),
        ],
      ),
    );
  }
}
