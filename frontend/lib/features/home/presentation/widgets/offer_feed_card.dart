import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/presentation/widgets/app_badge.dart';
import '../../../../core/presentation/widgets/app_glass_card.dart';
import '../../../../core/presentation/widgets/app_button.dart';
import '../../../posts/domain/entities/post_entity.dart';
import '../../../onboarding/data/repositories/business_repository.dart' show ListedBusiness;
import '../bloc/home_bloc.dart';
import '../bloc/home_state.dart';
import 'heart_button.dart';
import 'bookmark_button.dart';
import 'subscribe_button.dart';

/// OfferFeedCard displays compact, information-dense social feed cards
/// inspired by Threads, Instagram, and Apple News.
class OfferFeedCard extends StatelessWidget {
  final PostEntity post;

  const OfferFeedCard({
    super.key,
    required this.post,
  });

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final local = dateTime.toLocal();
    final difference = now.difference(local);

    if (difference.inSeconds < 60) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays == 1) return '1d ago';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final month = months[local.month - 1];
    if (local.year == now.year) {
      return '$month ${local.day}';
    }
    return '$month ${local.day}, ${local.year}';
  }

  void _onProfileTap(BuildContext ctx) {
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
      category: 'Local Discovery',
      description: 'Discover slot capacity, offers, and store details.',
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final timeAgo = _formatTimeAgo(post.createdAt);

    return AppGlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 5.0),
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Store Header with Follow Button
          Row(
            children: [
              GestureDetector(
                onTap: () => _onProfileTap(context),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: isDark ? AppColors.darkCardBackground : AppColors.softPurple,
                  backgroundImage: post.businessLogo != null && post.businessLogo!.isNotEmpty
                      ? CachedNetworkImageProvider(post.businessLogo!)
                      : const CachedNetworkImageProvider(AppImages.placeholderBusiness),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: GestureDetector(
                            onTap: () => _onProfileTap(context),
                            child: Text(
                              post.businessName,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        if (post.businessVerified) ...[
                          const SizedBox(width: 4),
                          const AppBadge(type: AppBadgeType.verified),
                        ],
                      ],
                    ),
                    Text(
                      '${post.location ?? "Local Area"} • $timeAgo',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SubscribeButton(),
              const SizedBox(width: 4),
              Icon(
                Icons.more_horiz_rounded,
                size: 20,
                color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Image Banner with Overlays
          if (post.image != null && post.image!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9.5,
                    child: CachedNetworkImage(
                      imageUrl: post.image!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: isDark ? Colors.white10 : Colors.grey.shade200,
                        alignment: Alignment.center,
                        child: const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: isDark
                            ? AppColors.darkCardBackground
                            : Colors.grey.shade100,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 36,
                          color: isDark ? Colors.white24 : Colors.grey.shade400,
                        ),
                      ),
                    ),
                  ),
                  // Category Overlay Top-Left
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accentGreen.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        (post.tags.isNotEmpty ? post.tags.first : 'RETAIL & SHOPPING').toUpperCase(),
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  // Status Overlay Bottom-Left
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          CircleAvatar(radius: 3, backgroundColor: AppColors.accentGreen),
                          SizedBox(width: 4),
                          Text(
                            'Open Now • Closes 10:30 PM',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),

          // Content Caption
          Text(
            post.text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          // Social Interaction Row
          Row(
            children: [
              HeartButton(post: post),
              const SizedBox(width: 16),
              Icon(
                CupertinoIcons.chat_bubble,
                size: 18,
                color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
              ),
              const SizedBox(width: 16),
              Icon(
                CupertinoIcons.paperplane,
                size: 18,
                color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
              ),
              const Spacer(),
              const BookmarkButton(),
            ],
          ),
          const SizedBox(height: 8),

          // Secondary Action (Navigate - conditionally shown if location available)
          if (post.location != null && post.location!.isNotEmpty) ...[
            AppButton(
              text: AppStrings.navigate,
              variant: AppButtonVariant.primary,
              icon: Icons.near_me_rounded,
              height: 36,
              borderRadius: 12,
              onPressed: () {
                final homeState = context.read<HomeBloc>().state;
                ListedBusiness? realBusiness;
                if (homeState is HomeLoaded) {
                  try {
                    realBusiness = homeState.nearbyBusinesses.firstWhere(
                      (b) => b.id == post.businessId || b.name == post.businessName,
                    );
                  } catch (_) {}
                }
                if (realBusiness != null &&
                    realBusiness.latitude != 0.0 &&
                    realBusiness.longitude != 0.0) {
                  final url =
                      'https://www.google.com/maps/search/?api=1&query=${realBusiness.latitude},${realBusiness.longitude}';
                  launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                } else {
                  _onProfileTap(context);
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
