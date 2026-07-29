import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../posts/domain/entities/post_entity.dart';
import '../../../home/presentation/widgets/offer_feed_card.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';

/// ProfilePostsFeedScreen displays full-screen vertical swipe browsing
/// of business posts with theme-adaptive header and compact back button.
class ProfilePostsFeedScreen extends StatefulWidget {
  final List<PostEntity> posts;
  final int initialIndex;
  final String title;

  const ProfilePostsFeedScreen({
    super.key,
    required this.posts,
    required this.initialIndex,
    this.title = 'Posts',
  });

  @override
  State<ProfilePostsFeedScreen> createState() => _ProfilePostsFeedScreenState();
}

class _ProfilePostsFeedScreenState extends State<ProfilePostsFeedScreen> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    final initialOffset = widget.initialIndex * 460.0;
    _scrollController = ScrollController(initialScrollOffset: initialOffset);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          widget.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leadingWidth: 52,
        leading: const Padding(
          padding: EdgeInsets.all(8.0),
          child: AppBackButton(size: 32),
        ),
      ),
      body: ListView.builder(
        controller: _scrollController,
        itemCount: widget.posts.length + 1,
        padding: EdgeInsets.only(bottom: 4.h),
        itemBuilder: (context, index) {
          if (index == widget.posts.length) {
            return _buildCaughtUpWidget(theme);
          }
          return Padding(
            padding: EdgeInsets.only(bottom: 1.5.h),
            child: OfferFeedCard(post: widget.posts[index]),
          );
        },
      ),
    );
  }

  Widget _buildCaughtUpWidget(ThemeData theme) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 8.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle_outline_rounded,
              color: theme.colorScheme.primary,
              size: 22.sp,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            "You're All Caught Up",
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 14.5.sp,
              color: theme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            "You've seen all active offers and posts from this business.",
            style: TextStyle(
              fontSize: 12.sp,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
