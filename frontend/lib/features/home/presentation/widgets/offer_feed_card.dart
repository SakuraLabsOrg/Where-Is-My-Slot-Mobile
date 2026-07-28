import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../posts/data/datasources/posts_remote_datasource.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../posts/domain/entities/post_entity.dart';
import '../../../onboarding/data/repositories/business_repository.dart' show ListedBusiness;
import '../bloc/home_bloc.dart';
import '../bloc/home_state.dart';

class OfferFeedCard extends StatelessWidget {
  final PostEntity post;

  const OfferFeedCard({
    super.key,
    required this.post,
  });

  String _formatTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inDays >= 30) {
      return '${(difference.inDays / 30).floor()}mo ago';
    } else if (difference.inDays >= 7) {
      return '${(difference.inDays / 7).floor()}w ago';
    } else if (difference.inDays >= 1) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours >= 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes >= 1) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final badgeText = post.tags.isNotEmpty ? post.tags.first.toUpperCase() : 'POST';
    final timeAgo = _formatTimeAgo(post.createdAt);

    void onProfileTap(BuildContext ctx) {
      final homeState = ctx.read<HomeBloc>().state;
      ListedBusiness? realBusiness;
      if (homeState is HomeLoaded) {
        try {
          realBusiness = homeState.nearbyBusinesses.firstWhere(
            (b) => b.id == post.businessId || b.name == post.businessName,
          );
        } catch (_) {}
      }

      final business = realBusiness ?? ListedBusiness(
        id: post.businessId,
        name: post.businessName,
        email: '',
        phone: '',
        category: 'Local Shop',
        description: 'Discover slot capacity and live offers.',
        address: '',
        city: post.location ?? 'Local Area',
        state: '',
        pincode: '',
        parkingAvailable: false,
        amenities: const [],
        images: post.businessLogo != null && post.businessLogo!.isNotEmpty ? [post.businessLogo!] : const [],
        status: 'APPROVED',
      );
      ctx.push('/business/profile-detail', extra: business);
    }

    return Container(
      margin: EdgeInsets.symmetric(vertical: 1.5.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header Row
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.w),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => onProfileTap(context),
                  child: CircleAvatar(
                    radius: 4.5.w,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    backgroundImage: post.businessLogo != null && post.businessLogo!.isNotEmpty
                        ? CachedNetworkImageProvider(post.businessLogo!)
                        : const CachedNetworkImageProvider(AppImages.placeholderBusiness),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: GestureDetector(
                              onTap: () => onProfileTap(context),
                              child: Text(
                                post.businessName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          if (post.businessVerified) ...[
                            SizedBox(width: 1.w),
                            Icon(
                              Icons.verified_rounded,
                              color: theme.brightness == Brightness.dark
                                  ? AppColors.accentYellow
                                  : AppColors.primary,
                              size: 13.sp,
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 0.2.h),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 11.5.sp,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                          SizedBox(width: 0.5.w),
                          Expanded(
                            child: Text(
                              '150m away • ${post.location ?? "Indiranagar"} • $timeAgo',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 11.sp,
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.more_horiz_rounded,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    size: 18.sp,
                  ),
                  onPressed: () {},
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          
          // 2. Offer Image (Inset with Rounded Corners - 16:9 Aspect Ratio)
          if (post.image != null && post.image!.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: GestureDetector(
                onTap: () => onProfileTap(context),
                child: Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Hero(
                        tag: 'offer-image-${post.id}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14.sp),
                          child: CachedNetworkImage(
                            imageUrl: post.image!,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => SkeletonLoader(
                              child: Container(
                                color: Colors.white,
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: theme.colorScheme.surfaceContainerHighest,
                              alignment: Alignment.center,
                              child: const Icon(Icons.broken_image_outlined, size: 30),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Bright Green Tag Badge Overlay (Matching Figma Top-Left)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.6.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFF22C55E),
                          borderRadius: BorderRadius.circular(12.sp),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                    // Bottom-Left Status Badge (Open Now • Closes 1 AM)
                    Positioned(
                      bottom: 12,
                      left: 12,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 0.5.h),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF22C55E),
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 1.5.w),
                            Text(
                              'Open Now • Closes 1 AM',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9.5.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          
          // 3. Info & Actions
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Heart & Share side-by-side (tight spacing per Figma screenshot), Bookmark on far right
                Row(
                  children: [
                    HeartButton(post: post),
                    SizedBox(width: 2.w), // Tight spacing matching Figma
                    IconButton(
                      icon: Icon(CupertinoIcons.paperplane, color: theme.colorScheme.onSurface, size: 17.sp),
                      onPressed: () {},
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const Spacer(),
                    const BookmarkButton(),
                  ],
                ),
                SizedBox(height: 1.h),
                
                // Title / Main Text Content
                Text(
                  post.text,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                    height: 1.3,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 1.5.h),
                
                // Actions Buttons (Reserve & Navigate - Matching Figma)
                Row(
                  children: [
                    // Reserve Button (Figma Spec)
                    Expanded(
                      child: SizedBox(
                        height: 4.5.h,
                        child: TextButton.icon(
                          onPressed: () => onProfileTap(context),
                          icon: Icon(
                            Icons.access_time_rounded,
                            size: 15.sp,
                            color: theme.colorScheme.onSurface,
                          ),
                          label: Text(
                            'Reserve',
                            style: TextStyle(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5.sp,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            backgroundColor: isDark
                                ? const Color(0xFF2C2C2E)
                                : const Color(0xFFF3F4F6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.sp),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 3.w),
                    // Navigate Button (Figma Spec)
                    Expanded(
                      child: SizedBox(
                        height: 4.5.h,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.primary,
                                Color(0xFF9F67FF),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12.sp),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.navigation_rounded, color: Colors.white, size: 14),
                            label: Text(
                              AppStrings.navigate,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5.sp,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.sp),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Micro-interaction: Animated Heart Button
class HeartButton extends StatefulWidget {
  final PostEntity post;

  const HeartButton({
    super.key,
    required this.post,
  });

  @override
  State<HeartButton> createState() => _HeartButtonState();
}

class _HeartButtonState extends State<HeartButton> with SingleTickerProviderStateMixin {
  bool _isLiked = false;
  late int _likesCount;
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.post.isLiked;
    _likesCount = widget.post.likesCount;
    _checkLocalLikedState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(_animController);
  }

  Future<void> _checkLocalLikedState() async {
    final storage = getIt<SecureStorageService>();
    final likedIds = await storage.getLikedPostIds();
    if (likedIds.contains(widget.post.id)) {
      if (mounted) {
        setState(() {
          _isLiked = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onTap() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      final isLoggedIn = await getIt<SecureStorageService>().isLoggedIn();
      if (!isLoggedIn) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Log in to like posts'),
              action: SnackBarAction(
                label: 'Log In',
                onPressed: () => context.push('/auth'),
              ),
            ),
          );
        }
        return;
      } else if (mounted) {
        context.read<AuthBloc>().add(AuthCheckStatusRequested());
      }
    }

    final wasLiked = _isLiked;
    _animController.forward(from: 0.0);
    setState(() {
      _isLiked = !_isLiked;
      _likesCount = (_likesCount + (_isLiked ? 1 : -1)).clamp(0, 999999);
    });

    final storage = getIt<SecureStorageService>();
    await storage.toggleLikedPostId(widget.post.id);

    final result = await getIt<PostsRemoteDataSource>().toggleLike(widget.post.id);
    if (!result.isSuccess) {
      // Roll back
      setState(() {
        _isLiked = wasLiked;
        _likesCount += wasLiked ? 1 : -1;
      });
      await storage.toggleLikedPostId(widget.post.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.error?.message ?? 'Failed to update like status')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              _isLiked ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
              color: _isLiked ? Colors.redAccent : theme.colorScheme.onSurface,
              size: 17.5.sp,
            ),
            onPressed: _onTap,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: Text(
              '$_likesCount',
              key: ValueKey(_likesCount),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: _isLiked ? Colors.redAccent : theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Micro-interaction: Animated Bookmark Button
class BookmarkButton extends StatefulWidget {
  const BookmarkButton({super.key});

  @override
  State<BookmarkButton> createState() => _BookmarkButtonState();
}

class _BookmarkButtonState extends State<BookmarkButton> with SingleTickerProviderStateMixin {
  bool _isSaved = false;
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(_animController);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onTap() {
    _animController.forward(from: 0.0);
    setState(() {
      _isSaved = !_isSaved;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ScaleTransition(
      scale: _scaleAnimation,
      child: IconButton(
        icon: Icon(
          _isSaved ? CupertinoIcons.bookmark_fill : CupertinoIcons.bookmark,
          color: _isSaved ? theme.colorScheme.primary : theme.colorScheme.onSurface,
          size: 17.5.sp,
        ),
        onPressed: _onTap,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
    );
  }
}
